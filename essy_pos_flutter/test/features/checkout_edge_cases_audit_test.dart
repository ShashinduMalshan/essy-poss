import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/checkout/data/drift_checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/complete_cash_sale_use_case.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Phase 2B-2.2 — Final Edge-Case Verification (Tests A, B, C)', () {
    test(
        'Test A: clearing Cashier A / Device A session preserves Cashier B, other devices, and Shop B sessions',
        () async {
      final db = EssyPosDatabase.inMemory();
      addTearDown(db.close);
      final clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 6, 0, 0).millisecondsSinceEpoch,
      );
      final now = clock.nowEpochMs();

      await DatabaseInitializer(database: db, timeProvider: clock)
          .ensureInitialized();
      final shopA = (await db.loadFoundationSnapshot())!;
      final users = await db.select(db.users).get();
      final cashierAId = shopA.activeUserId;
      final cashierBId =
          users.firstWhere((u) => u.phoneOrUsername == 'cashier1').id;
      final deviceAId = shopA.deviceId;

      // Register Device B in Shop A
      const deviceBId = 'dev-a-2';
      await db.into(db.devices).insert(
            DevicesCompanion.insert(
              id: deviceBId,
              shopId: shopA.shopId,
              deviceName: 'Counter A2',
              deviceCode: 'A2',
              registeredAtEpochMs: now,
            ),
          );

      // Register Shop B, Device C, Cashier C + active membership
      const shopBId = 'shop-b-iso';
      const deviceCId = 'dev-b-1';
      const cashierCId = 'user-c-1';
      await db.into(db.shops).insert(
            ShopsCompanion.insert(
              id: shopBId,
              name: 'Shop B Stores',
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.devices).insert(
            DevicesCompanion.insert(
              id: deviceCId,
              shopId: shopBId,
              deviceName: 'Counter C1',
              deviceCode: 'C1',
              registeredAtEpochMs: now,
            ),
          );
      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: cashierCId,
              fullName: 'Cashier C',
              phoneOrUsername: 'cashier_c',
              pinHash: '32000:AAEC:U4nz',
              createdAtEpochMs: now,
            ),
          );
      await db.into(db.shopMembers).insert(
            ShopMembersCompanion.insert(
              id: 'mem-c-1',
              shopId: shopBId,
              userId: cashierCId,
              role: UserRole.CASHIER,
              createdAtEpochMs: now,
            ),
          );

      final repo = DriftCheckoutRepository(database: db, timeProvider: clock);

      final ctxA = AuthenticatedCheckoutContext(
        shopId: shopA.shopId,
        deviceId: deviceAId,
        cashierId: cashierAId,
      );
      final ctxADeviceB = AuthenticatedCheckoutContext(
        shopId: shopA.shopId,
        deviceId: deviceBId,
        cashierId: cashierAId,
      );
      final ctxB = AuthenticatedCheckoutContext(
        shopId: shopA.shopId,
        deviceId: deviceBId,
        cashierId: cashierBId,
      );
      const ctxC = AuthenticatedCheckoutContext(
        shopId: shopBId,
        deviceId: deviceCId,
        cashierId: cashierCId,
      );

      final tokenA = (await repo.getOrCreateCheckoutSession(context: ctxA)
              as PosSuccess<String>)
          .data;
      await db.into(db.authSessions).insert(
            AuthSessionsCompanion.insert(
              deviceId: deviceBId,
              shopId: shopA.shopId,
              userId: cashierAId,
              sessionState: AuthSessionState.AUTHENTICATED,
              lastActivityEpochMs: now,
              authenticatedAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
            mode: InsertMode.insertOrReplace,
          );
      final tokenADeviceB = (await repo.getOrCreateCheckoutSession(
              context: ctxADeviceB) as PosSuccess<String>)
          .data;
      await db.into(db.authSessions).insert(
            AuthSessionsCompanion.insert(
              deviceId: deviceBId,
              shopId: shopA.shopId,
              userId: cashierBId,
              sessionState: AuthSessionState.AUTHENTICATED,
              lastActivityEpochMs: now,
              authenticatedAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
            mode: InsertMode.insertOrReplace,
          );
      final tokenB = (await repo.getOrCreateCheckoutSession(context: ctxB)
              as PosSuccess<String>)
          .data;
      await db.into(db.authSessions).insert(
            AuthSessionsCompanion.insert(
              deviceId: deviceCId,
              shopId: shopBId,
              userId: cashierCId,
              sessionState: AuthSessionState.AUTHENTICATED,
              lastActivityEpochMs: now,
              authenticatedAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
            mode: InsertMode.insertOrReplace,
          );
      final tokenC = (await repo.getOrCreateCheckoutSession(context: ctxC)
              as PosSuccess<String>)
          .data;

      expect({tokenA, tokenADeviceB, tokenB, tokenC}.length, 4);
      expect((await db.select(db.checkoutSessions).get()).length, 4);

      // Clear ONLY Cashier A / Device A's session
      await repo.clearCheckoutSession(
        context: ctxA,
        expectedClientTransactionId: tokenA,
      );

      final remaining = await db.select(db.checkoutSessions).get();
      expect(remaining.length, 3);

      // Cashier A / Device A is removed
      expect(
        remaining.where(
          (r) =>
              r.shopId == shopA.shopId &&
              r.cashierId == cashierAId &&
              r.deviceId == deviceAId,
        ),
        isEmpty,
      );

      // Same cashier on another device (Device B) remains intact
      expect(
        remaining
            .singleWhere(
              (r) =>
                  r.shopId == shopA.shopId &&
                  r.cashierId == cashierAId &&
                  r.deviceId == deviceBId,
            )
            .clientTransactionId,
        tokenADeviceB,
      );

      // Cashier B / Device B in Shop A remains intact
      expect(
        remaining
            .singleWhere(
              (r) =>
                  r.shopId == shopA.shopId &&
                  r.cashierId == cashierBId &&
                  r.deviceId == deviceBId,
            )
            .clientTransactionId,
        tokenB,
      );

      // Cashier C / Device C in Shop B remains intact
      expect(
        remaining
            .singleWhere(
              (r) =>
                  r.shopId == shopBId &&
                  r.cashierId == cashierCId &&
                  r.deviceId == deviceCId,
            )
            .clientTransactionId,
        tokenC,
      );
    });

    test(
        'Test B: cross-shop product in Shop A cart is rejected, Shop B stock is unchanged, and conditional SQL guard blocks cross-shop decrement',
        () async {
      final db = EssyPosDatabase.inMemory();
      addTearDown(db.close);
      final clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 6, 30, 0).millisecondsSinceEpoch,
      );
      final now = clock.nowEpochMs();

      await DatabaseInitializer(database: db, timeProvider: clock)
          .ensureInitialized();
      final shopA = (await db.loadFoundationSnapshot())!;

      // Create Shop B + a Shop B product with known stock = 10.000 units
      const shopBId = 'shop-b-prod-iso';
      const deviceBId = 'dev-b-prod';
      const productBId = 'prod-shop-b-only';
      const initialStockB = 10000;

      await db.into(db.shops).insert(
            ShopsCompanion.insert(
              id: shopBId,
              name: 'Shop B Isolated',
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.devices).insert(
            DevicesCompanion.insert(
              id: deviceBId,
              shopId: shopBId,
              deviceName: 'Counter B',
              deviceCode: 'B1',
              registeredAtEpochMs: now,
            ),
          );
      await db.into(db.products).insert(
            ProductsCompanion.insert(
              id: productBId,
              shopId: shopBId,
              name: 'Shop B Exclusive Tea',
              nameSearchKey: 'shop b exclusive tea',
              sellingPriceCents: 45000,
              currentStockMilli: initialStockB,
              minStockMilli: 1000,
              unitType: const Value(UnitType.PACK),
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.stockMovements).insert(
            StockMovementsCompanion.insert(
              id: 'mv-open-b',
              shopId: shopBId,
              productId: productBId,
              deviceId: deviceBId,
              userId: shopA.activeUserId,
              movementType: StockMovementType.OPENING_STOCK,
              quantityDeltaMilli: initialStockB,
              balanceAfterMilli: initialStockB,
              createdAtEpochMs: now,
            ),
          );

      // Lowest-level DB path: insert a cart_draft_items row in Shop A referencing Shop B's product
      await db.into(db.cartDraftItems).insert(
            CartDraftItemsCompanion.insert(
              shopId: shopA.shopId,
              cashierId: Value(shopA.activeUserId),
              deviceId: Value(shopA.deviceId),
              productId: productBId,
              quantityMilli: 2000,
              unitPriceCentsSnapshot: const Value(45000),
              addedOrder: 1,
              updatedAtEpochMs: now,
            ),
          );

      final repo = DriftCheckoutRepository(database: db, timeProvider: clock);
      final useCase = CompleteCashSaleUseCase(repo);

      final res = await useCase.execute(
        context: AuthenticatedCheckoutContext(
          shopId: shopA.shopId,
          deviceId: shopA.deviceId,
          cashierId: shopA.activeUserId,
        ),
        request: const CheckoutRequest(
          clientTransactionId: 'tx-cross-shop-product-attempt',
          cashReceivedCents: 100000,
        ),
      );

      // 1. Checkout is rejected (missingProduct within Shop A's scope)
      expect(res, isA<PosError<CheckoutResult>>());
      expect((res as PosError<CheckoutResult>).code, 'missingProduct');

      // 2. Shop B product stock is completely unchanged
      final prodB = await (db.select(db.products)
            ..where((t) => t.id.equals(productBId)))
          .getSingle();
      expect(prodB.currentStockMilli, initialStockB);
      expect(await db.calculateLedgerBalanceMilli(productBId), initialStockB);

      // 3. No sale, payment, SALE stock_movement, or SALE sync_event created
      expect(await db.select(db.sales).get(), isEmpty);
      expect(await db.select(db.saleItems).get(), isEmpty);
      expect(await db.select(db.payments).get(), isEmpty);
      expect(
        await (db.select(db.stockMovements)
              ..where(
                  (t) => t.movementType.equals(StockMovementType.SALE.name)))
            .get(),
        isEmpty,
      );
      expect(
        await (db.select(db.syncEvents)
              ..where((t) => t.entityType.equals(SyncEntityType.SALE.name)))
            .get(),
        isEmpty,
      );

      // 4. Shop A's cart draft row is preserved after failure
      final preservedDrafts = await (db.select(db.cartDraftItems)
            ..where(
              (t) =>
                  t.shopId.equals(shopA.shopId) &
                  t.cashierId.equals(shopA.activeUserId) &
                  t.deviceId.equals(shopA.deviceId),
            ))
          .get();
      expect(preservedDrafts.length, 1);
      expect(preservedDrafts.single.productId, productBId);

      // 5. Directly verify the conditional SQL guard rejects cross-shop decrement (0 rows affected)
      final affected = await db.customUpdate(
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
          Variable.withInt(2000),
          Variable.withInt(now),
          Variable.withString(productBId),
          Variable.withString(shopA.shopId), // Wrong shop!
        ],
        updates: {db.products},
        updateKind: UpdateKind.update,
      );
      expect(affected, 0);
      final prodBAfterSql = await (db.select(db.products)
            ..where((t) => t.id.equals(productBId)))
          .getSingle();
      expect(prodBAfterSql.currentStockMilli, initialStockB);
    });

    test(
        'Test C: unresolved checkout session survives file-backed DB restart, preserves cart & token, and completes cleanly on retry',
        () async {
      final tempDir =
          await Directory.systemTemp.createTemp('essy_unresolved_restart_');
      addTearDown(() => tempDir.delete(recursive: true));
      final dbFile = File(p.join(tempDir.path, 'unresolved_session.db'));
      final clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 7, 0, 0).millisecondsSinceEpoch,
      );

      late final String originalToken;
      late final ShopFoundationSnapshot snap1;

      // --- Session 1: Create checkout session & cart, fail before commit, close DB & dispose ---
      final db1 = EssyPosDatabase.openFileSync(dbFile);
      final container1 = ProviderContainer(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(db1),
          seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
          timeProvider.overrideWithValue(clock),
        ],
      );
      try {
        snap1 =
            (await container1.read(shopFoundationBootstrapProvider.future))!;
        await container1
            .read(authSessionControllerProvider.notifier)
            .initializeSession(shopId: snap1.shopId, deviceId: snap1.deviceId);
        final prodRepo1 =
            DriftProductRepository(database: db1, timeProvider: clock);
        final cartRepo1 =
            DriftCartRepository(database: db1, timeProvider: clock);
        final biscuit = (await prodRepo1.findByExactBarcode(
          shopId: snap1.shopId,
          barcode: '4791016001190', // Rs. 170.00
        ))!;
        await cartRepo1.addProduct(
          scope: CartScope(
            shopId: snap1.shopId,
            cashierId: snap1.activeUserId,
            deviceId: snap1.deviceId,
          ),
          productId: biscuit.id,
          quantityMilli: 3000, // Rs. 510.00
        );

        final controller1 =
            container1.read(checkoutControllerProvider.notifier);
        originalToken = (await controller1.ensureSessionToken())!;
        expect(originalToken, isNotEmpty);

        // Retryable failure before commit (insufficient cash) -> session stays unresolved
        final failed = await controller1.submitCashCheckout(
          cashReceivedCents: 40000,
        );
        expect((failed as PosError<CheckoutResult>).code, 'insufficientCash');
        expect(await db1.select(db1.sales).get(), isEmpty);
      } finally {
        container1.dispose();
        await db1.close();
      }

      // --- Session 2: Reopen same file-backed DB with brand-new repository & controller ---
      final db2 = EssyPosDatabase.openFileSync(dbFile);
      final container2 = ProviderContainer(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(db2),
          timeProvider.overrideWithValue(clock),
        ],
      );
      try {
        await container2.read(shopFoundationBootstrapProvider.future);
        await container2
            .read(authSessionControllerProvider.notifier)
            .initializeSession();
        final controller2 =
            container2.read(checkoutControllerProvider.notifier);

        // 1. No sale exists before checkout; recoverPendingCheckout returns null without losing session
        expect(await db2.select(db2.sales).get(), isEmpty);
        expect(await controller2.recoverPendingCheckout(), isNull);

        // 2. Original transaction ID is recovered with zero duplicate session rows
        final recoveredToken = await controller2.ensureSessionToken();
        expect(recoveredToken, originalToken);
        final sessionRows = await db2.select(db2.checkoutSessions).get();
        expect(sessionRows.length, 1);
        expect(sessionRows.single.clientTransactionId, originalToken);

        // 3. Cart remains intact after restart
        final cartRepo2 =
            DriftCartRepository(database: db2, timeProvider: clock);
        final cart = await cartRepo2.getCart(
          CartScope(
            shopId: snap1.shopId,
            cashierId: snap1.activeUserId,
            deviceId: snap1.deviceId,
          ),
        );
        expect(cart.itemCount, 1);
        expect(cart.items.single.quantityMilli, 3000);
        expect(cart.subtotalCents, 51000);

        // 4. Cashier retries checkout -> creates exactly 1 sale with the original token & accurate receipt
        final retryRes = await controller2.submitCashCheckout(
          cashReceivedCents: 60000,
        );
        expect(retryRes, isA<PosSuccess<CheckoutResult>>());
        final receipt = (retryRes as PosSuccess<CheckoutResult>).data.receipt;
        expect(receipt.clientTransactionId, originalToken);
        expect(receipt.subtotalCents, 51000);
        expect(receipt.totalCents, 51000);
        expect(receipt.cashReceivedCents, 60000);
        expect(receipt.changeGivenCents, 9000);
        expect((await db2.select(db2.sales).get()).length, 1);
        expect(await db2.select(db2.checkoutSessions).get(), isEmpty);
      } finally {
        container2.dispose();
        await db2.close();
      }
    });

    test(
        'Test C (Empty-Cart Recovery): persisted unresolved session with empty cart recovers safely across restart',
        () async {
      final tempDir =
          await Directory.systemTemp.createTemp('essy_empty_cart_sess_');
      addTearDown(() => tempDir.delete(recursive: true));
      final dbFile = File(p.join(tempDir.path, 'empty_cart_session.db'));
      final clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 7, 30, 0).millisecondsSinceEpoch,
      );

      late final String persistedToken;

      // Session 1: Create checkout session while cart is empty, then close DB
      final db1 = EssyPosDatabase.openFileSync(dbFile);
      final container1 = ProviderContainer(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(db1),
          seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
          timeProvider.overrideWithValue(clock),
        ],
      );
      try {
        await container1.read(shopFoundationBootstrapProvider.future);
        await container1
            .read(authSessionControllerProvider.notifier)
            .initializeSession();
        persistedToken = (await container1
            .read(checkoutControllerProvider.notifier)
            .ensureSessionToken())!;
        expect(persistedToken, isNotEmpty);
      } finally {
        container1.dispose();
        await db1.close();
      }

      // Session 2: Reopen DB, recover with empty cart -> no crash, no fake sale, clean emptyCart rejection
      final db2 = EssyPosDatabase.openFileSync(dbFile);
      final container2 = ProviderContainer(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(db2),
          timeProvider.overrideWithValue(clock),
        ],
      );
      try {
        await container2.read(shopFoundationBootstrapProvider.future);
        await container2
            .read(authSessionControllerProvider.notifier)
            .initializeSession();
        final controller2 =
            container2.read(checkoutControllerProvider.notifier);

        expect(await controller2.recoverPendingCheckout(), isNull);
        expect(await controller2.ensureSessionToken(), persistedToken);

        final res = await controller2.submitCashCheckout(
          cashReceivedCents: 10000,
        );
        expect(res, isA<PosError<CheckoutResult>>());
        expect((res as PosError<CheckoutResult>).code, 'emptyCart');
        expect(await db2.select(db2.sales).get(), isEmpty);
        expect(await db2.select(db2.payments).get(), isEmpty);
        expect(
          await (db2.select(db2.stockMovements)
                ..where(
                    (t) => t.movementType.equals(StockMovementType.SALE.name)))
              .get(),
          isEmpty,
        );
        expect(
          await (db2.select(db2.syncEvents)
                ..where((t) => t.entityType.equals(SyncEntityType.SALE.name)))
              .get(),
          isEmpty,
        );
      } finally {
        container2.dispose();
        await db2.close();
      }
    });
  });
}
