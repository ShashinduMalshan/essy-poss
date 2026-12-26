import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

/// Atomic, offline-first Drift/SQLite implementation of [InventoryRepository].
///
/// Guarantees:
/// - Permanent append-only `stock_movements` ledger (no update/delete APIs).
/// - Conditional SQL stock updates preventing negative stock and cross-shop mutations.
/// - Persistent `UNIQUE(client_operation_id)` idempotency across retries and restarts.
/// - Exact integer milli-unit quantities and integer LKR cent valuations.
class DriftInventoryRepository implements InventoryRepository {
  DriftInventoryRepository({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
    Uuid? uuid,
    @visibleForTesting this.beforeCommitHook,
    @visibleForTesting this.beforeStockUpdateHook,
  })  : _db = database,
        _timeProvider = timeProvider,
        _uuid = uuid ?? const Uuid();

  final EssyPosDatabase _db;
  final TimeProvider _timeProvider;
  final Uuid _uuid;

  @visibleForTesting
  final Future<void> Function()? beforeCommitHook;

  @visibleForTesting
  final Future<void> Function(String productId)? beforeStockUpdateHook;

  final Map<String, Future<void>> _shopLocks = <String, Future<void>>{};

  Future<T> _serialized<T>(
    String shopId,
    Future<T> Function() action,
  ) {
    final previous = _shopLocks[shopId] ?? Future<void>.value();
    final completer = Completer<void>();
    final nextLock = previous.whenComplete(() => completer.future);
    _shopLocks[shopId] = nextLock;

    return previous.then((_) async {
      try {
        return await action();
      } finally {
        completer.complete();
        if (identical(_shopLocks[shopId], nextLock)) {
          _shopLocks.remove(shopId);
        }
      }
    });
  }

