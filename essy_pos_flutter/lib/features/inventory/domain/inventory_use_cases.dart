import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_repository.dart';

/// Domain use case for receiving new supplier/purchase stock (`PURCHASE_RECEIVED`).
class ReceiveStockUseCase {
  const ReceiveStockUseCase(this._repository);

  final InventoryRepository _repository;

  Future<PosResult<StockAdjustmentResult>> execute({
    required InventoryOperationContext context,
    required String clientOperationId,
    required String productId,
    required int quantityMilli,
    String? referenceId,
    String? note,
    int? businessTimestampEpochMs,
  }) {
    final request = StockAdjustmentRequest(
      clientOperationId: clientOperationId,
      productId: productId,
      movementType: StockMovementType.PURCHASE_RECEIVED,
      quantityMilli: quantityMilli,
      referenceId: referenceId,
      reason: note,
      businessTimestampEpochMs: businessTimestampEpochMs,
    );
    return _RecordValidatedAdjustment(_repository).execute(
      context: context,
      request: request,
    );
  }
}

/// Domain use case for recording manual stock increases, reductions,
/// damaged goods, or expired goods.
class AdjustStockUseCase {
  const AdjustStockUseCase(this._repository);

  final InventoryRepository _repository;

  Future<PosResult<StockAdjustmentResult>> execute({
    required InventoryOperationContext context,
    required StockAdjustmentRequest request,
  }) {
    return _RecordValidatedAdjustment(_repository).execute(
      context: context,
      request: request,
    );
  }
}

class _RecordValidatedAdjustment {
  const _RecordValidatedAdjustment(this._repository);

  final InventoryRepository _repository;

  Future<PosResult<StockAdjustmentResult>> execute({
    required InventoryOperationContext context,
    required StockAdjustmentRequest request,
  }) async {
    final error = InventoryValidator.validateRequest(request);
    if (error != null) {
      return PosError<StockAdjustmentResult>(
        _messageFor(error),
        code: error.name,
      );
    }
    return _repository.recordStockAdjustment(
      context: context,
      request: request,
    );
  }

  static String _messageFor(InventoryErrorCode code) => switch (code) {
        InventoryErrorCode.invalidOperationId =>
          'Invalid stock operation reference.',
        InventoryErrorCode.productNotFound => 'Product not found.',
        InventoryErrorCode.invalidMovementType =>
          'Unsupported stock adjustment type.',
        InventoryErrorCode.quantityMustBePositive =>
          'Quantity must be greater than zero.',
        _ => 'Invalid stock adjustment request.',
      };
}
