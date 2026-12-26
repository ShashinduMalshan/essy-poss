import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:flutter/foundation.dart';

/// Authenticated application session context used to scope and authorize
/// inventory ledger mutations.
@immutable
class InventoryOperationContext {
  const InventoryOperationContext({
    required this.shopId,
    required this.deviceId,
    required this.userId,
  });

  final String shopId;
  final String deviceId;
  final String userId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InventoryOperationContext &&
            shopId == other.shopId &&
            deviceId == other.deviceId &&
            userId == other.userId;
  }

  @override
  int get hashCode => Object.hash(shopId, deviceId, userId);
}

enum InventoryErrorCode {
  invalidOperationId,
  shopNotFound,
  deviceNotFound,
  userNotAuthenticated,
  userUnauthorized,
  productNotFound,
  inactiveProduct,
  invalidMovementType,
  quantityMustBePositive,
  wholeUnitRequired,
  insufficientStock,
  numericOverflow,
  storageError,
}

/// Immutable request to record a stock adjustment or stock receipt.
///
/// [quantityMilli] is ALWAYS strictly positive (`> 0`); the sign of the ledger
/// delta is determined by [movementType].
/// [clientOperationId] must remain stable across retries of the same submission
/// so SQLite `UNIQUE(client_operation_id)` prevents duplicate adjustments.
@immutable
class StockAdjustmentRequest {
  const StockAdjustmentRequest({
    required this.clientOperationId,
    required this.productId,
    required this.movementType,
    required this.quantityMilli,
    this.referenceId,
    this.reason,
    this.businessTimestampEpochMs,
  });

  final String clientOperationId;
  final String productId;
  final StockMovementType movementType;
  final int quantityMilli;
  final String? referenceId;
  final String? reason;
  final int? businessTimestampEpochMs;
}

/// Immutable domain view of a persisted `stock_movements` ledger record.
@immutable
class StockMovementModel {
  const StockMovementModel({
    required this.id,
    required this.shopId,
    required this.productId,
    required this.productName,
    required this.unitType,
    required this.deviceId,
    required this.userId,
    required this.userName,
    required this.movementType,
    required this.quantityDeltaMilli,
    required this.balanceAfterMilli,
    this.referenceId,
    this.note,
    this.clientOperationId,
    required this.businessTimestampEpochMs,
    required this.createdAtEpochMs,
    required this.syncStatus,
  });

  final String id;
  final String shopId;
  final String productId;
  final String productName;
  final UnitType unitType;
  final String deviceId;
  final String userId;
  final String userName;
  final StockMovementType movementType;
  final int quantityDeltaMilli;
  final int balanceAfterMilli;
  final String? referenceId;
  final String? note;
  final String? clientOperationId;
  final int businessTimestampEpochMs;
  final int createdAtEpochMs;
  final SyncStatus syncStatus;

  int get absoluteQuantityMilli => quantityDeltaMilli.abs();
  bool get isIncrease => quantityDeltaMilli >= 0;
}

@immutable
class StockAdjustmentResult {
  const StockAdjustmentResult({
    required this.movement,
    this.wasIdempotentReplay = false,
  });

  final StockMovementModel movement;
  final bool wasIdempotentReplay;
}

/// Immutable stock snapshot for an active product.
@immutable
class ProductStockItem {
  const ProductStockItem({
    required this.productId,
    required this.shopId,
    required this.name,
    this.barcode,
    this.sku,
    this.categoryId,
    this.categoryName,
    required this.unitType,
    required this.sellingPriceCents,
    this.costPriceCents,
    required this.currentStockMilli,
    required this.minStockMilli,
    required this.isActive,
  });

  final String productId;
  final String shopId;
  final String name;
  final String? barcode;
  final String? sku;
  final String? categoryId;
  final String? categoryName;
  final UnitType unitType;
  final int sellingPriceCents;
  final int? costPriceCents;
  final int currentStockMilli;
  final int minStockMilli;
  final bool isActive;