  @override
  Future<PosResult<StockAdjustmentResult>> recordStockAdjustment({
    required InventoryOperationContext context,
    required StockAdjustmentRequest request,
  }) {
    return _serialized(context.shopId, () async {
      final preErr = InventoryValidator.validateRequest(request);
      if (preErr != null) {
        return PosError<StockAdjustmentResult>(
          _errorMessage(preErr),
          code: preErr.name,
        );
      }

      final opId = request.clientOperationId.trim();
      final normalizedRef = _trimOrNull(request.referenceId);
      final normalizedNote = _trimOrNull(request.reason);

      try {
        return await _db.transaction(() async {
          // 1. Revalidate authenticated shop, device, active user, and active membership
          final authErr = await _validateContextInTx(context);
          if (authErr != null) {
            return authErr;
          }

          // 2. Persistent idempotency check inside the transaction
          final existing = await (_db.select(_db.stockMovements)
                ..where((t) => t.clientOperationId.equals(opId))
                ..limit(1))
              .getSingleOrNull();
          if (existing != null) {
            if (existing.shopId != context.shopId) {
              return const PosError<StockAdjustmentResult>(
                'Operation ID belongs to another shop.',
                code: 'userUnauthorized',
              );
            }
            final existingModel = await _loadMovementByIdInTx(
              shopId: context.shopId,
              movementId: existing.id,
            );
            return PosSuccess<StockAdjustmentResult>(
              StockAdjustmentResult(
                movement: existingModel!,
                wasIdempotentReplay: true,
              ),
            );
          }

          // 3. Re-read live product strictly scoped to context.shopId
          final product = await (_db.select(_db.products)
                ..where(
                  (t) =>
                      t.id.equals(request.productId) &
                      t.shopId.equals(context.shopId),
                )
                ..limit(1))
              .getSingleOrNull();
          if (product == null) {
            return const PosError<StockAdjustmentResult>(
              'Product not found in this shop.',
              code: 'productNotFound',
            );
          }
          if (!product.isActive) {
            return PosError<StockAdjustmentResult>(
              '${product.name} is inactive and cannot be adjusted.',
              code: 'inactiveProduct',
            );
          }

          final unitErr = InventoryValidator.validateQuantityForUnit(
            quantityMilli: request.quantityMilli,
            unitType: product.unitType,
          );
          if (unitErr != null) {
            return PosError<StockAdjustmentResult>(
              _errorMessage(unitErr),
              code: unitErr.name,
            );
          }

          final isInflow = request.movementType.isInflow;
          final signedDelta =
              isInflow ? request.quantityMilli : -request.quantityMilli;

          if (isInflow) {
            try {
              LkrMoney.safeAddCents(
                product.currentStockMilli,
                request.quantityMilli,
              );
            } on MoneyOverflowException {
              return const PosError<StockAdjustmentResult>(
                'Resulting stock quantity exceeds supported numeric limit.',
                code: 'numericOverflow',
              );
            }
          } else if (product.currentStockMilli < request.quantityMilli) {
            final available = LkrMoney.formatQuantity(
              product.currentStockMilli < 0 ? 0 : product.currentStockMilli,
            );
            return PosError<StockAdjustmentResult>(
              'Insufficient stock for ${product.name} '
              '(Available: $available ${product.unitType.displayLabel}).',
              code: 'insufficientStock',
            );
          }

          if (beforeStockUpdateHook != null) {
            await beforeStockUpdateHook!(product.id);
          }

          final now = _timeProvider.nowEpochMs();
          final businessTs = request.businessTimestampEpochMs ?? now;

          // 4. Conditional SQL stock update enforcing shop, active status, and stock floor
          final int affectedRows;
          if (isInflow) {
            affectedRows = await _db.customUpdate(
              '''
              UPDATE products
              SET
                current_stock_milli = current_stock_milli + ?1,
                updated_at_epoch_ms = ?2
              WHERE id = ?3
                AND shop_id = ?4
                AND is_active = 1
              ''',
              variables: [
                Variable.withInt(request.quantityMilli),
                Variable.withInt(now),
                Variable.withString(product.id),
                Variable.withString(context.shopId),
              ],
              updates: {_db.products},
              updateKind: UpdateKind.update,
            );
          } else {
            affectedRows = await _db.customUpdate(
              '''
              UPDATE products
              SET
                current_stock_milli = current_stock_milli - ?1,
                updated_at_epoch_ms = ?2
              WHERE id = ?3
                AND shop_id = ?4
                AND is_active = 1
                AND current_stock_milli >= ?1
              ''',
              variables: [
                Variable.withInt(request.quantityMilli),
                Variable.withInt(now),
                Variable.withString(product.id),
                Variable.withString(context.shopId),
              ],
              updates: {_db.products},
              updateKind: UpdateKind.update,
            );
          }

          if (affectedRows != 1) {
            throw _InventoryAbortException(
              PosError<StockAdjustmentResult>(
                isInflow
                    ? 'Product is inactive or unavailable for stock receipt.'
                    : 'Insufficient stock or inactive product for ${product.name}.',
                code: isInflow ? 'inactiveProduct' : 'insufficientStock',
              ),
            );
          }

          final updatedProduct = await (_db.select(_db.products)
                ..where(
                  (t) =>
                      t.id.equals(product.id) &
                      t.shopId.equals(context.shopId),
                )
                ..limit(1))
              .getSingle();
          final balanceAfter = updatedProduct.currentStockMilli;

          // 5. Append immutable stock_movements ledger row
          final movementId = _uuid.v4();
          await _db.into(_db.stockMovements).insert(
                StockMovementsCompanion.insert(
                  id: movementId,
                  shopId: context.shopId,
                  productId: product.id,
                  deviceId: context.deviceId,
                  userId: context.userId,
                  movementType: request.movementType,
                  quantityDeltaMilli: signedDelta,
                  balanceAfterMilli: balanceAfter,
                  referenceId: Value(normalizedRef),
                  note: Value(normalizedNote),
                  clientOperationId: Value(opId),
                  businessTimestampEpochMs: Value(businessTs),
                  syncStatus: const Value(SyncStatus.PENDING),
                  createdAtEpochMs: now,
                ),
              );

          // 6. Append offline transactional sync outbox event
          await _db.into(_db.syncEvents).insert(
                SyncEventsCompanion.insert(
                  eventId: _uuid.v4(),
                  shopId: context.shopId,
                  deviceId: context.deviceId,
                  entityType: SyncEntityType.STOCK_MOVEMENT,
                  entityId: movementId,
                  operation: SyncOperation.CREATE,
                  payloadJson: jsonEncode(<String, Object?>{
                    'movementId': movementId,
                    'clientOperationId': opId,
                    'shopId': context.shopId,
                    'productId': product.id,
                    'deviceId': context.deviceId,
                    'userId': context.userId,
                    'movementType': request.movementType.name,
                    'quantityDeltaMilli': signedDelta,
                    'balanceAfterMilli': balanceAfter,
                    'referenceId': normalizedRef,
                    'note': normalizedNote,
                    'businessTimestampEpochMs': businessTs,
                    'createdAtEpochMs': now,
                  }),
                  syncStatus: const Value(SyncStatus.PENDING),
                  createdAtEpochMs: now,
                  updatedAtEpochMs: now,
                ),
              );

          if (beforeCommitHook != null) {
            await beforeCommitHook!();
          }

          final savedModel = await _loadMovementByIdInTx(
            shopId: context.shopId,
            movementId: movementId,
          );
          return PosSuccess<StockAdjustmentResult>(
            StockAdjustmentResult(movement: savedModel!),
          );
        });
      } on _InventoryAbortException catch (e) {
        return e.error;
      } on Object {
        return const PosError<StockAdjustmentResult>(
          'Stock adjustment could not be saved locally.',
          code: 'storageError',
        );
      }
    });
  }

