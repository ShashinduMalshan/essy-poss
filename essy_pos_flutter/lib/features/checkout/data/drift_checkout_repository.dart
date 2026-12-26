import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

/// Atomic, offline-first Drift/SQLite implementation of [CheckoutRepository].
///
/// Duplicate checkout protection uses two independent layers:
/// 1. In-memory per-context serialization lock (`_scopeLocks`).
/// 2. Persistent SQLite `UNIQUE(client_transaction_id)` idempotency checked inside
///    the same atomic SQLite transaction that writes `sales`, `sale_items`,
///    `payments`, `stock_movements`, `sync_events`, and clears `cart_draft_items`.
class DriftCheckoutRepository implements CheckoutRepository {
  DriftCheckoutRepository({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
    Uuid? uuid,
    @visibleForTesting this.beforeCommitHook,
    @visibleForTesting this.beforeStockDecrementHook,
  })  : _db = database,
        _timeProvider = timeProvider,
        _uuid = uuid ?? const Uuid();

  final EssyPosDatabase _db;
  final TimeProvider _timeProvider;
  final Uuid _uuid;

  /// Optional test-only hook invoked inside the SQLite transaction right before
  /// commit so automated tests can deterministically verify atomic rollback.
  @visibleForTesting
  final Future<void> Function()? beforeCommitHook;

  /// Optional test-only hook invoked inside the SQLite transaction right before
  /// executing the conditional stock decrement SQL statement.
  @visibleForTesting
  final Future<void> Function(String productId)? beforeStockDecrementHook;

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
  Future<PosResult<String>> getOrCreateCheckoutSession({
    required AuthenticatedCheckoutContext context,
  }) {
    return _serialized(context.shopId, () async {
      try {
        return await _db.transaction(() async {
          final authError = await _validateAuthenticatedContextInTx(context);
          if (authError != null) {
            return PosError<String>(authError.message, code: authError.code);
          }

          final existing = await (_db.select(_db.checkoutSessions)
                ..where(
                  (t) =>
                      t.shopId.equals(context.shopId) &
                      t.cashierId.equals(context.cashierId) &
                      t.deviceId.equals(context.deviceId),
                )
                ..limit(1))
              .getSingleOrNull();

          if (existing != null) {
            final trimmed = existing.clientTransactionId.trim();
            if (trimmed.isNotEmpty) {
              return PosSuccess<String>(trimmed);
            }
            // Remove corrupt/blank session record before minting a fresh token.
            await (_db.delete(_db.checkoutSessions)
                  ..where(
                    (t) =>
                        t.shopId.equals(context.shopId) &
                        t.cashierId.equals(context.cashierId) &
                        t.deviceId.equals(context.deviceId),
                  ))
                .go();
          }

          final now = _timeProvider.nowEpochMs();
          final generated = _uuid.v4();
          await _db.into(_db.checkoutSessions).insert(
                CheckoutSessionsCompanion.insert(
                  shopId: context.shopId,
                  cashierId: context.cashierId,
                  deviceId: context.deviceId,
                  clientTransactionId: generated,
                  createdAtEpochMs: now,
                  updatedAtEpochMs: now,
                ),
                mode: InsertMode.insertOrReplace,
              );
          return PosSuccess<String>(generated);
        });
      } on Object {
        return const PosError<String>(
          'Could not initialize local checkout session.',
          code: 'storageError',
        );
      }
    });
  }

  @override
  Future<CheckoutResult?> recoverCommittedCheckout({
    required AuthenticatedCheckoutContext context,
  }) {
    return _serialized(context.shopId, () async {
      try {
        return await _db.transaction(() async {
          final existingSession = await (_db.select(_db.checkoutSessions)
                ..where(
                  (t) =>
                      t.shopId.equals(context.shopId) &
                      t.cashierId.equals(context.cashierId) &
                      t.deviceId.equals(context.deviceId),
                )
                ..limit(1))
              .getSingleOrNull();

          if (existingSession == null) {
            return null;
          }

          final token = existingSession.clientTransactionId.trim();
          if (token.isEmpty) {
            await (_db.delete(_db.checkoutSessions)
                  ..where(
                    (t) =>
                        t.shopId.equals(context.shopId) &
                        t.cashierId.equals(context.cashierId) &
                        t.deviceId.equals(context.deviceId),
                  ))
                .go();
            return null;
          }

          final committedSale = await (_db.select(_db.sales)
                ..where(
                  (t) =>
                      t.shopId.equals(context.shopId) &
                      t.clientTransactionId.equals(token),
                )
                ..limit(1))
              .getSingleOrNull();
          if (committedSale == null) {
            return null;
          }

          final receipt = await _loadReceiptInTx(
            shopId: context.shopId,
            saleId: committedSale.id,
          );
          if (receipt == null) {
            return null;
          }

          return CheckoutResult(
            receipt: receipt,
            wasIdempotentReplay: true,
          );
        });
      } on Object {
        return null;
      }
    });
  }

