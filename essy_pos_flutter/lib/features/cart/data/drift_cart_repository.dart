import 'dart:async';

import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_repository.dart';

/// Crash-resilient Drift/SQLite implementation of [CartRepository].
///
/// - Uses `cart_draft_items` scoped strictly by `(shop_id, cashier_id, device_id, product_id)`.
/// - Always joins live `products` on read so deactivation and price changes are detected immediately.
/// - Serializes concurrent mutations per [CartScope] and wraps every write in a SQLite transaction.
class DriftCartRepository implements CartRepository {
  DriftCartRepository({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
  })  : _db = database,
        _timeProvider = timeProvider;

  final EssyPosDatabase _db;
  final TimeProvider _timeProvider;

  /// Per-scope async serialization chains preventing lost updates during rapid concurrent taps.
  final Map<CartScope, Future<void>> _scopeLocks = <CartScope, Future<void>>{};

  Future<T> _serialized<T>(CartScope scope, Future<T> Function() action) {
    final previous = _scopeLocks[scope] ?? Future<void>.value();
    final completer = Completer<void>();
    final nextLock = previous.whenComplete(() => completer.future);
    _scopeLocks[scope] = nextLock;

    return previous.then((_) async {
      try {
        return await action();
      } finally {
        completer.complete();
        if (identical(_scopeLocks[scope], nextLock)) {
          _scopeLocks.remove(scope);
        }
      }
    });
  }

  Selectable<CartItemModel> _buildCartQuery(CartScope scope) {
    return _db.customSelect(
      '''
          SELECT
            d.shop_id,
            d.cashier_id,
            d.device_id,
            d.product_id,
            d.quantity_milli,
            d.unit_price_cents_snapshot,
            d.added_order,
            d.updated_at_epoch_ms,
            p.id AS joined_product_id,
            p.name AS product_name,
            p.unit_type AS unit_type,
            p.selling_price_cents AS current_unit_price_cents,
            p.current_stock_milli AS current_stock_milli,
            p.is_active AS is_product_active,
            p.barcode AS barcode,
            p.sku AS sku,
            p.image_url AS image_url
          FROM cart_draft_items d
          LEFT JOIN products p
            ON p.id = d.product_id AND p.shop_id = d.shop_id
          WHERE d.shop_id = ?1
            AND d.cashier_id = ?2
            AND d.device_id = ?3
          ORDER BY d.added_order ASC, d.product_id ASC
          ''',
      variables: [
        Variable.withString(scope.shopId),
        Variable.withString(scope.cashierId),
        Variable.withString(scope.deviceId),
      ],
      readsFrom: {_db.cartDraftItems, _db.products},
    ).map((row) {
      final isMissing = row.readNullable<String>('joined_product_id') == null;
      final snapshotPriceCents = row.read<int>('unit_price_cents_snapshot');
      final rawUnitType = row.readNullable<String>('unit_type');
      return CartItemModel(
        shopId: row.read<String>('shop_id'),
        cashierId: row.read<String>('cashier_id'),
        deviceId: row.read<String>('device_id'),
        productId: row.read<String>('product_id'),
        productName: row.readNullable<String>('product_name') ??
            row.read<String>('product_id'),
        unitType:
            rawUnitType != null ? UnitType.fromWire(rawUnitType) : UnitType.PCS,
        quantityMilli: row.read<int>('quantity_milli'),
        snapshotUnitPriceCents: snapshotPriceCents,
        currentUnitPriceCents: isMissing
            ? snapshotPriceCents
            : row.read<int>('current_unit_price_cents'),
        currentStockMilli: isMissing ? 0 : row.read<int>('current_stock_milli'),
        isProductActive:
            isMissing ? false : row.read<bool>('is_product_active'),
        isProductMissing: isMissing,
        addedOrder: row.read<int>('added_order'),
        updatedAtEpochMs: row.read<int>('updated_at_epoch_ms'),
        barcode: row.readNullable<String>('barcode'),
        sku: row.readNullable<String>('sku'),
        imageUrl: row.readNullable<String>('image_url'),
      );
    });
  }