  Future<PosError<StockAdjustmentResult>?> _validateContextInTx(
    InventoryOperationContext context,
  ) async {
    final shop = await (_db.select(_db.shops)
          ..where((t) => t.id.equals(context.shopId))
          ..limit(1))
        .getSingleOrNull();
    if (shop == null) {
      return const PosError<StockAdjustmentResult>(
        'Active shop record not found.',
        code: 'shopNotFound',
      );
    }

    final device = await (_db.select(_db.devices)
          ..where(
            (t) =>
                t.id.equals(context.deviceId) &
                t.shopId.equals(context.shopId),
          )
          ..limit(1))
        .getSingleOrNull();
    if (device == null) {
      return const PosError<StockAdjustmentResult>(
        'Device is not registered for this shop.',
        code: 'deviceNotFound',
      );
    }

    if (context.userId.trim().isEmpty) {
      return const PosError<StockAdjustmentResult>(
        'Authenticated user is required.',
        code: 'userNotAuthenticated',
      );
    }

    final user = await (_db.select(_db.users)
          ..where((t) => t.id.equals(context.userId) & t.isActive.equals(true))
          ..limit(1))
        .getSingleOrNull();
    if (user == null) {
      return const PosError<StockAdjustmentResult>(
        'User account is inactive or not found.',
        code: 'userNotAuthenticated',
      );
    }

    final membership = await (_db.select(_db.shopMembers)
          ..where(
            (t) =>
                t.shopId.equals(context.shopId) &
                t.userId.equals(context.userId) &
                t.isActive.equals(true),
          )
          ..limit(1))
        .getSingleOrNull();
    if (membership == null ||
        !RolePermissionPolicy.allows(
          membership.role,
          PosPermission.manageInventory,
        )) {
      return const PosError<StockAdjustmentResult>(
        'User is not authorized to modify inventory for this shop.',
        code: 'userUnauthorized',
      );
    }
    return null;
  }

  // --------------------------------------------------------------------------
  // Indexed & Bounded Inventory Queries
  // --------------------------------------------------------------------------

  static const String _selectProductStockSql = '''
    SELECT
      p.id AS product_id,
      p.shop_id,
      p.name,
      p.barcode,
      p.sku,
      p.category_id,
      c.name AS category_name,
      p.unit_type,
      p.selling_price_cents,
      p.cost_price_cents,
      p.current_stock_milli,
      p.min_stock_milli,
      p.is_active
    FROM products p
    LEFT JOIN categories c ON c.id = p.category_id AND c.shop_id = p.shop_id
  ''';

  static ProductStockItem _mapProductStockRow(QueryRow row) {
    return ProductStockItem(
      productId: row.read<String>('product_id'),
      shopId: row.read<String>('shop_id'),
      name: row.read<String>('name'),
      barcode: row.readNullable<String>('barcode'),
      sku: row.readNullable<String>('sku'),
      categoryId: row.readNullable<String>('category_id'),
      categoryName: row.readNullable<String>('category_name'),
      unitType: UnitType.fromWire(row.read<String>('unit_type')),
      sellingPriceCents: row.read<int>('selling_price_cents'),
      costPriceCents: row.readNullable<int>('cost_price_cents'),
      currentStockMilli: row.read<int>('current_stock_milli'),
      minStockMilli: row.read<int>('min_stock_milli'),
      isActive: row.read<bool>('is_active'),
    );
  }

