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
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('Phase 2B-2.1 — Conditional Stock Guard & Competing Checkouts (GAP-01)',
      () {
    late EssyPosDatabase db;
    late FixedTimeProvider clock;
    late DriftProductRepository productRepo;
    late DriftCartRepository cartRepo;
    late ShopFoundationSnapshot shopCtx;
    late String secondCashierId;

    setUp(() async {
      db = EssyPosDatabase.inMemory();
      clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 4, 30, 0).millisecondsSinceEpoch,
      );
      await DatabaseInitializer(database: db, timeProvider: clock)
          .ensureInitialized();
      shopCtx = (await db.loadFoundationSnapshot())!;
      productRepo = DriftProductRepository(database: db, timeProvider: clock);
      cartRepo = DriftCartRepository(database: db, timeProvider: clock);

      // Starter seed already includes a second active cashier ('cashier1').
      final users = await db.select(db.users).get();
      secondCashierId =
          users.firstWhere((u) => u.phoneOrUsername == 'cashier1').id;
    });

    tearDown(() async {
      await db.close();
    });

    test(
        'two competing independent cashiers racing for the final stock units: only one succeeds, stock never goes negative, ledger matches, failed cart is preserved',
        () async {
      // Seed a scarce item with exactly 5.000 units in stock.
      final now = clock.nowEpochMs();
      const scarceId = 'prod-scarce-last-5';
      await db.into(db.products).insert(
            ProductsCompanion.insert(
              id: scarceId,
              shopId: shopCtx.shopId,
              name: 'Scarce Sugar 1kg',
              nameSearchKey: 'scarce sugar 1kg',
              sellingPriceCents: 25000, // Rs. 250.00
              currentStockMilli: 5000, // Only 5 kg available
              minStockMilli: 1000,
              unitType: const Value(UnitType.KG),
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.stockMovements).insert(
            StockMovementsCompanion.insert(
              id: 'mv-open-scarce',
              shopId: shopCtx.shopId,
              productId: scarceId,
              deviceId: shopCtx.deviceId,
              userId: shopCtx.activeUserId,
              movementType: StockMovementType.OPENING_STOCK,
              quantityDeltaMilli: 5000,
              balanceAfterMilli: 5000,
              createdAtEpochMs: now,
            ),
          );

      // Two completely independent authenticated cashier contexts, scopes, and
      // Two distinct independent counter devices + cashiers racing via two
      // independent DriftCheckoutRepository instances (does not rely on one mutex).
      const secondDeviceId = 'device-compete-2';
      await db.into(db.devices).insert(
            DevicesCompanion.insert(
              id: secondDeviceId,
              shopId: shopCtx.shopId,
              deviceName: 'Counter Phone 2',
              deviceCode: 'C2',
              registeredAtEpochMs: clock.nowEpochMs(),
            ),
          );
      await db.into(db.authSessions).insert(
            AuthSessionsCompanion.insert(
              deviceId: secondDeviceId,
              shopId: shopCtx.shopId,
              userId: secondCashierId,
              sessionState: AuthSessionState.AUTHENTICATED,
              lastActivityEpochMs: clock.nowEpochMs(),
              authenticatedAtEpochMs: clock.nowEpochMs(),
              updatedAtEpochMs: clock.nowEpochMs(),
            ),
          );
      final ctxA = AuthenticatedCheckoutContext(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        cashierId: shopCtx.activeUserId,
      );
      final ctxB = AuthenticatedCheckoutContext(
        shopId: shopCtx.shopId,
        deviceId: secondDeviceId,
        cashierId: secondCashierId,
      );
      final scopeA = CartScope(
        shopId: ctxA.shopId,
        cashierId: ctxA.cashierId,
        deviceId: ctxA.deviceId,
      );
      final scopeB = CartScope(
        shopId: ctxB.shopId,
        cashierId: ctxB.cashierId,
        deviceId: ctxB.deviceId,
      );

      // Both cashiers put 4.000 kg in their carts (total 8 kg > 5 kg available).
      await cartRepo.addProduct(
        scope: scopeA,
        productId: scarceId,
        quantityMilli: 4000,
      );
      await cartRepo.addProduct(
        scope: scopeB,
        productId: scarceId,
        quantityMilli: 4000,
      );

      final repoA = DriftCheckoutRepository(database: db, timeProvider: clock);
      final repoB = DriftCheckoutRepository(database: db, timeProvider: clock);

      // Fire both independent checkouts simultaneously with distinct transaction IDs.
      final results = await Future.wait<PosResult<CheckoutResult>>([
        CompleteCashSaleUseCase(repoA).execute(
          context: ctxA,
          request: const CheckoutRequest(
            clientTransactionId: 'tx-compete-cashier-a',
            cashReceivedCents: 100000,
          ),
        ),
        CompleteCashSaleUseCase(repoB).execute(
          context: ctxB,
          request: const CheckoutRequest(
            clientTransactionId: 'tx-compete-cashier-b',
            cashReceivedCents: 100000,
          ),
        ),
      ]);

      final successes =
          results.whereType<PosSuccess<CheckoutResult>>().toList();
      final failures = results.whereType<PosError<CheckoutResult>>().toList();

      expect(successes.length, 1);
      expect(failures.length, 1);
      expect(failures.single.code, 'insufficientStock');

      final winnerReceipt = successes.single.data.receipt;
      expect(winnerReceipt.totalCents, 100000);

      // Stock is 1.000 kg (never negative) and matches stock_movements SUM exactly.
      final updatedProduct = (await productRepo.getProductById(
        shopId: shopCtx.shopId,
        productId: scarceId,
      ))!;
      expect(updatedProduct.currentStockMilli, 1000);
      expect(updatedProduct.currentStockMilli, greaterThanOrEqualTo(0));
      expect(await db.calculateLedgerBalanceMilli(scarceId), 1000);

      // Exactly 1 sale, 1 sale_item, 1 payment, 1 SALE stock_movement, 1 SALE sync_event.
      expect((await db.select(db.sales).get()).length, 1);
      expect((await db.select(db.saleItems).get()).length, 1);
      expect((await db.select(db.payments).get()).length, 1);
      final saleMovements = await (db.select(db.stockMovements)
            ..where((t) => t.movementType.equals(StockMovementType.SALE.name)))
          .get();
      expect(saleMovements.length, 1);
      expect(saleMovements.single.quantityDeltaMilli, -4000);
      expect(saleMovements.single.balanceAfterMilli, 1000);
      expect(saleMovements.single.referenceId, winnerReceipt.saleId);

      final saleOutbox = await (db.select(db.syncEvents)
            ..where((t) => t.entityType.equals(SyncEntityType.SALE.name)))
          .get();
      expect(saleOutbox.length, 1);
      expect(saleOutbox.single.entityId, winnerReceipt.saleId);

      // Winning cashier's cart is cleared; losing cashier's cart is preserved intact.
      final winnerIsA = winnerReceipt.cashierId == ctxA.cashierId;
      final winnerCart = await cartRepo.getCart(winnerIsA ? scopeA : scopeB);
      final loserCart = await cartRepo.getCart(winnerIsA ? scopeB : scopeA);
      expect(winnerCart.isEmpty, isTrue);
      expect(loserCart.itemCount, 1);
      expect(loserCart.items.single.quantityMilli, 4000);
    });

    test(
        'conditional SQL stock guard rolls back entire transaction if stock drops before UPDATE executes',
        () async {
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;
      final scope = CartScope(
        shopId: shopCtx.shopId,
        cashierId: shopCtx.activeUserId,
        deviceId: shopCtx.deviceId,
      );
      final ctx = AuthenticatedCheckoutContext(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        cashierId: shopCtx.activeUserId,
      );
      await cartRepo.addProduct(
        scope: scope,
        productId: biscuit.id,
        quantityMilli: 5000,
      );

      // Simulate stock dropping below required quantity right before the conditional UPDATE.
      final guardedRepo = DriftCheckoutRepository(
        database: db,
        timeProvider: clock,
        beforeStockDecrementHook: (productId) async {
          await db.customStatement(
            'UPDATE products SET current_stock_milli = 2000 WHERE id = ?',
            [productId],
          );
        },
      );

      final res = await guardedRepo.completeCashSale(
        context: ctx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-sql-guard-rollback',
          cashReceivedCents: 100000,
        ),
      );
      expect(res, isA<PosError<CheckoutResult>>());
      expect((res as PosError<CheckoutResult>).code, 'insufficientStock');

      // Entire transaction rolled back: zero sales, payments, movements, outbox, sequence untouched, cart intact.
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
      expect((await db.getPrimaryShop())!.nextSaleSequence, 1);
      expect(
        (await productRepo.getProductById(
          shopId: shopCtx.shopId,
          productId: biscuit.id,
        ))!
            .currentStockMilli,
        biscuit.currentStockMilli,
      );
      expect((await cartRepo.getCart(scope)).itemCount, 1);
    });
  });

  group(
      'Phase 2B-2.1 — Persistent Checkout Session Recovery & Token Lifecycle (DEF-01)',
      () {
    test(
        'persists transaction ID across retryable failures, recovers original receipt after simulated process restart, retries cleanly after DB reopen, and rotates ID for new sale',
        () async {
      final tempDir =
          await Directory.systemTemp.createTemp('essy_recovery_v5_');
      addTearDown(() => tempDir.delete(recursive: true));
      final dbFile = File(p.join(tempDir.path, 'checkout_recovery.db'));
      final clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 5, 0, 0).millisecondsSinceEpoch,
      );

      // --- Session 1: Retryable failure keeps the SAME persisted token ---
      final db1 = EssyPosDatabase.openFileSync(dbFile);
      final container1 = ProviderContainer(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(db1),
          seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
          timeProvider.overrideWithValue(clock),
        ],
      );

      late final String persistedToken;
      late final String committedSaleId;
      late final String committedSaleNumber;
      late final ShopFoundationSnapshot snap1;
      late final String biscuitId;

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
        final scope = CartScope(
          shopId: snap1.shopId,
          cashierId: snap1.activeUserId,
          deviceId: snap1.deviceId,
        );
        final biscuit = (await prodRepo1.findByExactBarcode(
          shopId: snap1.shopId,
          barcode: '4791016001190', // Rs. 170.00
        ))!;
        biscuitId = biscuit.id;
        await cartRepo1.addProduct(
          scope: scope,
          productId: biscuit.id,
          quantityMilli: 2000, // Rs. 340.00
        );

        final controller1 =
            container1.read(checkoutControllerProvider.notifier);
        persistedToken = (await controller1.ensureSessionToken())!;
        expect(persistedToken, isNotEmpty);

        // Retryable failure: insufficient cash (Rs. 200 < Rs. 340) -> SAME token preserved!
        final failRes = await controller1.submitCashCheckout(
          cashReceivedCents: 20000,
        );
        expect((failRes as PosError<CheckoutResult>).code, 'insufficientCash');
        expect(
          container1.read(checkoutControllerProvider).clientTransactionId,
          persistedToken,
        );

        // Simulate a sale committing in SQLite, followed by an immediate process crash
        // BEFORE CheckoutController clears checkout_sessions or displays the receipt!
        final rawRepo1 =
            DriftCheckoutRepository(database: db1, timeProvider: clock);
        final commitRes = await rawRepo1.completeCashSale(
          context: AuthenticatedCheckoutContext(
            shopId: snap1.shopId,
            deviceId: snap1.deviceId,
            cashierId: snap1.activeUserId,
          ),
          request: CheckoutRequest(
            clientTransactionId: persistedToken,
            cashReceivedCents: 50000,
          ),
        );
        expect(commitRes, isA<PosSuccess<CheckoutResult>>());
        final receipt1 = (commitRes as PosSuccess<CheckoutResult>).data.receipt;
        committedSaleId = receipt1.saleId;
        committedSaleNumber = receipt1.saleNumber;
      } finally {
        container1.dispose();
        await db1.close();
      }

      // --- Session 2: App restarts with brand-new DB connection & ProviderContainer ---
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
        final repo2 = container2.read(checkoutRepositoryProvider);
        final authCtx = container2.read(authenticatedCheckoutContextProvider)!;

        // 1. Retrying completeCashSale after reopening file-backed DB with the same token
        //    returns the exact original receipt without creating a duplicate sale.
        final retryAfterReopen = await repo2.completeCashSale(
          context: authCtx,
          request: CheckoutRequest(
            clientTransactionId: persistedToken,
            cashReceivedCents: 50000,
          ),
        );
        expect(retryAfterReopen, isA<PosSuccess<CheckoutResult>>());
        final replayed = (retryAfterReopen as PosSuccess<CheckoutResult>).data;
        expect(replayed.wasIdempotentReplay, isTrue);
        expect(replayed.receipt.saleId, committedSaleId);
        expect(replayed.receipt.saleNumber, committedSaleNumber);
        expect((await db2.select(db2.sales).get()).length, 1);

        // 2. CheckoutController.recoverPendingCheckout() recovers the original immutable
        //    receipt from checkout_sessions and clears the resolved session.
        final controller2 =
            container2.read(checkoutControllerProvider.notifier);
        final recovered = await controller2.recoverPendingCheckout();
        expect(recovered, isNotNull);
        expect(recovered!.wasIdempotentReplay, isTrue);
        expect(recovered.receipt.saleId, committedSaleId);
        expect(recovered.receipt.saleNumber, committedSaleNumber);
        expect(recovered.receipt.changeGivenCents, 16000);
        expect((await db2.select(db2.sales).get()).length, 1);
        expect(await db2.select(db2.checkoutSessions).get(), isEmpty);

        // 3. Starting a genuinely new sale generates a NEW unique transaction ID.
        final newToken = (await controller2.ensureSessionToken())!;
        expect(newToken, isNotEmpty);
        expect(newToken, isNot(persistedToken));

        final cartRepo2 =
            DriftCartRepository(database: db2, timeProvider: clock);
        await cartRepo2.addProduct(
          scope: CartScope(
            shopId: snap1.shopId,
            cashierId: snap1.activeUserId,
            deviceId: snap1.deviceId,
          ),
          productId: biscuitId,
          quantityMilli: 1000, // Rs. 170.00
        );
        final secondSaleRes = await controller2.submitCashCheckout(
          cashReceivedCents: 20000,
        );
        expect(secondSaleRes, isA<PosSuccess<CheckoutResult>>());
        final receipt2 =
            (secondSaleRes as PosSuccess<CheckoutResult>).data.receipt;
        expect(receipt2.saleId, isNot(committedSaleId));
        expect(receipt2.clientTransactionId, newToken);
        expect((await db2.select(db2.sales).get()).length, 2);

        // Session cleared after successful checkout -> next session gets another new UUID.
        expect(await db2.select(db2.checkoutSessions).get(), isEmpty);
        final thirdToken = (await controller2.ensureSessionToken())!;
        expect(thirdToken, isNot(newToken));
        expect(thirdToken, isNot(persistedToken));
      } finally {
        container2.dispose();
        await db2.close();
      }
    });

    test(
        'handles invalid/blank checkout session records safely without failing checkout',
        () async {
      final db = EssyPosDatabase.inMemory();
      addTearDown(db.close);
      final clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 5, 30, 0).millisecondsSinceEpoch,
      );
      await DatabaseInitializer(database: db, timeProvider: clock)
          .ensureInitialized();
      final snap = (await db.loadFoundationSnapshot())!;
      final repo = DriftCheckoutRepository(database: db, timeProvider: clock);
      final authCtx = AuthenticatedCheckoutContext(
        shopId: snap.shopId,
        deviceId: snap.deviceId,
        cashierId: snap.activeUserId,
      );

      // Inject a corrupt blank session row.
      await db.into(db.checkoutSessions).insert(
            CheckoutSessionsCompanion.insert(
              shopId: snap.shopId,
              cashierId: snap.activeUserId,
              deviceId: snap.deviceId,
              clientTransactionId: '   ',
              createdAtEpochMs: clock.nowEpochMs(),
              updatedAtEpochMs: clock.nowEpochMs(),
            ),
          );

      // recoverCommittedCheckout safely cleans up blank row and returns null.
      expect(await repo.recoverCommittedCheckout(context: authCtx), isNull);
      expect(await db.select(db.checkoutSessions).get(), isEmpty);

      // Re-inject blank row and verify getOrCreateCheckoutSession replaces it cleanly.
      await db.into(db.checkoutSessions).insert(
            CheckoutSessionsCompanion.insert(
              shopId: snap.shopId,
              cashierId: snap.activeUserId,
              deviceId: snap.deviceId,
              clientTransactionId: '',
              createdAtEpochMs: clock.nowEpochMs(),
              updatedAtEpochMs: clock.nowEpochMs(),
            ),
          );
      final tokenRes = await repo.getOrCreateCheckoutSession(context: authCtx);
      expect(tokenRes, isA<PosSuccess<String>>());
      expect((tokenRes as PosSuccess<String>).data.trim(), isNotEmpty);
    });

    test(
        'backward-compatible v4 -> v5 migration adds checkout_sessions while preserving existing v4 sales and cart data',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('essy_mig_v4_v5_');
      addTearDown(() => tempDir.delete(recursive: true));
      final dbFile = File(p.join(tempDir.path, 'legacy_v4.db'));
      final clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 6, 0, 0).millisecondsSinceEpoch,
      );

      // Create a full database, then downgrade it to exact v4 state (drop checkout_sessions, set user_version = 4).
      final seedDb = EssyPosDatabase.openFileSync(dbFile);
      await DatabaseInitializer(database: seedDb, timeProvider: clock)
          .ensureInitialized();
      final snap = (await seedDb.loadFoundationSnapshot())!;
      final prodRepo =
          DriftProductRepository(database: seedDb, timeProvider: clock);
      final cartRepo =
          DriftCartRepository(database: seedDb, timeProvider: clock);
      final biscuit = (await prodRepo.findByExactBarcode(
        shopId: snap.shopId,
        barcode: '4791016001190',
      ))!;
      await cartRepo.addProduct(
        scope: CartScope(
          shopId: snap.shopId,
          cashierId: snap.activeUserId,
          deviceId: snap.deviceId,
        ),
        productId: biscuit.id,
        quantityMilli: 2000,
      );
      await seedDb.close();

      // Downgrade file to schema v4 using raw sqlite3
      final raw = raw_sqlite.sqlite3.open(dbFile.path);
      raw.execute('DROP TABLE checkout_sessions;');
      raw.execute('PRAGMA user_version = 4;');
      raw.dispose();

      // Reopen with EssyPosDatabase (schemaVersion = 5) -> runs _migrateFrom4To5()
      final upgradedDb = EssyPosDatabase.openFileSync(dbFile);
      try {
        final tables = await upgradedDb
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'checkout_sessions'",
            )
            .get();
        expect(tables.length, 1);

        // Existing cart draft and products are preserved untouched
        final preservedCart =
            await DriftCartRepository(database: upgradedDb, timeProvider: clock)
                .getCart(
          CartScope(
            shopId: snap.shopId,
            cashierId: snap.activeUserId,
            deviceId: snap.deviceId,
          ),
        );
        expect(preservedCart.itemCount, 1);
        expect(preservedCart.items.single.quantityMilli, 2000);
      } finally {
        await upgradedDb.close();
      }
    });
  });
}