  @override
  Stream<CartSummary> watchCart(CartScope scope) {
    return _buildCartQuery(scope).watch().map(CartSummary.fromItems);
  }

  @override
  Future<CartSummary> getCart(CartScope scope) async {
    final items = await _buildCartQuery(scope).get();
    return CartSummary.fromItems(items);
  }

  @override
  Future<PosResult<CartSummary>> addProduct({
    required CartScope scope,
    required String productId,
    int quantityMilli = 1000,
  }) {
    return _serialized(scope, () async {
      if (quantityMilli <= 0) {
        return PosError(
          _errorMessage(CartErrorCode.quantityMustBePositive),
          code: CartErrorCode.quantityMustBePositive.name,
        );
      }
      final now = _timeProvider.nowEpochMs();
      try {
        return await _db.transaction(() async {
          final product = await _loadLiveProduct(scope.shopId, productId);
          if (product == null) {
            return PosError(
              _errorMessage(CartErrorCode.productNotFound),
              code: CartErrorCode.productNotFound.name,
            );
          }
          if (!product.isActive) {
            return PosError(
              _errorMessage(CartErrorCode.productInactive),
              code: CartErrorCode.productInactive.name,
            );
          }

          final existing = await _loadDraftRow(scope, productId);
          if (existing == null) {
            final qtyError = CartValidator.validateQuantity(
              quantityMilli: quantityMilli,
              unitType: product.unitType,
              unitPriceCents: product.sellingPriceCents,
            );
            if (qtyError != null) {
              return PosError(_errorMessage(qtyError), code: qtyError.name);
            }

            final nextOrder = await _nextAddedOrder(scope);
            await _db.into(_db.cartDraftItems).insert(
                  CartDraftItemsCompanion.insert(
                    shopId: scope.shopId,
                    cashierId: Value(scope.cashierId),
                    deviceId: Value(scope.deviceId),
                    productId: productId,
                    quantityMilli: quantityMilli,
                    unitPriceCentsSnapshot: Value(product.sellingPriceCents),
                    addedOrder: nextOrder,
                    updatedAtEpochMs: now,
                  ),
                );
          } else {
            final int nextQty;
            try {
              nextQty = LkrMoney.safeAddCents(
                existing.quantityMilli,
                quantityMilli,
              );
            } on MoneyOverflowException {
              return PosError(
                _errorMessage(CartErrorCode.numericOverflow),
                code: CartErrorCode.numericOverflow.name,
              );
            }

            final qtyError = CartValidator.validateQuantity(
              quantityMilli: nextQty,
              unitType: product.unitType,
              unitPriceCents: existing.unitPriceCentsSnapshot,
            );
            if (qtyError != null) {
              return PosError(_errorMessage(qtyError), code: qtyError.name);
            }

            // Preserve existing unit_price_cents_snapshot so any pending price change
            // is never silently overwritten without cashier confirmation.
            await (_db.update(_db.cartDraftItems)
                  ..where((t) => _scopeProductWhere(t, scope, productId)))
                .write(
              CartDraftItemsCompanion(
                quantityMilli: Value(nextQty),
                updatedAtEpochMs: Value(now),
              ),
            );
          }

          final summary = await getCart(scope);
          if (summary.hasOverflowError) {
            throw const _CartTransactionAbort(CartErrorCode.numericOverflow);
          }
          return PosSuccess(summary);
        });
      } on _CartTransactionAbort catch (abort) {
        return PosError(_errorMessage(abort.code), code: abort.code.name);
      } on Object {
        return PosError(
          _errorMessage(CartErrorCode.storageError),
          code: CartErrorCode.storageError.name,
        );
      }
    });
  }