  Selectable<ProductStockItem> _productStockByIdSelectable({
    required String shopId,
    required String productId,
  }) {
    return _db
        .customSelect(
          '''
          $_selectProductStockSql
          WHERE p.shop_id = ?1 AND p.id = ?2
          LIMIT 1
          ''',
          variables: [
            Variable.withString(shopId),
            Variable.withString(productId),
          ],
          readsFrom: {_db.products, _db.categories},
        )
        .map(_mapProductStockRow);
  }

  @override
  Future<ProductStockItem?> getProductStock({
    required String shopId,
    required String productId,
  }) {
    return _productStockByIdSelectable(shopId: shopId, productId: productId)
        .getSingleOrNull();
  }

  @override
  Stream<ProductStockItem?> watchProductStock({
    required String shopId,
    required String productId,
  }) {
    return _productStockByIdSelectable(shopId: shopId, productId: productId)
        .watchSingleOrNull();
  }

  Selectable<ProductStockItem> _lowStockSelectable({
    required String shopId,
    required int limit,
    required int offset,
  }) {
    final safeLimit = limit.clamp(1, 200);
    final safeOffset = offset < 0 ? 0 : offset;
    return _db
        .customSelect(
          '''
          $_selectProductStockSql
          WHERE p.shop_id = ?1
            AND p.is_active = 1
            AND p.current_stock_milli <= p.min_stock_milli
          ORDER BY p.current_stock_milli ASC, p.name_search_key ASC
          LIMIT ?2 OFFSET ?3
          ''',
          variables: [
            Variable.withString(shopId),
            Variable.withInt(safeLimit),
            Variable.withInt(safeOffset),
          ],
          readsFrom: {_db.products, _db.categories},
        )
        .map(_mapProductStockRow);
  }

  @override
  Future<List<ProductStockItem>> getLowStockProducts({
    required String shopId,
    int limit = 50,
    int offset = 0,
  }) {
    return _lowStockSelectable(shopId: shopId, limit: limit, offset: offset)
        .get();
  }

  @override
  Stream<List<ProductStockItem>> watchLowStockProducts({
    required String shopId,
    int limit = 50,
    int offset = 0,
  }) {
    return _lowStockSelectable(shopId: shopId, limit: limit, offset: offset)
        .watch();
  }

  Selectable<ProductStockItem> _outOfStockSelectable({
    required String shopId,
    required int limit,
    required int offset,
  }) {
    final safeLimit = limit.clamp(1, 200);
    final safeOffset = offset < 0 ? 0 : offset;
    return _db
        .customSelect(
          '''
          $_selectProductStockSql
          WHERE p.shop_id = ?1
            AND p.is_active = 1
            AND p.current_stock_milli <= 0
          ORDER BY p.name_search_key ASC
          LIMIT ?2 OFFSET ?3
          ''',
          variables: [
            Variable.withString(shopId),
            Variable.withInt(safeLimit),
            Variable.withInt(safeOffset),
          ],
          readsFrom: {_db.products, _db.categories},
        )
        .map(_mapProductStockRow);
  }

  @override
  Future<List<ProductStockItem>> getOutOfStockProducts({
    required String shopId,
    int limit = 50,
    int offset = 0,
  }) {
    return _outOfStockSelectable(shopId: shopId, limit: limit, offset: offset)
        .get();
  }

  @override
  Stream<List<ProductStockItem>> watchOutOfStockProducts({
    required String shopId,
    int limit = 50,
    int offset = 0,
  }) {
    return _outOfStockSelectable(shopId: shopId, limit: limit, offset: offset)
        .watch();
  }

  static const String _selectMovementSql = '''
    SELECT
      m.id,
      m.shop_id,
      m.product_id,
      p.name AS product_name,
      p.unit_type AS product_unit_type,
      m.device_id,
      m.user_id,
      u.full_name AS user_name,
      m.movement_type,
      m.quantity_delta_milli,
      m.balance_after_milli,
      m.reference_id,
      m.note,
      m.client_operation_id,
      CASE
        WHEN m.business_timestamp_epoch_ms > 0 THEN m.business_timestamp_epoch_ms
        ELSE m.created_at_epoch_ms
      END AS effective_business_ts,
      m.created_at_epoch_ms,
      m.sync_status
    FROM stock_movements m
    INNER JOIN products p ON p.id = m.product_id
    INNER JOIN users u ON u.id = m.user_id
  ''';

