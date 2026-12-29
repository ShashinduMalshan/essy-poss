import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/inventory/data/drift_inventory_repository.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_repository.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_use_cases.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return DriftInventoryRepository(
    database: ref.watch(essyPosDatabaseProvider),
    timeProvider: ref.watch(timeProvider),
  );
});

final receiveStockUseCaseProvider = Provider<ReceiveStockUseCase>((ref) {
  return ReceiveStockUseCase(ref.watch(inventoryRepositoryProvider));
});

final adjustStockUseCaseProvider = Provider<AdjustStockUseCase>((ref) {
  return AdjustStockUseCase(ref.watch(inventoryRepositoryProvider));
});

final authenticatedInventoryContextProvider =
    Provider<InventoryOperationContext?>((ref) {
  return ref.watch(
    authenticatedSessionContextProvider.select(
      (s) => s == null
          ? null
          : InventoryOperationContext(
              shopId: s.shopId,
              deviceId: s.deviceId,
              userId: s.userId,
            ),
    ),
  );
});

final inventoryOverviewProvider =
    StreamProvider<InventoryOverviewSummary>((ref) {
  final ctx = ref.watch(authenticatedInventoryContextProvider);
  if (ctx == null) {
    return const Stream<InventoryOverviewSummary>.empty();
  }
  return ref
      .watch(inventoryRepositoryProvider)
      .watchInventoryOverview(shopId: ctx.shopId);
});

final categoryStockTotalsProvider =
    StreamProvider<List<CategoryStockTotal>>((ref) {
  final ctx = ref.watch(authenticatedInventoryContextProvider);
  if (ctx == null) {
    return const Stream<List<CategoryStockTotal>>.empty();
  }
  return ref
      .watch(inventoryRepositoryProvider)
      .watchCategoryStockTotals(shopId: ctx.shopId);
});

final lowStockProductsProvider = StreamProvider<List<ProductStockItem>>((ref) {
  final ctx = ref.watch(authenticatedInventoryContextProvider);
  if (ctx == null) {
    return const Stream<List<ProductStockItem>>.empty();
  }
  return ref
      .watch(inventoryRepositoryProvider)
      .watchLowStockProducts(shopId: ctx.shopId);
});

final outOfStockProductsProvider =
    StreamProvider<List<ProductStockItem>>((ref) {
  final ctx = ref.watch(authenticatedInventoryContextProvider);
  if (ctx == null) {
    return const Stream<List<ProductStockItem>>.empty();
  }
  return ref
      .watch(inventoryRepositoryProvider)
      .watchOutOfStockProducts(shopId: ctx.shopId);
});

final activeInventoryProductsProvider =
    StreamProvider<List<ProductModel>>((ref) {
  final ctx = ref.watch(authenticatedInventoryContextProvider);
  if (ctx == null) {
    return const Stream<List<ProductModel>>.empty();
  }
  return ref.watch(productRepositoryProvider).watchProducts(
        shopId: ctx.shopId,
        filter: const ProductSearchFilter(
          statusFilter: ProductStatusFilter.activeOnly,
          limit: 200,
        ),
      );
});

final stockMovementHistoryProvider =
    StreamProvider.family<List<StockMovementModel>, StockMovementFilter>(
        (ref, filter) {
  final ctx = ref.watch(authenticatedInventoryContextProvider);
  if (ctx == null) {
    return const Stream<List<StockMovementModel>>.empty();
  }
  return ref
      .watch(inventoryRepositoryProvider)
      .watchMovementHistory(shopId: ctx.shopId, filter: filter);
});

@immutable
class InventoryActionState {
  const InventoryActionState({
    this.pendingOperationId,
    this.isSubmitting = false,
    this.errorMessage,
    this.lastMovement,
  });

  final String? pendingOperationId;
  final bool isSubmitting;
  final String? errorMessage;
  final StockMovementModel? lastMovement;

  InventoryActionState copyWith({
    String? pendingOperationId,
    bool clearOperationId = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    StockMovementModel? lastMovement,
  }) {
    return InventoryActionState(
      pendingOperationId: clearOperationId
          ? null
          : (pendingOperationId ?? this.pendingOperationId),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastMovement: lastMovement ?? this.lastMovement,
    );
  }
}

/// Manages duplicate-protected stock receipt and stock adjustment submissions.
///
/// Maintains a stable `clientOperationId` across retries of an unfinished
/// submission and rotates it only after `PosSuccess`.
class InventoryActionController extends Notifier<InventoryActionState> {
  static const Uuid _uuid = Uuid();

  @override
  InventoryActionState build() {
    // INT-03: Reset in-memory operation ID and last movement when the
    // authenticated cashier, shop, or device changes.
    ref.watch(
      authenticatedSessionContextProvider.select(
        (s) => s == null ? null : (s.shopId, s.userId, s.deviceId),
      ),
    );
    return const InventoryActionState();
  }

  String ensureOperationId() {
    final existing = state.pendingOperationId;
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final generated = _uuid.v4();
    state = state.copyWith(pendingOperationId: generated, clearError: true);
    return generated;
  }

  Future<PosResult<StockAdjustmentResult>?> submitReceiveStock({
    required String productId,
    required int quantityMilli,
    String? referenceId,
    String? note,
  }) {
    return submitAdjustment(
      productId: productId,
      movementType: StockMovementType.PURCHASE_RECEIVED,
      quantityMilli: quantityMilli,
      referenceId: referenceId,
      reason: note,
    );
  }

  Future<PosResult<StockAdjustmentResult>?> submitAdjustment({
    required String productId,
    required StockMovementType movementType,
    required int quantityMilli,
    String? referenceId,
    String? reason,
  }) async {
    if (state.isSubmitting) {
      return null;
    }
    final ctx = ref.read(authenticatedInventoryContextProvider);
    if (ctx == null) {
      const err = PosError<StockAdjustmentResult>(
        'Local shop session is not ready.',
        code: 'shopNotFound',
      );
      state = state.copyWith(errorMessage: err.message);
      return err;
    }

    final opId = ensureOperationId();
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final result = await ref.read(adjustStockUseCaseProvider).execute(
            context: ctx,
            request: StockAdjustmentRequest(
              clientOperationId: opId,
              productId: productId,
              movementType: movementType,
              quantityMilli: quantityMilli,
              referenceId: referenceId,
              reason: reason,
            ),
          );

      switch (result) {
        case PosSuccess<StockAdjustmentResult>(data: final saved):
          state = InventoryActionState(
            pendingOperationId: null,
            isSubmitting: false,
            lastMovement: saved.movement,
          );
        case PosError<StockAdjustmentResult>(message: final msg):
          state = state.copyWith(
            pendingOperationId: opId,
            isSubmitting: false,
            errorMessage: msg,
          );
      }
      return result;
    } on Object {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Stock update could not be saved locally.',
      );
      return const PosError<StockAdjustmentResult>(
        'Stock update could not be saved locally.',
        code: 'storageError',
      );
    }
  }

  void resetFormSession() {
    state = const InventoryActionState();
  }
}

final inventoryActionControllerProvider =
    NotifierProvider<InventoryActionController, InventoryActionState>(
  InventoryActionController.new,
);