  @override
  Future<PosResult<CartSummary>> increaseQuantity({
    required CartScope scope,
    required String productId,
    int deltaMilli = 1000,
  }) {
    return _serialized(scope, () async {
      if (deltaMilli <= 0) {
        return PosError(
          _errorMessage(CartErrorCode.quantityMustBePositive),
          code: CartErrorCode.quantityMustBePositive.name,
        );
      }
      final now = _timeProvider.nowEpochMs();
      try {
        return await _db.transaction(() async {
          final existing = await _loadDraftRow(scope, productId);
          if (existing == null) {
            return PosError(
              _errorMessage(CartErrorCode.itemNotInCart),
              code: CartErrorCode.itemNotInCart.name,
            );
          }
          final product = await _loadLiveProduct(scope.shopId, productId);
          if (product == null) {
            return PosError(
              _errorMessage(CartErrorCode.productNotFound),
              code: CartErrorCode.productNotFound.name,
            );
          }
          if (!product.isActive) {
            return PosError(
              _errorMessage(CartErrorCode.productInactive),
              code: CartErrorCode.productInactive.name,
            );
          }

          final int nextQty;
          try {
            nextQty = LkrMoney.safeAddCents(existing.quantityMilli, deltaMilli);
          } on MoneyOverflowException {
            return PosError(
              _errorMessage(CartErrorCode.numericOverflow),
              code: CartErrorCode.numericOverflow.name,
            );
          }

          final qtyError = CartValidator.validateQuantity(
            quantityMilli: nextQty,
            unitType: product.unitType,
            unitPriceCents: existing.unitPriceCentsSnapshot,
          );
          if (qtyError != null) {
            return PosError(_errorMessage(qtyError), code: qtyError.name);
          }

          await (_db.update(_db.cartDraftItems)
                ..where((t) => _scopeProductWhere(t, scope, productId)))
              .write(
            CartDraftItemsCompanion(
              quantityMilli: Value(nextQty),
              updatedAtEpochMs: Value(now),
            ),
          );

          final summary = await getCart(scope);
          if (summary.hasOverflowError) {
            throw const _CartTransactionAbort(CartErrorCode.numericOverflow);
          }
          return PosSuccess(summary);
        });
      } on _CartTransactionAbort catch (abort) {
        return PosError(_errorMessage(abort.code), code: abort.code.name);
      } on Object {
        return PosError(
          _errorMessage(CartErrorCode.storageError),
          code: CartErrorCode.storageError.name,
        );
      }
    });
  }

  @override
  Future<PosResult<CartSummary>> decreaseQuantity({
    required CartScope scope,
    required String productId,
    int deltaMilli = 1000,
  }) {
    return _serialized(scope, () async {
      if (deltaMilli <= 0) {
        return PosError(
          _errorMessage(CartErrorCode.quantityMustBePositive),
          code: CartErrorCode.quantityMustBePositive.name,
        );
      }
      final now = _timeProvider.nowEpochMs();
      try {
        return await _db.transaction(() async {
          final existing = await _loadDraftRow(scope, productId);
          if (existing == null) {
            return PosError(
              _errorMessage(CartErrorCode.itemNotInCart),
              code: CartErrorCode.itemNotInCart.name,
            );
          }

          final nextQty = existing.quantityMilli - deltaMilli;
          if (nextQty <= 0) {
            await (_db.delete(_db.cartDraftItems)
                  ..where((t) => _scopeProductWhere(t, scope, productId)))
                .go();
          } else {
            final product = await _loadLiveProduct(scope.shopId, productId);
            if (product != null) {
              final qtyError = CartValidator.validateQuantity(
                quantityMilli: nextQty,
                unitType: product.unitType,
                unitPriceCents: existing.unitPriceCentsSnapshot,
              );
              if (qtyError != null) {
                return PosError(_errorMessage(qtyError), code: qtyError.name);
              }
            }
            await (_db.update(_db.cartDraftItems)
                  ..where((t) => _scopeProductWhere(t, scope, productId)))
                .write(
              CartDraftItemsCompanion(
                quantityMilli: Value(nextQty),
                updatedAtEpochMs: Value(now),
              ),
            );
          }

          return PosSuccess(await getCart(scope));
        });
      } on Object {
        return PosError(
          _errorMessage(CartErrorCode.storageError),
          code: CartErrorCode.storageError.name,
        );
      }
    });
  }