  static StockMovementModel _mapMovementRow(QueryRow row) {
    return StockMovementModel(
      id: row.read<String>('id'),
      shopId: row.read<String>('shop_id'),
      productId: row.read<String>('product_id'),
      productName: row.read<String>('product_name'),
      unitType: UnitType.fromWire(row.read<String>('product_unit_type')),
      deviceId: row.read<String>('device_id'),
      userId: row.read<String>('user_id'),
      userName: row.read<String>('user_name'),
      movementType:
          StockMovementType.fromWire(row.read<String>('movement_type')),
      quantityDeltaMilli: row.read<int>('quantity_delta_milli'),
      balanceAfterMilli: row.read<int>('balance_after_milli'),
      referenceId: row.readNullable<String>('reference_id'),
      note: row.readNullable<String>('note'),
      clientOperationId: row.readNullable<String>('client_operation_id'),
      businessTimestampEpochMs: row.read<int>('effective_business_ts'),
      createdAtEpochMs: row.read<int>('created_at_epoch_ms'),
      syncStatus: SyncStatus.fromWire(row.read<String>('sync_status')),
    );
  }

  Future<StockMovementModel?> _loadMovementByIdInTx({
    required String shopId,
    required String movementId,
  }) {
    return _db
        .customSelect(
          '''
          $_selectMovementSql
          WHERE m.shop_id = ?1 AND m.id = ?2
          LIMIT 1
          ''',
          variables: [
            Variable.withString(shopId),
            Variable.withString(movementId),
          ],
          readsFrom: {_db.stockMovements, _db.products, _db.users},
        )
        .map(_mapMovementRow)
        .getSingleOrNull();
  }

  Selectable<StockMovementModel> _movementHistorySelectable({
    required String shopId,
    required StockMovementFilter filter,
  }) {
    final safeLimit = filter.limit.clamp(1, 200);
    final safeOffset = filter.offset < 0 ? 0 : filter.offset;
    final variables = <Variable<Object>>[Variable.withString(shopId)];
    final whereClauses = <String>['m.shop_id = ?1'];

    if (filter.productId != null && filter.productId!.trim().isNotEmpty) {
      variables.add(Variable.withString(filter.productId!.trim()));
      whereClauses.add('m.product_id = ?${variables.length}');
    }
    if (filter.movementType != null) {
      variables.add(Variable.withString(filter.movementType!.name));
      whereClauses.add('m.movement_type = ?${variables.length}');
    }
    if (filter.fromEpochMs != null) {
      variables.add(Variable.withInt(filter.fromEpochMs!));
      whereClauses.add(
        'COALESCE(NULLIF(m.business_timestamp_epoch_ms, 0), m.created_at_epoch_ms) >= ?${variables.length}',
      );
    }
    if (filter.toEpochMs != null) {
      variables.add(Variable.withInt(filter.toEpochMs!));
      whereClauses.add(
        'COALESCE(NULLIF(m.business_timestamp_epoch_ms, 0), m.created_at_epoch_ms) <= ?${variables.length}',
      );
    }

    variables.add(Variable.withInt(safeLimit));
    final limitIdx = variables.length;
    variables.add(Variable.withInt(safeOffset));
    final offsetIdx = variables.length;

    return _db
        .customSelect(
          '''
          $_selectMovementSql
          WHERE ${whereClauses.join(' AND ')}
          ORDER BY effective_business_ts DESC, m.created_at_epoch_ms DESC
          LIMIT ?$limitIdx OFFSET ?$offsetIdx
          ''',
          variables: variables,
          readsFrom: {_db.stockMovements, _db.products, _db.users},
        )
        .map(_mapMovementRow);
  }

  @override
  Future<List<StockMovementModel>> getMovementHistory({
    required String shopId,
    StockMovementFilter filter = const StockMovementFilter(),
  }) {
    return _movementHistorySelectable(shopId: shopId, filter: filter).get();
  }

  @override
  Stream<List<StockMovementModel>> watchMovementHistory({
    required String shopId,
    StockMovementFilter filter = const StockMovementFilter(),
  }) {
    return _movementHistorySelectable(shopId: shopId, filter: filter).watch();
  }

