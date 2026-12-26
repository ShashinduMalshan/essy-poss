import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';

/// Offline-first inventory ledger repository contract.
///
/// Intentionally exposes ZERO edit or delete methods on `stock_movements`
/// to preserve permanent historical ledger integrity.
abstract interface class InventoryRepository {
  /// Atomically updates `products.current_stock_milli` (via conditional SQL)
  /// and inserts an immutable `stock_movements` row + `sync_events` outbox entry
  /// inside one SQLite transaction with persistent `client_operation_id` idempotency.
  Future<PosResult<StockAdjustmentResult>> recordStockAdjustment({
    required InventoryOperationContext context,
    required StockAdjustmentRequest request,
  });

  /// Returns current stock info for a single product scoped to [shopId].
  Future<ProductStockItem?> getProductStock({
    required String shopId,
    required String productId,
  });

  /// Streams current stock info for a single product scoped to [shopId].
  Stream<ProductStockItem?> watchProductStock({
    required String shopId,
    required String productId,
  });

  /// Returns active low-stock products (`current_stock_milli <= min_stock_milli`),
  /// bounded by [limit] and [offset].
  Future<List<ProductStockItem>> getLowStockProducts({
    required String shopId,
    int limit = 50,
    int offset = 0,
  });

  /// Streams active low-stock products scoped to [shopId].
  Stream<List<ProductStockItem>> watchLowStockProducts({
    required String shopId,
    int limit = 50,
    int offset = 0,
  });

  /// Returns active out-of-stock products (`current_stock_milli <= 0`),
  /// bounded by [limit] and [offset].
  Future<List<ProductStockItem>> getOutOfStockProducts({
    required String shopId,
    int limit = 50,
    int offset = 0,
  });

  /// Streams active out-of-stock products scoped to [shopId].
  Stream<List<ProductStockItem>> watchOutOfStockProducts({
    required String shopId,
    int limit = 50,
    int offset = 0,
  });

  /// Returns bounded, indexed stock movement history matching [filter].
  Future<List<StockMovementModel>> getMovementHistory({
    required String shopId,
    StockMovementFilter filter = const StockMovementFilter(),
  });

  /// Streams bounded, indexed stock movement history matching [filter].
  Stream<List<StockMovementModel>> watchMovementHistory({
    required String shopId,
    StockMovementFilter filter = const StockMovementFilter(),
  });

  /// Returns exact integer stock totals and LKR cent valuations grouped by category.
  Future<List<CategoryStockTotal>> getCategoryStockTotals({
    required String shopId,
  });

  /// Streams category stock totals scoped to [shopId].
  Stream<List<CategoryStockTotal>> watchCategoryStockTotals({
    required String shopId,
  });

  /// Streams overall inventory metrics for [shopId].
  Stream<InventoryOverviewSummary> watchInventoryOverview({
    required String shopId,
  });
}