  @override
  Future<PosResult<CartSummary>> setExactQuantity({
    required CartScope scope,
    required String productId,
    required int quantityMilli,
  }) {
    return _serialized(scope, () async {
      if (quantityMilli <= 0) {
        return PosError(
          _errorMessage(CartErrorCode.quantityMustBePositive),
          code: CartErrorCode.quantityMustBePositive.name,
        );
      }
      final now = _timeProvider.nowEpochMs();
      try {
        return await _db.transaction(() async {
          final existing = await _loadDraftRow(scope, productId);
          if (existing == null) {
            return PosError(
              _errorMessage(CartErrorCode.itemNotInCart),
              code: CartErrorCode.itemNotInCart.name,
            );
          }
          final product = await _loadLiveProduct(scope.shopId, productId);
          if (product == null) {
            return PosError(
              _errorMessage(CartErrorCode.productNotFound),
              code: CartErrorCode.productNotFound.name,
            );
          }
          if (!product.isActive) {
            return PosError(
              _errorMessage(CartErrorCode.productInactive),
              code: CartErrorCode.productInactive.name,
            );
          }

          final qtyError = CartValidator.validateQuantity(
            quantityMilli: quantityMilli,
            unitType: product.unitType,
            unitPriceCents: existing.unitPriceCentsSnapshot,
          );
          if (qtyError != null) {
            return PosError(_errorMessage(qtyError), code: qtyError.name);
          }

          await (_db.update(_db.cartDraftItems)
                ..where((t) => _scopeProductWhere(t, scope, productId)))
              .write(
            CartDraftItemsCompanion(
              quantityMilli: Value(quantityMilli),
              updatedAtEpochMs: Value(now),
            ),
          );

          final summary = await getCart(scope);
          if (summary.hasOverflowError) {
            throw const _CartTransactionAbort(CartErrorCode.numericOverflow);
          }
          return PosSuccess(summary);
        });
      } on _CartTransactionAbort catch (abort) {
        return PosError(_errorMessage(abort.code), code: abort.code.name);
      } on Object {
        return PosError(
          _errorMessage(CartErrorCode.storageError),
          code: CartErrorCode.storageError.name,
        );
      }
    });
  }

  @override
  Future<PosResult<CartSummary>> confirmPriceChange({
    required CartScope scope,
    required String productId,
  }) {
    return _serialized(scope, () async {
      final now = _timeProvider.nowEpochMs();
      try {
        return await _db.transaction(() async {
          final existing = await _loadDraftRow(scope, productId);
          if (existing == null) {
            return PosError(
              _errorMessage(CartErrorCode.itemNotInCart),
              code: CartErrorCode.itemNotInCart.name,
            );
          }
          final product = await _loadLiveProduct(scope.shopId, productId);
          if (product == null) {
            return PosError(
              _errorMessage(CartErrorCode.productNotFound),
              code: CartErrorCode.productNotFound.name,
            );
          }

          final qtyError = CartValidator.validateQuantity(
            quantityMilli: existing.quantityMilli,
            unitType: product.unitType,
            unitPriceCents: product.sellingPriceCents,
          );
          if (qtyError != null) {
            return PosError(_errorMessage(qtyError), code: qtyError.name);
          }

          await (_db.update(_db.cartDraftItems)
                ..where((t) => _scopeProductWhere(t, scope, productId)))
              .write(
            CartDraftItemsCompanion(
              unitPriceCentsSnapshot: Value(product.sellingPriceCents),
              updatedAtEpochMs: Value(now),
            ),
          );

          final summary = await getCart(scope);
          if (summary.hasOverflowError) {
            throw const _CartTransactionAbort(CartErrorCode.numericOverflow);
          }
          return PosSuccess(summary);
        });
      } on _CartTransactionAbort catch (abort) {
        return PosError(_errorMessage(abort.code), code: abort.code.name);
      } on Object {
        return PosError(
          _errorMessage(CartErrorCode.storageError),
          code: CartErrorCode.storageError.name,
        );
      }
    });
  }