  List<CategoryStockTotal> _aggregateCategoryTotals(
    List<ProductStockItem> activeProducts,
  ) {
    final grouped = <String?, List<ProductStockItem>>{};
    for (final p in activeProducts) {
      grouped.putIfAbsent(p.categoryId, () => <ProductStockItem>[]).add(p);
    }

    final results = <CategoryStockTotal>[];
    for (final entry in grouped.entries) {
      final items = entry.value;
      final categoryName = items.first.categoryName ?? 'Uncategorized';
      var lowCount = 0;
      var outCount = 0;
      var totalMilli = 0;
      var retailCents = 0;
      var costCents = 0;
      var completeCost = true;

      for (final item in items) {
        if (item.isOutOfStock) {
          outCount++;
        }
        if (item.isLowStock) {
          lowCount++;
        }
        totalMilli += item.currentStockMilli;
        retailCents =
            LkrMoney.safeAddCents(retailCents, item.retailStockValueCents);
        final cVal = item.costStockValueCents;
        if (cVal == null) {
          completeCost = false;
        } else {
          costCents = LkrMoney.safeAddCents(costCents, cVal);
        }
      }

      results.add(
        CategoryStockTotal(
          categoryId: entry.key,
          categoryName: categoryName,
          activeProductCount: items.length,
          lowStockCount: lowCount,
          outOfStockCount: outCount,
          totalStockMilli: totalMilli,
          retailValueCents: retailCents,
          costValueCents: costCents,
          hasCompleteCostData: completeCost,
        ),
      );
    }

    results.sort(
      (a, b) =>
          a.categoryName.toLowerCase().compareTo(b.categoryName.toLowerCase()),
    );
    return results;
  }

  Selectable<ProductStockItem> _activeProductsForValuationSelectable(
    String shopId,
  ) {
    return _db
        .customSelect(
          '''
          $_selectProductStockSql
          WHERE p.shop_id = ?1 AND p.is_active = 1
          ORDER BY p.category_id ASC, p.name_search_key ASC
          ''',
          variables: [Variable.withString(shopId)],
          readsFrom: {_db.products, _db.categories},
        )
        .map(_mapProductStockRow);
  }

  @override
  Future<List<CategoryStockTotal>> getCategoryStockTotals({
    required String shopId,
  }) async {
    final active = await _activeProductsForValuationSelectable(shopId).get();
    return _aggregateCategoryTotals(active);
  }

  @override
  Stream<List<CategoryStockTotal>> watchCategoryStockTotals({
    required String shopId,
  }) {
    return _activeProductsForValuationSelectable(shopId)
        .watch()
        .map(_aggregateCategoryTotals);
  }

  @override
  Stream<InventoryOverviewSummary> watchInventoryOverview({
    required String shopId,
  }) {
    return _db
        .customSelect(
          '''
          SELECT
            (SELECT COUNT(*) FROM stock_movements WHERE shop_id = ?1) AS movement_count
          ''',
          variables: [Variable.withString(shopId)],
          readsFrom: {_db.products, _db.stockMovements},
        )
        .watchSingle()
        .asyncMap((countRow) async {
          final active =
              await _activeProductsForValuationSelectable(shopId).get();
          var lowCount = 0;
          var outCount = 0;
          var totalRetailCents = 0;
          for (final item in active) {
            if (item.isOutOfStock) {
              outCount++;
            }
            if (item.isLowStock) {
              lowCount++;
            }
            totalRetailCents = LkrMoney.safeAddCents(
              totalRetailCents,
              item.retailStockValueCents,
            );
          }
          return InventoryOverviewSummary(
            activeProductCount: active.length,
            lowStockCount: lowCount,
            outOfStockCount: outCount,
            totalRetailValueCents: totalRetailCents,
            totalMovementCount: countRow.read<int>('movement_count'),
          );
        });
  }

  static String? _trimOrNull(String? value) {
    if (value == null) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _errorMessage(InventoryErrorCode code) => switch (code) {
        InventoryErrorCode.invalidOperationId =>
          'Invalid stock operation reference.',
        InventoryErrorCode.productNotFound => 'Product not found.',
        InventoryErrorCode.inactiveProduct =>
          'Inactive products cannot be adjusted.',
        InventoryErrorCode.invalidMovementType =>
          'Unsupported stock movement type.',
        InventoryErrorCode.quantityMustBePositive =>
          'Quantity must be greater than zero.',
        InventoryErrorCode.wholeUnitRequired =>
          'This product only supports whole-number quantities.',
        InventoryErrorCode.insufficientStock => 'Insufficient stock available.',
        InventoryErrorCode.numericOverflow =>
          'Stock quantity exceeds supported numeric limit.',
        _ => 'Stock adjustment failed.',
      };
}

class _InventoryAbortException implements Exception {
  const _InventoryAbortException(this.error);

  final PosError<StockAdjustmentResult> error;
}