  @override
  Future<void> clearCheckoutSession({
    required AuthenticatedCheckoutContext context,
    String? expectedClientTransactionId,
  }) {
    return _serialized(context.shopId, () async {
      try {
        final query = _db.delete(_db.checkoutSessions)
          ..where((t) {
            final base = t.shopId.equals(context.shopId) &
                t.cashierId.equals(context.cashierId) &
                t.deviceId.equals(context.deviceId);
            if (expectedClientTransactionId != null &&
                expectedClientTransactionId.trim().isNotEmpty) {
              return base &
                  t.clientTransactionId
                      .equals(expectedClientTransactionId.trim());
            }
            return base;
          });
        await query.go();
      } on Object {
        // Safe to ignore if session was already cleared.
      }
    });
  }

  Future<PosError<CheckoutResult>?> _validateAuthenticatedContextInTx(
    AuthenticatedCheckoutContext context,
  ) async {
    final shop = await (_db.select(_db.shops)
          ..where((t) => t.id.equals(context.shopId))
          ..limit(1))
        .getSingleOrNull();
    if (shop == null) {
      return const PosError<CheckoutResult>(
        'Active shop record not found.',
        code: 'shopNotFound',
      );
    }

    final device = await (_db.select(_db.devices)
          ..where(
            (t) =>
                t.id.equals(context.deviceId) & t.shopId.equals(context.shopId),
          )
          ..limit(1))
        .getSingleOrNull();
    if (device == null) {
      return const PosError<CheckoutResult>(
        'Counter device is not registered for this shop.',
        code: 'deviceNotFound',
      );
    }

    if (context.cashierId.trim().isEmpty) {
      return const PosError<CheckoutResult>(
        'Cashier authentication is required.',
        code: 'cashierNotAuthenticated',
      );
    }

    final cashierUser = await (_db.select(_db.users)
          ..where(
            (t) => t.id.equals(context.cashierId) & t.isActive.equals(true),
          )
          ..limit(1))
        .getSingleOrNull();
    if (cashierUser == null) {
      return const PosError<CheckoutResult>(
        'Cashier account is inactive or not found.',
        code: 'cashierNotAuthenticated',
      );
    }

    final membership = await (_db.select(_db.shopMembers)
          ..where(
            (t) =>
                t.shopId.equals(context.shopId) &
                t.userId.equals(context.cashierId) &
                t.isActive.equals(true),
          )
          ..limit(1))
        .getSingleOrNull();
    if (membership == null ||
        !RolePermissionPolicy.allows(
          membership.role,
          PosPermission.createSale,
        )) {
      return const PosError<CheckoutResult>(
        'Cashier is not authorized to complete sales for this shop.',
        code: 'cashierUnauthorized',
      );
    }
    return null;
  }