  @override
  Future<PosResult<CartSummary>> removeItem({
    required CartScope scope,
    required String productId,
  }) {
    return _serialized(scope, () async {
      try {
        return await _db.transaction(() async {
          await (_db.delete(_db.cartDraftItems)
                ..where((t) => _scopeProductWhere(t, scope, productId)))
              .go();
          return PosSuccess(await getCart(scope));
        });
      } on Object {
        return PosError(
          _errorMessage(CartErrorCode.storageError),
          code: CartErrorCode.storageError.name,
        );
      }
    });
  }

  @override
  Future<PosResult<CartSummary>> clearCart(CartScope scope) {
    return _serialized(scope, () async {
      try {
        return await _db.transaction(() async {
          await (_db.delete(_db.cartDraftItems)
                ..where(
                  (t) =>
                      t.shopId.equals(scope.shopId) &
                      t.cashierId.equals(scope.cashierId) &
                      t.deviceId.equals(scope.deviceId),
                ))
              .go();
          return const PosSuccess(CartSummary.empty);
        });
      } on Object {
        return PosError(
          _errorMessage(CartErrorCode.storageError),
          code: CartErrorCode.storageError.name,
        );
      }
    });
  }

  Expression<bool> _scopeProductWhere(
    $CartDraftItemsTable t,
    CartScope scope,
    String productId,
  ) {
    return t.shopId.equals(scope.shopId) &
        t.cashierId.equals(scope.cashierId) &
        t.deviceId.equals(scope.deviceId) &
        t.productId.equals(productId);
  }

  Future<ProductRow?> _loadLiveProduct(String shopId, String productId) {
    return (_db.select(_db.products)
          ..where((t) => t.shopId.equals(shopId) & t.id.equals(productId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<CartDraftItemRow?> _loadDraftRow(CartScope scope, String productId) {
    return (_db.select(_db.cartDraftItems)
          ..where((t) => _scopeProductWhere(t, scope, productId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> _nextAddedOrder(CartScope scope) async {
    final row = await _db.customSelect(
      'SELECT COALESCE(MAX(added_order), 0) + 1 AS next_order '
      'FROM cart_draft_items '
      'WHERE shop_id = ?1 AND cashier_id = ?2 AND device_id = ?3',
      variables: [
        Variable.withString(scope.shopId),
        Variable.withString(scope.cashierId),
        Variable.withString(scope.deviceId),
      ],
      readsFrom: {_db.cartDraftItems},
    ).getSingle();
    return row.read<int>('next_order');
  }

  static String _errorMessage(CartErrorCode code) {
    return switch (code) {
      CartErrorCode.productNotFound => 'Product was not found in this shop.',
      CartErrorCode.productInactive =>
        'This product is inactive and cannot be added or increased. Remove it from the cart.',
      CartErrorCode.itemNotInCart => 'Item is no longer in the cart.',
      CartErrorCode.quantityMustBePositive =>
        'Quantity must be greater than zero.',
      CartErrorCode.quantityExceedsLimit =>
        'Quantity exceeds the maximum allowed limit.',
      CartErrorCode.decimalNotAllowedForUnit =>
        'Whole numbers are required for this unit type.',
      CartErrorCode.numericOverflow =>
        'Amount exceeds the supported numeric limit.',
      CartErrorCode.storageError =>
        'Could not update the local cart. Existing cart data was kept safe.',
    };
  }
}

class _CartTransactionAbort implements Exception {
  const _CartTransactionAbort(this.code);

  final CartErrorCode code;
}
