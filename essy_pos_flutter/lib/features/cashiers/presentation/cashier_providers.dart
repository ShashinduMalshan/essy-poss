import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Loads all shop staff accounts (active & inactive) via OWNER-authorized
/// [CashierRepository.listShopCashiers] using the live verified session context.
final shopCashiersProvider =
    FutureProvider<List<CashierAccountModel>>((ref) async {
  final actor = ref.watch(
    authenticatedSessionContextProvider.select((s) => s?.toActorContext()),
  );
  if (actor == null) {
    return const <CashierAccountModel>[];
  }
  final result =
      await ref.watch(cashierRepositoryProvider).listShopCashiers(actor: actor);
  return switch (result) {
    PosSuccess<List<CashierAccountModel>>(data: final list) => list,
    PosError<List<CashierAccountModel>>() => const <CashierAccountModel>[],
  };
});

@immutable
class CashierManagementState {
  const CashierManagementState({
    this.isSubmitting = false,
  });

  final bool isSubmitting;
}

/// Manages OWNER-authorized cashier creation, editing, shop-scoped activation,
/// and PIN resets with synchronous duplicate-submission protection.
class CashierManagementController extends Notifier<CashierManagementState> {
  @override
  CashierManagementState build() {
    ref.watch(
      authenticatedSessionContextProvider.select(
        (s) => s == null ? null : (s.shopId, s.userId, s.deviceId),
      ),
    );
    return const CashierManagementState();
  }

  Future<PosResult<CashierAccountModel>> createCashier(
    CreateCashierInput input,
  ) async {
    if (state.isSubmitting) {
      return const PosError<CashierAccountModel>(
        'A staff update is already in progress.',
        code: 'busy',
      );
    }
    final session = ref.read(authenticatedSessionContextProvider);
    if (session == null) {
      return const PosError<CashierAccountModel>(
        'An active authenticated session is required.',
        code: 'sessionNotAuthenticated',
      );
    }

    state = const CashierManagementState(isSubmitting: true);
    try {
      final result = await ref.read(cashierRepositoryProvider).createCashier(
            actor: session.toActorContext(),
            input: input,
          );
      if (result is PosSuccess<CashierAccountModel>) {
        ref.invalidate(shopCashiersProvider);
        ref.invalidate(activeShopCashiersProvider);
      }
      return result;
    } finally {
      state = const CashierManagementState(isSubmitting: false);
    }
  }

  Future<PosResult<CashierAccountModel>> updateCashier(
    UpdateCashierInput input,
  ) async {
    if (state.isSubmitting) {
      return const PosError<CashierAccountModel>(
        'A staff update is already in progress.',
        code: 'busy',
      );
    }
    final session = ref.read(authenticatedSessionContextProvider);
    if (session == null) {
      return const PosError<CashierAccountModel>(
        'An active authenticated session is required.',
        code: 'sessionNotAuthenticated',
      );
    }

    state = const CashierManagementState(isSubmitting: true);
    try {
      final result = await ref.read(cashierRepositoryProvider).updateCashier(
            actor: session.toActorContext(),
            input: input,
          );
      if (result is PosSuccess<CashierAccountModel>) {
        ref.invalidate(shopCashiersProvider);
        ref.invalidate(activeShopCashiersProvider);
      }
      return result;
    } finally {
      state = const CashierManagementState(isSubmitting: false);
    }
  }

  Future<PosResult<void>> resetCashierPin(ResetCashierPinInput input) async {
    if (state.isSubmitting) {
      return const PosError<void>(
        'A staff update is already in progress.',
        code: 'busy',
      );
    }
    final session = ref.read(authenticatedSessionContextProvider);
    if (session == null) {
      return const PosError<void>(
        'An active authenticated session is required.',
        code: 'sessionNotAuthenticated',
      );
    }

    state = const CashierManagementState(isSubmitting: true);
    try {
      final result = await ref.read(cashierRepositoryProvider).resetCashierPin(
            actor: session.toActorContext(),
            input: input,
          );
      if (result is PosSuccess<void>) {
        ref.invalidate(shopCashiersProvider);
      }
      return result;
    } finally {
      state = const CashierManagementState(isSubmitting: false);
    }
  }
}

final cashierManagementControllerProvider =
    NotifierProvider<CashierManagementController, CashierManagementState>(
  CashierManagementController.new,
);