  bool get isOutOfStock => currentStockMilli <= 0;
  bool get isLowStock => currentStockMilli <= minStockMilli;

  /// Exact integer LKR cents retail valuation for this product's current stock.
  int get retailStockValueCents => currentStockMilli <= 0
      ? 0
      : LkrMoney.lineTotalCents(sellingPriceCents, currentStockMilli);

  /// Exact integer LKR cents cost valuation when cost price is recorded.
  int? get costStockValueCents {
    final cost = costPriceCents;
    if (cost == null) {
      return null;
    }
    return currentStockMilli <= 0
        ? 0
        : LkrMoney.lineTotalCents(cost, currentStockMilli);
  }
}

/// Immutable category-level stock totals computed strictly in integer milli-units
/// and integer LKR cents.
@immutable
class CategoryStockTotal {
  const CategoryStockTotal({
    required this.categoryId,
    required this.categoryName,
    required this.activeProductCount,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalStockMilli,
    required this.retailValueCents,
    required this.costValueCents,
    required this.hasCompleteCostData,
  });

  final String? categoryId;
  final String categoryName;
  final int activeProductCount;
  final int lowStockCount;
  final int outOfStockCount;
  final int totalStockMilli;
  final int retailValueCents;
  final int costValueCents;
  final bool hasCompleteCostData;
}

/// High-level offline inventory overview metrics for a shop.
@immutable
class InventoryOverviewSummary {
  const InventoryOverviewSummary({
    required this.activeProductCount,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalRetailValueCents,
    required this.totalMovementCount,
  });

  final int activeProductCount;
  final int lowStockCount;
  final int outOfStockCount;
  final int totalRetailValueCents;
  final int totalMovementCount;
}

/// Query filter for bounded, indexed stock movement history queries.
@immutable
class StockMovementFilter {
  const StockMovementFilter({
    this.productId,
    this.movementType,
    this.fromEpochMs,
    this.toEpochMs,
    this.limit = 50,
    this.offset = 0,
  });

  final String? productId;
  final StockMovementType? movementType;
  final int? fromEpochMs;
  final int? toEpochMs;
  final int limit;
  final int offset;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is StockMovementFilter &&
            productId == other.productId &&
            movementType == other.movementType &&
            fromEpochMs == other.fromEpochMs &&
            toEpochMs == other.toEpochMs &&
            limit == other.limit &&
            offset == other.offset;
  }

  @override
  int get hashCode => Object.hash(
        productId,
        movementType,
        fromEpochMs,
        toEpochMs,
        limit,
        offset,
      );
}

/// Pure domain validation helpers for stock adjustment operations.
abstract final class InventoryValidator {
  static const Set<StockMovementType> allowedAdjustmentTypes =
      <StockMovementType>{
    StockMovementType.PURCHASE_RECEIVED,
    StockMovementType.MANUAL_ADJUSTMENT_IN,
    StockMovementType.MANUAL_ADJUSTMENT_OUT,
    StockMovementType.DAMAGED,
    StockMovementType.EXPIRED,
  };

  static InventoryErrorCode? validateRequest(StockAdjustmentRequest request) {
    if (request.clientOperationId.trim().isEmpty) {
      return InventoryErrorCode.invalidOperationId;
    }
    if (request.productId.trim().isEmpty) {
      return InventoryErrorCode.productNotFound;
    }
    if (!allowedAdjustmentTypes.contains(request.movementType)) {
      return InventoryErrorCode.invalidMovementType;
    }
    if (request.quantityMilli <= 0) {
      return InventoryErrorCode.quantityMustBePositive;
    }
    return null;
  }

  static InventoryErrorCode? validateQuantityForUnit({
    required int quantityMilli,
    required UnitType unitType,
  }) {
    if (quantityMilli <= 0) {
      return InventoryErrorCode.quantityMustBePositive;
    }
    if (!unitType.allowsDecimal &&
        quantityMilli % LkrMoney.milliUnitsPerWhole != 0) {
      return InventoryErrorCode.wholeUnitRequired;
    }
    return null;
  }
}
