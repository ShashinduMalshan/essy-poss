import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/checkout/data/drift_checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/complete_cash_sale_use_case.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  return DriftCheckoutRepository(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
  );
});

final completeCashSaleUseCaseProvider =
    Provider<CompleteCashSaleUseCase>((ref) {
  return CompleteCashSaleUseCase(ref.watch(checkoutRepositoryProvider));
});

/// Authenticated checkout session context derived strictly from
/// [authenticatedSessionContextProvider] (never from UI arguments).
final authenticatedCheckoutContextProvider =
    Provider<AuthenticatedCheckoutContext?>((ref) {
  return ref.watch(
    authenticatedSessionContextProvider.select(
      (s) => s == null
          ? null
          : AuthenticatedCheckoutContext(
              shopId: s.shopId,
              deviceId: s.deviceId,
              cashierId: s.userId,
            ),
    ),
  );
});

/// Streams recent completed receipts for the active shop scoped to the authenticated actor.
final recentReceiptsProvider = StreamProvider<List<SaleReceipt>>((ref) {
  final ctx = ref.watch(authenticatedCheckoutContextProvider);
  if (ctx == null) {
    return const Stream<List<SaleReceipt>>.empty();
  }
  return ref.watch(checkoutRepositoryProvider).watchRecentReceipts(
        shopId: ctx.shopId,
        requestingUserId: ctx.cashierId,
      );
});

/// Loads an immutable completed [SaleReceipt] by `saleId` scoped to the active shop and actor.
final saleReceiptDetailProvider =
    FutureProvider.family<SaleReceipt?, String>((ref, saleId) async {
  final ctx = ref.watch(authenticatedCheckoutContextProvider);
  if (ctx == null) {
    return null;
  }
  return ref.watch(checkoutRepositoryProvider).getReceiptBySaleId(
        shopId: ctx.shopId,
        saleId: saleId,
        requestingUserId: ctx.cashierId,
      );
});

@immutable
class CheckoutControllerState {
  const CheckoutControllerState({
    this.clientTransactionId,
    this.isSubmitting = false,
    this.errorMessage,
    this.lastReceipt,
  });

  final String? clientTransactionId;
  final bool isSubmitting;
  final String? errorMessage;
  final SaleReceipt? lastReceipt;

  CheckoutControllerState copyWith({
    String? clientTransactionId,
    bool clearToken = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    SaleReceipt? lastReceipt,
    bool clearReceipt = false,
  }) {
    return CheckoutControllerState(
      clientTransactionId:
          clearToken ? null : (clientTransactionId ?? this.clientTransactionId),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastReceipt: clearReceipt ? null : (lastReceipt ?? this.lastReceipt),
    );
  }
}

/// Manages the active checkout attempt's SQLite-persisted `clientTransactionId`,
/// crash recovery, and Layer-1 in-memory `isSubmitting` guard against rapid taps.
class CheckoutController extends Notifier<CheckoutControllerState> {
  @override
  CheckoutControllerState build() {
    // INT-03: Watch authenticated (shopId, userId, deviceId) so switching
    // cashiers, locking, or logging out cleanly resets in-memory checkout state
    // (`lastReceipt`, `clientTransactionId`, `errorMessage`) without touching
    // persisted SQLite `cart_draft_items` or `checkout_sessions`.
    ref.watch(
      authenticatedSessionContextProvider.select(
        (s) => s == null ? null : (s.shopId, s.userId, s.deviceId),
      ),
    );
    return const CheckoutControllerState();
  }

  /// Loads or creates a SQLite-persisted idempotency token scoped to the active
  /// authenticated `(shopId, cashierId, deviceId)`.
  ///
  /// Retries of an unfinished checkout always reuse the exact same persisted token,
  /// even across app restarts.
  Future<String?> ensureSessionToken() async {
    final authContext = ref.read(authenticatedCheckoutContextProvider);
    if (authContext == null) {
      return null;
    }

    final result = await ref
        .read(checkoutRepositoryProvider)
        .getOrCreateCheckoutSession(context: authContext);

    switch (result) {
      case PosSuccess<String>(data: final token):
        state = state.copyWith(
          clientTransactionId: token,
          clearError: true,
        );
        return token;
      case PosError<String>(message: final msg):
        state = state.copyWith(errorMessage: msg);
        return null;
    }
  }

  /// Checks SQLite for a persisted checkout session whose sale already committed
  /// before an app termination or interruption.
  ///
  /// If found, returns the original immutable [SaleReceipt] without creating a
  /// second sale and clears the persisted session once resolved.
  Future<CheckoutResult?> recoverPendingCheckout() async {
    final authContext = ref.read(authenticatedCheckoutContextProvider);
    if (authContext == null) {
      return null;
    }

    final repo = ref.read(checkoutRepositoryProvider);
    final recovered = await repo.recoverCommittedCheckout(context: authContext);
    if (recovered != null) {
      await repo.clearCheckoutSession(
        context: authContext,
        expectedClientTransactionId: recovered.receipt.clientTransactionId,
      );
      state = CheckoutControllerState(
        clientTransactionId: null,
        isSubmitting: false,
        lastReceipt: recovered.receipt,
      );
      return recovered;
    }

    return null;
  }

  /// Submits the cash checkout using the authenticated context and persisted session token.
  Future<PosResult<CheckoutResult>?> submitCashCheckout({
    required int cashReceivedCents,
    int discountCents = 0,
  }) async {
    // Layer-1 synchronous duplicate-tap guard
    if (state.isSubmitting) {
      return null;
    }
    final authContext = ref.read(authenticatedCheckoutContextProvider);
    if (authContext == null) {
      const err = PosError<CheckoutResult>(
        'Local shop session is not ready.',
        code: 'shopNotFound',
      );
      state = state.copyWith(errorMessage: err.message);
      return err;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final repo = ref.read(checkoutRepositoryProvider);
      final tokenResult = await repo.getOrCreateCheckoutSession(
        context: authContext,
      );
      final String token;
      switch (tokenResult) {
        case PosSuccess<String>(data: final persistedToken):
          token = persistedToken;
          state = state.copyWith(clientTransactionId: token);
        case PosError<String>(message: final msg, code: final code):
          state = state.copyWith(isSubmitting: false, errorMessage: msg);
          return PosError<CheckoutResult>(msg, code: code);
      }

      final result = await ref.read(completeCashSaleUseCaseProvider).execute(
            context: authContext,
            request: CheckoutRequest(
              clientTransactionId: token,
              cashReceivedCents: cashReceivedCents,
              discountCents: discountCents,
            ),
          );

      switch (result) {
        case PosSuccess<CheckoutResult>(data: final completed):
          // Clear/rotate the persisted session ONLY AFTER a committed receipt is returned.
          await repo.clearCheckoutSession(
            context: authContext,
            expectedClientTransactionId: token,
          );
          state = CheckoutControllerState(
            clientTransactionId: null,
            isSubmitting: false,
            lastReceipt: completed.receipt,
          );
        case PosError<CheckoutResult>(message: final msg):
          // Keep the SAME persisted clientTransactionId for safe idempotent retries!
          state = state.copyWith(
            clientTransactionId: token,
            isSubmitting: false,
            errorMessage: msg,
          );
      }
      return result;
    } on Object {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage:
            'Checkout could not be completed locally. Your cart is safe.',
      );
      return const PosError<CheckoutResult>(
        'Checkout could not be completed locally. Your cart is safe.',
        code: 'storageError',
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final checkoutControllerProvider =
    NotifierProvider<CheckoutController, CheckoutControllerState>(
  CheckoutController.new,
);