  @override
  Future<PosResult<CheckoutResult>> completeCashSale({
    required AuthenticatedCheckoutContext context,
    required CheckoutRequest request,
  }) {
    return _serialized(context.shopId, () async {
      final token = request.clientTransactionId.trim();
      if (token.isEmpty) {
        return const PosError(
          'Invalid checkout session token.',
          code: 'invalidClientTransactionId',
        );
      }
      if (request.discountCents < 0) {
        return const PosError(
          'Discount cannot be negative.',
          code: 'invalidDiscount',
        );
      }
      if (request.cashReceivedCents <= 0) {
        return const PosError(
          'Cash received must be greater than Rs. 0.00.',
          code: 'cashReceivedMustBePositive',
        );
      }

      try {
        return await _db.transaction(() async {
          // 1. Validate authenticated shop, device, and authorized cashier membership
          final shop = await (_db.select(_db.shops)
                ..where((t) => t.id.equals(context.shopId))
                ..limit(1))
              .getSingleOrNull();
          if (shop == null) {
            return const PosError(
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
            return const PosError(
              'Counter device is not registered for this shop.',
              code: 'deviceNotFound',
            );
          }

          if (context.cashierId.trim().isEmpty) {
            return const PosError(
              'Cashier authentication is required.',
              code: 'cashierNotAuthenticated',
            );
          }

          final cashierUser = await (_db.select(_db.users)
                ..where(
                  (t) =>
                      t.id.equals(context.cashierId) & t.isActive.equals(true),
                )
                ..limit(1))
              .getSingleOrNull();
          if (cashierUser == null) {
            return const PosError(
              'Cashier account is inactive or not found.',
              code: 'cashierNotAuthenticated',
            );
          }

          final membership = await (_db.select(_db.shopMembers)
                ..where(
                  (t) =>
                      t.shopId.equals(context.shopId) &
                      t.userId.equals(context.cashierId) &
                      t.isActive.equals(true),
                )
                ..limit(1))
              .getSingleOrNull();
          if (membership == null ||
              !RolePermissionPolicy.allows(
                membership.role,
                PosPermission.createSale,
              )) {
            return const PosError(
              'Cashier is not authorized to complete sales for this shop.',
              code: 'cashierUnauthorized',
            );
          }

          // 2. Persistent idempotency check inside the transaction
          final existingSale = await (_db.select(_db.sales)
                ..where((t) => t.clientTransactionId.equals(token))
                ..limit(1))
              .getSingleOrNull();
          if (existingSale != null) {
            if (existingSale.shopId != context.shopId) {
              return const PosError(
                'Checkout session token belongs to another shop.',
                code: 'cashierUnauthorized',
              );
            }
            final existingReceipt = await _loadReceiptInTx(
              shopId: context.shopId,
              saleId: existingSale.id,
            );
            return PosSuccess(
              CheckoutResult(
                receipt: existingReceipt!,
                wasIdempotentReplay: true,
              ),
            );
          }

          // 3. Read authoritative cart draft rows strictly for this shop/cashier/device
          final draftRows = await (_db.select(_db.cartDraftItems)
                ..where(
                  (t) =>
                      t.shopId.equals(context.shopId) &
                      t.cashierId.equals(context.cashierId) &
                      t.deviceId.equals(context.deviceId),
                )
                ..orderBy([
                  (t) => OrderingTerm.asc(t.addedOrder),
                  (t) => OrderingTerm.asc(t.productId),
                ]))
              .get();

          if (draftRows.isEmpty) {
            return const PosError(
              'Cart is empty. Add items before checkout.',
              code: 'emptyCart',
            );
          }

          // 4. Re-read live product records, validate status, price snapshots, quantities, and stock
          final productIds = draftRows.map((d) => d.productId).toList();
          final liveProducts = await (_db.select(_db.products)
                ..where(
                  (t) =>
                      t.shopId.equals(context.shopId) & t.id.isIn(productIds),
                ))
              .get();
          final productsById = <String, ProductRow>{
            for (final p in liveProducts) p.id: p,
          };

          var subtotalCents = 0;
          final validatedLines = <_ValidatedCheckoutLine>[];

          for (final draft in draftRows) {
            final product = productsById[draft.productId];
            if (product == null) {
              return const PosError(
                'One or more products in the cart no longer exist.',
                code: 'missingProduct',
              );
            }
            if (!product.isActive) {
              return PosError(
                '${product.name} is inactive and cannot be sold. Remove it from the cart.',
                code: 'inactiveProduct',
              );
            }
            if (draft.unitPriceCentsSnapshot != product.sellingPriceCents) {
              return PosError(
                'Price changed for ${product.name}. Confirm the updated price before checkout.',
                code: 'priceChanged',
              );
            }

            final qtyError = CartValidator.validateQuantity(
              quantityMilli: draft.quantityMilli,
              unitType: product.unitType,
              unitPriceCents: product.sellingPriceCents,
            );
            if (qtyError != null) {
              final code = qtyError == CartErrorCode.numericOverflow
                  ? CheckoutValidationErrorCode.numericOverflow
                  : CheckoutValidationErrorCode.invalidQuantity;
              return PosError(
                'Invalid quantity for ${product.name}.',
                code: code.name,
              );
            }

            if (product.currentStockMilli < draft.quantityMilli) {
              final available = LkrMoney.formatQuantity(
                product.currentStockMilli < 0 ? 0 : product.currentStockMilli,
              );
              return PosError(
                'Insufficient stock for ${product.name} '
                '(Available: $available ${product.unitType.displayLabel}).',
                code: 'insufficientStock',
              );
            }

            final int lineTotalCents;
            try {
              lineTotalCents = LkrMoney.lineTotalCents(
                product.sellingPriceCents,
                draft.quantityMilli,
              );
              subtotalCents = LkrMoney.safeAddCents(
                subtotalCents,
                lineTotalCents,
              );
            } on MoneyOverflowException {
              return const PosError(
                'Sale total exceeds the supported numeric limit.',
                code: 'numericOverflow',
              );
            }

            validatedLines.add(
              _ValidatedCheckoutLine(
                product: product,
                quantityMilli: draft.quantityMilli,
                lineTotalCents: lineTotalCents,
              ),
            );
          }

          if (request.discountCents > subtotalCents) {
            return const PosError(
              'Discount cannot exceed subtotal.',
              code: 'invalidDiscount',
            );
          }

          final int totalCents;
          final int changeGivenCents;
          try {
            totalCents = LkrMoney.safeSubtractCents(
              subtotalCents,
              request.discountCents,
            );
            if (request.cashReceivedCents < totalCents) {
              final shortfall = LkrMoney.format(
                LkrMoney.safeSubtractCents(
                  totalCents,
                  request.cashReceivedCents,
                ),
              );
              return PosError(
                'Cash received is insufficient (Short by $shortfall).',
                code: 'insufficientCash',
              );
            }
            changeGivenCents = LkrMoney.safeSubtractCents(
              request.cashReceivedCents,
              totalCents,
            );
          } on MoneyOverflowException {
            return const PosError(
              'Payment calculation exceeds the supported numeric limit.',
              code: 'numericOverflow',
            );
          }

          // 5 & 6. Generate unique sale ID and sequential receipt reference
          final now = _timeProvider.nowEpochMs();
          final saleId = _uuid.v4();
          final datePart = _timeProvider.formatCompactDateForReceipt(now);
          final saleNumber =
              '${device.deviceCode}-$datePart-${shop.nextSaleSequence.toString().padLeft(4, '0')}';

          await (_db.update(_db.shops)
                ..where((t) => t.id.equals(context.shopId)))
              .write(
            ShopsCompanion(
              nextSaleSequence: Value(shop.nextSaleSequence + 1),
              updatedAtEpochMs: Value(now),
            ),
          );

          // 7. Insert sale header
          await _db.into(_db.sales).insert(
                SalesCompanion.insert(
                  id: saleId,
                  shopId: context.shopId,
                  deviceId: context.deviceId,
                  cashierId: context.cashierId,
                  customerId: const Value(null),
                  saleNumber: saleNumber,
                  clientTransactionId: token,
                  status: const Value(SaleStatus.COMPLETED),
                  subtotalCents: subtotalCents,
                  discountCents: request.discountCents,
                  totalCents: totalCents,
                  amountPaidCents: request.cashReceivedCents,
                  changeGivenCents: changeGivenCents,
                  paymentMethod: const Value(PaymentMethod.CASH),
                  syncStatus: const Value(SyncStatus.PENDING),
                  reversalOfSaleId: const Value(null),
                  createdAtEpochMs: now,
                ),
              );

          // 8 & 10. Insert immutable sale_items snapshots, update product stock/stats,
          // and append immutable SALE stock_movements
          final saleItemCompanions = <SaleItemsCompanion>[];
          final movementCompanions = <StockMovementsCompanion>[];
          final receiptLines = <ReceiptLineItem>[];
          final outboxItems = <Map<String, Object?>>[];

          for (final line in validatedLines) {
            final product = line.product;
            final saleItemId = _uuid.v4();

            if (beforeStockDecrementHook != null) {
              await beforeStockDecrementHook!(product.id);
            }

            // Conditional database-level stock guard:
            // Verifies shop ownership, active status, and sufficient stock atomically in SQLite.
            final affectedRows = await _db.customUpdate(
              '''
              UPDATE products
              SET
                current_stock_milli = current_stock_milli - ?1,
                sales_count = sales_count + 1,
                last_sold_at_epoch_ms = ?2,
                updated_at_epoch_ms = ?2
              WHERE id = ?3
                AND shop_id = ?4
                AND is_active = 1
                AND current_stock_milli >= ?1
              ''',
              variables: [
                Variable.withInt(line.quantityMilli),
                Variable.withInt(now),
                Variable.withString(product.id),
                Variable.withString(context.shopId),
              ],
              updates: {_db.products},
              updateKind: UpdateKind.update,
            );

            if (affectedRows != 1) {
              throw _CheckoutAbortException(
                PosError<CheckoutResult>(
                  'Insufficient stock or inactive product for ${product.name}.',
                  code: 'insufficientStock',
                ),
              );
            }

            final updatedProductRow = await (_db.select(_db.products)
                  ..where(
                    (t) =>
                        t.id.equals(product.id) &
                        t.shopId.equals(context.shopId),
                  )
                  ..limit(1))
                .getSingle();
            final balanceAfter = updatedProductRow.currentStockMilli;

            saleItemCompanions.add(
              SaleItemsCompanion.insert(
                id: saleItemId,
                saleId: saleId,
                productId: product.id,
                productNameSnapshot: product.name,
                unitTypeSnapshot: product.unitType,
                unitPriceCentsSnapshot: product.sellingPriceCents,
                unitCostCentsSnapshot: Value(product.costPriceCents),
                quantityMilli: line.quantityMilli,
                lineDiscountCents: const Value(0),
                lineTotalCents: line.lineTotalCents,
              ),
            );

            movementCompanions.add(
              StockMovementsCompanion.insert(
                id: _uuid.v4(),
                shopId: context.shopId,
                productId: product.id,
                deviceId: context.deviceId,
                userId: context.cashierId,
                movementType: StockMovementType.SALE,
                quantityDeltaMilli: -line.quantityMilli,
                balanceAfterMilli: balanceAfter,
                referenceId: Value(saleId),
                note: Value('Sale $saleNumber'),
                businessTimestampEpochMs: Value(now),
                syncStatus: const Value(SyncStatus.PENDING),
                createdAtEpochMs: now,
              ),
            );

            receiptLines.add(
              ReceiptLineItem(
                saleItemId: saleItemId,
                productId: product.id,
                productNameSnapshot: product.name,
                unitTypeSnapshot: product.unitType,
                unitPriceCentsSnapshot: product.sellingPriceCents,
                unitCostCentsSnapshot: product.costPriceCents,
                quantityMilli: line.quantityMilli,
                lineDiscountCents: 0,
                lineTotalCents: line.lineTotalCents,
              ),
            );

            outboxItems.add(<String, Object?>{
              'saleItemId': saleItemId,
              'productId': product.id,
              'productNameSnapshot': product.name,
              'unitTypeSnapshot': product.unitType.name,
              'unitPriceCentsSnapshot': product.sellingPriceCents,
              'quantityMilli': line.quantityMilli,
              'lineTotalCents': line.lineTotalCents,
            });
          }

          await _db.batch((batch) {
            batch.insertAll(_db.saleItems, saleItemCompanions);
            batch.insertAll(_db.stockMovements, movementCompanions);
          });

          // 9. Insert cash payment record
          await _db.into(_db.payments).insert(
                PaymentsCompanion.insert(
                  id: _uuid.v4(),
                  saleId: saleId,
                  shopId: context.shopId,
                  method: const Value(PaymentMethod.CASH),
                  amountTenderedCents: request.cashReceivedCents,
                  changeGivenCents: changeGivenCents,
                  netAmountCents: totalCents,
                  createdAtEpochMs: now,
                ),
              );

          // 11. Insert transactional synchronization outbox event (PENDING, never discarded offline)
          await _db.into(_db.syncEvents).insert(
                SyncEventsCompanion.insert(
                  eventId: _uuid.v4(),
                  shopId: context.shopId,
                  deviceId: context.deviceId,
                  entityType: SyncEntityType.SALE,
                  entityId: saleId,
                  operation: SyncOperation.CREATE,
                  payloadJson: jsonEncode(<String, Object?>{
                    'saleId': saleId,
                    'saleNumber': saleNumber,
                    'clientTransactionId': token,
                    'shopId': context.shopId,
                    'deviceId': context.deviceId,
                    'cashierId': context.cashierId,
                    'subtotalCents': subtotalCents,
                    'discountCents': request.discountCents,
                    'totalCents': totalCents,
                    'amountPaidCents': request.cashReceivedCents,
                    'changeGivenCents': changeGivenCents,
                    'paymentMethod': PaymentMethod.CASH.name,
                    'createdAtEpochMs': now,
                    'items': outboxItems,
                  }),
                  syncStatus: const Value(SyncStatus.PENDING),
                  createdAtEpochMs: now,
                  updatedAtEpochMs: now,
                ),
              );

          // 12. Clear ONLY the completed cart scope right before commit
          await (_db.delete(_db.cartDraftItems)
                ..where(
                  (t) =>
                      t.shopId.equals(context.shopId) &
                      t.cashierId.equals(context.cashierId) &
                      t.deviceId.equals(context.deviceId),
                ))
              .go();

          // Optional test-only hook to verify full atomic rollback before commit
          if (beforeCommitHook != null) {
            await beforeCommitHook!();
          }

          return PosSuccess(
            CheckoutResult(
              receipt: SaleReceipt(
                saleId: saleId,
                shopId: context.shopId,
                shopName: shop.name,
                saleNumber: saleNumber,
                clientTransactionId: token,
                cashierId: context.cashierId,
                cashierName: cashierUser.fullName,
                createdAtEpochMs: now,
                subtotalCents: subtotalCents,
                discountCents: request.discountCents,
                totalCents: totalCents,
                cashReceivedCents: request.cashReceivedCents,
                changeGivenCents: changeGivenCents,
                paymentMethod: PaymentMethod.CASH,
                syncStatus: SyncStatus.PENDING,
                items: List<ReceiptLineItem>.unmodifiable(receiptLines),
              ),
            ),
          );
        });
      } on _CheckoutAbortException catch (e) {
        return e.error;
      } on Object {
        return const PosError(
          'Checkout could not be saved locally. Your cart has been preserved.',
          code: 'storageError',
        );
      }
    });
  }

  @override
  Future<SaleReceipt?> getReceiptBySaleId({
    required String shopId,
    required String saleId,
    required String requestingUserId,
  }) async {
    final trimmedUserId = requestingUserId.trim();
    if (trimmedUserId.isEmpty) {
      return null;
    }
    final role = await _resolveActiveMemberRole(
      shopId: shopId,
      userId: trimmedUserId,
    );
    if (role == null) {
      return null;
    }
    final receipt = await _loadReceiptInTx(shopId: shopId, saleId: saleId);
    if (receipt == null) {
      return null;
    }
    if (RolePermissionPolicy.allows(role, PosPermission.viewAllShopSales)) {
      return receipt;
    }
    if (RolePermissionPolicy.allows(role, PosPermission.viewOwnSales) &&
        receipt.cashierId == trimmedUserId) {
      return receipt;
    }
    return null;
  }

  @override
  Future<SaleReceipt?> getReceiptByClientTransactionId({
    required String shopId,
    required String clientTransactionId,
    required String requestingUserId,
  }) async {
    final trimmedUserId = requestingUserId.trim();
    if (trimmedUserId.isEmpty) {
      return null;
    }
    final role = await _resolveActiveMemberRole(
      shopId: shopId,
      userId: trimmedUserId,
    );
    if (role == null) {
      return null;
    }
    final sale = await (_db.select(_db.sales)
          ..where(
            (t) =>
                t.shopId.equals(shopId) &
                t.clientTransactionId.equals(clientTransactionId),
          )
          ..limit(1))
        .getSingleOrNull();
    if (sale == null) {
      return null;
    }
    final receipt = await _loadReceiptInTx(shopId: shopId, saleId: sale.id);
    if (receipt == null) {
      return null;
    }
    if (RolePermissionPolicy.allows(role, PosPermission.viewAllShopSales)) {
      return receipt;
    }
    if (RolePermissionPolicy.allows(role, PosPermission.viewOwnSales) &&
        receipt.cashierId == trimmedUserId) {
      return receipt;
    }
    return null;
  }

  @override
  Stream<List<SaleReceipt>> watchRecentReceipts({
    required String shopId,
    required String requestingUserId,
    int limit = 50,
    int offset = 0,
  }) {
    final trimmedUserId = requestingUserId.trim();
    if (trimmedUserId.isEmpty) {
      return Stream<List<SaleReceipt>>.value(const <SaleReceipt>[]);
    }
    final safeLimit = limit.clamp(1, 200);
    final safeOffset = offset < 0 ? 0 : offset;

    // Watch relevant tables and execute the role-scoped SQL query with
    // `WHERE s.cashier_id = ?` BEFORE `LIMIT`/`OFFSET` for CASHIER roles.
    return _db
        .customSelect(
          'SELECT COUNT(*) AS tick FROM sales WHERE shop_id = ?1',
          variables: [Variable.withString(shopId)],
          readsFrom: {
            _db.sales,
            _db.shops,
            _db.users,
            _db.saleItems,
            _db.shopMembers,
          },
        )
        .watchSingle()
        .asyncMap((_) async {
          final role = await _resolveActiveMemberRole(
            shopId: shopId,
            userId: trimmedUserId,
          );
          if (role == null) {
            return const <SaleReceipt>[];
          }
          final canViewAll =
              RolePermissionPolicy.allows(role, PosPermission.viewAllShopSales);
          if (!canViewAll &&
              !RolePermissionPolicy.allows(role, PosPermission.viewOwnSales)) {
            return const <SaleReceipt>[];
          }

          final List<QueryRow> saleRows;
          if (canViewAll) {
            saleRows = await _db.customSelect(
              '''
              SELECT
                s.id AS sale_id,
                s.shop_id,
                sh.name AS shop_name,
                s.sale_number,
                s.client_transaction_id,
                s.cashier_id,
                u.full_name AS cashier_name,
                s.created_at_epoch_ms,
                s.subtotal_cents,
                s.discount_cents,
                s.total_cents,
                s.amount_paid_cents,
                s.change_given_cents,
                s.payment_method,
                s.sync_status
              FROM sales s
              INNER JOIN shops sh ON sh.id = s.shop_id
              INNER JOIN users u ON u.id = s.cashier_id
              WHERE s.shop_id = ?1
              ORDER BY s.created_at_epoch_ms DESC
              LIMIT ?2 OFFSET ?3
              ''',
              variables: [
                Variable.withString(shopId),
                Variable.withInt(safeLimit),
                Variable.withInt(safeOffset),
              ],
              readsFrom: {_db.sales, _db.shops, _db.users},
            ).get();
          } else {
            saleRows = await _db.customSelect(
              '''
              SELECT
                s.id AS sale_id,
                s.shop_id,
                sh.name AS shop_name,
                s.sale_number,
                s.client_transaction_id,
                s.cashier_id,
                u.full_name AS cashier_name,
                s.created_at_epoch_ms,
                s.subtotal_cents,
                s.discount_cents,
                s.total_cents,
                s.amount_paid_cents,
                s.change_given_cents,
                s.payment_method,
                s.sync_status
              FROM sales s
              INNER JOIN shops sh ON sh.id = s.shop_id
              INNER JOIN users u ON u.id = s.cashier_id
              WHERE s.shop_id = ?1 AND s.cashier_id = ?2
              ORDER BY s.created_at_epoch_ms DESC
              LIMIT ?3 OFFSET ?4
              ''',
              variables: [
                Variable.withString(shopId),
                Variable.withString(trimmedUserId),
                Variable.withInt(safeLimit),
                Variable.withInt(safeOffset),
              ],
              readsFrom: {_db.sales, _db.shops, _db.users},
            ).get();
          }

          if (saleRows.isEmpty) {
            return const <SaleReceipt>[];
          }
          final saleIds =
              saleRows.map((r) => r.read<String>('sale_id')).toList();
          final allItems = await (_db.select(_db.saleItems)
                ..where((t) => t.saleId.isIn(saleIds)))
              .get();
          final itemsBySaleId = <String, List<ReceiptLineItem>>{};
          for (final item in allItems) {
            itemsBySaleId
                .putIfAbsent(item.saleId, () => <ReceiptLineItem>[])
                .add(_mapSaleItemRow(item));
          }
          return saleRows
              .map(
                (row) => _mapSaleHeaderRow(
                  row,
                  itemsBySaleId[row.read<String>('sale_id')] ??
                      const <ReceiptLineItem>[],
                ),
              )
              .toList(growable: false);
        });
  }

  Future<UserRole?> _resolveActiveMemberRole({
    required String shopId,
    required String userId,
  }) async {
    final row = await _db.customSelect(
      '''
      SELECT sm.role
      FROM shop_members sm
      INNER JOIN users u ON u.id = sm.user_id
      WHERE sm.shop_id = ?1
        AND sm.user_id = ?2
        AND sm.is_active = 1
        AND u.is_active = 1
      LIMIT 1
      ''',
      variables: [
        Variable.withString(shopId),
        Variable.withString(userId),
      ],
      readsFrom: {_db.shopMembers, _db.users},
    ).getSingleOrNull();
    if (row == null) {
      return null;
    }
    return UserRole.fromWire(row.read<String>('role'));
  }

  Future<SaleReceipt?> _loadReceiptInTx({
    required String shopId,
    required String saleId,
  }) async {
    final header = await _db.customSelect(
      '''
          SELECT
            s.id AS sale_id,
            s.shop_id,
            sh.name AS shop_name,
            s.sale_number,
            s.client_transaction_id,
            s.cashier_id,
            u.full_name AS cashier_name,
            s.created_at_epoch_ms,
            s.subtotal_cents,
            s.discount_cents,
            s.total_cents,
            s.amount_paid_cents,
            s.change_given_cents,
            s.payment_method,
            s.sync_status
          FROM sales s
          INNER JOIN shops sh ON sh.id = s.shop_id
          INNER JOIN users u ON u.id = s.cashier_id
          WHERE s.shop_id = ?1 AND s.id = ?2
          LIMIT 1
          ''',
      variables: [
        Variable.withString(shopId),
        Variable.withString(saleId),
      ],
      readsFrom: {_db.sales, _db.shops, _db.users},
    ).getSingleOrNull();
    if (header == null) {
      return null;
    }

    final itemRows = await (_db.select(_db.saleItems)
          ..where((t) => t.saleId.equals(saleId)))
        .get();
    return _mapSaleHeaderRow(
      header,
      itemRows.map(_mapSaleItemRow).toList(growable: false),
    );
  }

  static ReceiptLineItem _mapSaleItemRow(SaleItemRow row) {
    return ReceiptLineItem(
      saleItemId: row.id,
      productId: row.productId,
      productNameSnapshot: row.productNameSnapshot,
      unitTypeSnapshot: row.unitTypeSnapshot,
      unitPriceCentsSnapshot: row.unitPriceCentsSnapshot,
      unitCostCentsSnapshot: row.unitCostCentsSnapshot,
      quantityMilli: row.quantityMilli,
      lineDiscountCents: row.lineDiscountCents,
      lineTotalCents: row.lineTotalCents,
    );
  }

  static SaleReceipt _mapSaleHeaderRow(
    QueryRow row,
    List<ReceiptLineItem> items,
  ) {
    return SaleReceipt(
      saleId: row.read<String>('sale_id'),
      shopId: row.read<String>('shop_id'),
      shopName: row.read<String>('shop_name'),
      saleNumber: row.read<String>('sale_number'),
      clientTransactionId: row.read<String>('client_transaction_id'),
      cashierId: row.read<String>('cashier_id'),
      cashierName: row.read<String>('cashier_name'),
      createdAtEpochMs: row.read<int>('created_at_epoch_ms'),
      subtotalCents: row.read<int>('subtotal_cents'),
      discountCents: row.read<int>('discount_cents'),
      totalCents: row.read<int>('total_cents'),
      cashReceivedCents: row.read<int>('amount_paid_cents'),
      changeGivenCents: row.read<int>('change_given_cents'),
      paymentMethod: PaymentMethod.fromWire(row.read<String>('payment_method')),
      syncStatus: SyncStatus.fromWire(row.read<String>('sync_status')),
      items: List<ReceiptLineItem>.unmodifiable(items),
    );
  }
}

class _CheckoutAbortException implements Exception {
  const _CheckoutAbortException(this.error);

  final PosError<CheckoutResult> error;
}

class _ValidatedCheckoutLine {
  const _ValidatedCheckoutLine({
    required this.product,
    required this.quantityMilli,
    required this.lineTotalCents,
  });

  final ProductRow product;
  final int quantityMilli;
  final int lineTotalCents;
}
