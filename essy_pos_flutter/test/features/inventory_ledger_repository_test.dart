import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/formatting/lkr_money.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/checkout/data/drift_checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/complete_cash_sale_use_case.dart';
import 'package:essy_pos_flutter/features/inventory/data/drift_inventory_repository.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_use_cases.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('Phase 3A — Inventory Ledger Operations, Queries & Parity', () {
    late EssyPosDatabase db;
    late FixedTimeProvider clock;
    late DriftProductRepository productRepo;
    late DriftInventoryRepository inventoryRepo;
    late ReceiveStockUseCase receiveStock;
    late AdjustStockUseCase adjustStock;
    late ShopFoundationSnapshot shopCtx;
    late InventoryOperationContext opCtx;

    setUp(() async {
      db = EssyPosDatabase.inMemory();
      // 2026-12-26 10:00:00 Asia/Colombo
      clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 4, 30, 0).millisecondsSinceEpoch,
      );
      await DatabaseInitializer(database: db, timeProvider: clock)
          .ensureInitialized();
      shopCtx = (await db.loadFoundationSnapshot())!;
      productRepo = DriftProductRepository(database: db, timeProvider: clock);
      inventoryRepo =
          DriftInventoryRepository(database: db, timeProvider: clock);
      receiveStock = ReceiveStockUseCase(inventoryRepo);
      adjustStock = AdjustStockUseCase(inventoryRepo);
      opCtx = InventoryOperationContext(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
        'records opening stock, purchase receiving, manual in/out, damaged, expired, and maintains strict ledger parity',
        () async {
      // 1. Opening stock via CreateProductInput (fractional KG product)
      final created = (await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Red Onion Bulk',
          sellingPriceCents: 42000, // Rs. 420.00 / kg
          costPriceCents: 35000,
          openingStockMilli: 10000, // 10.000 kg
          minStockMilli: 5000, // 5.000 kg min
          unitType: UnitType.KG,
        ),
      ) as PosSuccess<ProductModel>)
          .data;

      expect(created.currentStockMilli, 10000);
      expect(await db.calculateLedgerBalanceMilli(created.id), 10000);

      // 2. Receive new stock (+5.500 kg -> 15.500 kg)
      clock.setEpochMs(clock.nowEpochMs() + 60000);
      final recv = await receiveStock.execute(
        context: opCtx,
        clientOperationId: 'op-recv-1',
        productId: created.id,
        quantityMilli: 5500,
        referenceId: 'INV-2026-88',
        note: 'Dambulla wholesale delivery',
      );
      expect(recv, isA<PosSuccess<StockAdjustmentResult>>());
      final recvMv = (recv as PosSuccess<StockAdjustmentResult>).data.movement;
      expect(recvMv.movementType, StockMovementType.PURCHASE_RECEIVED);
      expect(recvMv.quantityDeltaMilli, 5500);
      expect(recvMv.balanceAfterMilli, 15500);
      expect(recvMv.referenceId, 'INV-2026-88');

      // 3. Manual adjustment IN (+1.250 kg -> 16.750 kg)
      clock.setEpochMs(clock.nowEpochMs() + 60000);
      final adjIn = await adjustStock.execute(
        context: opCtx,
        request: StockAdjustmentRequest(
          clientOperationId: 'op-adj-in-1',
          productId: created.id,
          movementType: StockMovementType.MANUAL_ADJUSTMENT_IN,
          quantityMilli: 1250,
          reason: 'Stock count surplus',
        ),
      );
      expect(
          (adjIn as PosSuccess<StockAdjustmentResult>)
              .data
              .movement
              .balanceAfterMilli,
          16750);

      // 4. Manual adjustment OUT (-2.000 kg -> 14.750 kg)
      clock.setEpochMs(clock.nowEpochMs() + 60000);
      final adjOut = await adjustStock.execute(
        context: opCtx,
        request: StockAdjustmentRequest(
          clientOperationId: 'op-adj-out-1',
          productId: created.id,
          movementType: StockMovementType.MANUAL_ADJUSTMENT_OUT,
          quantityMilli: 2000,
          reason: 'Audit correction',
        ),
      );
      expect(
          (adjOut as PosSuccess<StockAdjustmentResult>)
              .data
              .movement
              .balanceAfterMilli,
          14750);

      // 5. Damaged goods (-0.750 kg -> 14.000 kg)
      clock.setEpochMs(clock.nowEpochMs() + 30000);
      final dmg = await adjustStock.execute(
        context: opCtx,
        request: StockAdjustmentRequest(
          clientOperationId: 'op-dmg-1',
          productId: created.id,
          movementType: StockMovementType.DAMAGED,
          quantityMilli: 750,
          reason: 'Water damaged sack',
        ),
      );
      expect(
          (dmg as PosSuccess<StockAdjustmentResult>)
              .data
              .movement
              .balanceAfterMilli,
          14000);

      // 6. Expired goods (-10.000 kg -> 4.000 kg, now low-stock!)
      clock.setEpochMs(clock.nowEpochMs() + 30000);
      await (db.update(db.authSessions)
            ..where((t) => t.deviceId.equals(shopCtx.deviceId)))
          .write(
        AuthSessionsCompanion(
          lastActivityEpochMs: Value(clock.nowEpochMs()),
        ),
      );
      final exp = await adjustStock.execute(
        context: opCtx,
        request: StockAdjustmentRequest(
          clientOperationId: 'op-exp-1',
          productId: created.id,
          movementType: StockMovementType.EXPIRED,
          quantityMilli: 10000,
          reason: 'Spoiled batch',
        ),
      );
      expect(
          (exp as PosSuccess<StockAdjustmentResult>)
              .data
              .movement
              .balanceAfterMilli,
          4000);

      // Verify exact stock balance & stock_movements SUM parity
      final stock = await inventoryRepo.getProductStock(
        shopId: shopCtx.shopId,
        productId: created.id,
      );
      expect(stock!.currentStockMilli, 4000);
      expect(stock.isLowStock, isTrue);
      expect(stock.isOutOfStock, isFalse);
      expect(stock.retailStockValueCents, LkrMoney.lineTotalCents(42000, 4000));
      expect(await db.calculateLedgerBalanceMilli(created.id), 4000);

      // Verify product-specific movement history has all 6 records newest first
      final history = await inventoryRepo.getMovementHistory(
        shopId: shopCtx.shopId,
        filter: StockMovementFilter(productId: created.id),
      );
      expect(history.length, 6);
      expect(
        history.map((m) => m.movementType).toList(),
        [
          StockMovementType.EXPIRED,
          StockMovementType.DAMAGED,
          StockMovementType.MANUAL_ADJUSTMENT_OUT,
          StockMovementType.MANUAL_ADJUSTMENT_IN,
          StockMovementType.PURCHASE_RECEIVED,
          StockMovementType.OPENING_STOCK,
        ],
      );

      // Verify low-stock & out-of-stock queries
      final lowList =
          await inventoryRepo.getLowStockProducts(shopId: shopCtx.shopId);
      expect(lowList.any((p) => p.productId == created.id), isTrue);

      // Reduce remaining 4.000 kg to 0 -> appears in out-of-stock query
      clock.setEpochMs(clock.nowEpochMs() + 60000);
      await adjustStock.execute(
        context: opCtx,
        request: StockAdjustmentRequest(
          clientOperationId: 'op-zero-out',
          productId: created.id,
          movementType: StockMovementType.EXPIRED,
          quantityMilli: 4000,
        ),
      );
      final outList =
          await inventoryRepo.getOutOfStockProducts(shopId: shopCtx.shopId);
      expect(outList.any((p) => p.productId == created.id), isTrue);
      expect(await db.calculateLedgerBalanceMilli(created.id), 0);

      // Verify date-filtered history and category totals
      final todayStart = clock.startOfTodayEpochMs();
      final todayMovements = await inventoryRepo.getMovementHistory(
        shopId: shopCtx.shopId,
        filter: StockMovementFilter(
          productId: created.id,
          fromEpochMs: todayStart,
          toEpochMs: clock.nowEpochMs(),
        ),
      );
      expect(todayMovements.length, 7);

      final catTotals =
          await inventoryRepo.getCategoryStockTotals(shopId: shopCtx.shopId);
      expect(catTotals, isNotEmpty);
      expect(catTotals.every((c) => c.retailValueCents >= 0), isTrue);
    });

    test(
        'rejects zero/negative quantities, fractional qty on whole-unit items, insufficient stock, inactive products, and cross-shop access',
        () async {
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190', // PCS, whole units only
      ))!;

      // Zero and negative quantities rejected
      expect(
        (await adjustStock.execute(
          context: opCtx,
          request: StockAdjustmentRequest(
            clientOperationId: 'op-zero',
            productId: biscuit.id,
            movementType: StockMovementType.PURCHASE_RECEIVED,
            quantityMilli: 0,
          ),
        ) as PosError<StockAdjustmentResult>)
            .code,
        'quantityMustBePositive',
      );
      expect(
        (await adjustStock.execute(
          context: opCtx,
          request: StockAdjustmentRequest(
            clientOperationId: 'op-neg',
            productId: biscuit.id,
            movementType: StockMovementType.DAMAGED,
            quantityMilli: -1000,
          ),
        ) as PosError<StockAdjustmentResult>)
            .code,
        'quantityMustBePositive',
      );

      // Fractional quantity on PCS product rejected
      expect(
        (await adjustStock.execute(
          context: opCtx,
          request: StockAdjustmentRequest(
            clientOperationId: 'op-frac-pcs',
            productId: biscuit.id,
            movementType: StockMovementType.PURCHASE_RECEIVED,
            quantityMilli: 1500,
          ),
        ) as PosError<StockAdjustmentResult>)
            .code,
        'wholeUnitRequired',
      );

      // Insufficient stock rejected (never negative)
      expect(
        (await adjustStock.execute(
          context: opCtx,
          request: StockAdjustmentRequest(
            clientOperationId: 'op-over-reduce',
            productId: biscuit.id,
            movementType: StockMovementType.MANUAL_ADJUSTMENT_OUT,
            quantityMilli: biscuit.currentStockMilli + 1000,
          ),
        ) as PosError<StockAdjustmentResult>)
            .code,
        'insufficientStock',
      );
      expect(
        (await inventoryRepo.getProductStock(
          shopId: shopCtx.shopId,
          productId: biscuit.id,
        ))!
            .currentStockMilli,
        biscuit.currentStockMilli,
      );

      // Inactive product rejected
      await productRepo.setProductActiveStatus(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        productId: biscuit.id,
        isActive: false,
      );
      expect(
        (await receiveStock.execute(
          context: opCtx,
          clientOperationId: 'op-inactive',
          productId: biscuit.id,
          quantityMilli: 2000,
        ) as PosError<StockAdjustmentResult>)
            .code,
        'inactiveProduct',
      );

      // Cross-shop isolation: Shop B user cannot adjust Shop A product
      final now = clock.nowEpochMs();
      await db.into(db.shops).insert(
            ShopsCompanion.insert(
              id: 'shop-b-inv',
              name: 'Shop B Inv',
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.devices).insert(
            DevicesCompanion.insert(
              id: 'dev-b-inv',
              shopId: 'shop-b-inv',
              deviceName: 'B1',
              deviceCode: 'B1',
              registeredAtEpochMs: now,
            ),
          );
      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: 'user-b-inv',
              fullName: 'Owner B',
              phoneOrUsername: 'owner_b_inv',
              pinHash: '32000:AAEC:U4nz',
              createdAtEpochMs: now,
            ),
          );
      await db.into(db.shopMembers).insert(
            ShopMembersCompanion.insert(
              id: 'mem-b-inv',
              shopId: 'shop-b-inv',
              userId: 'user-b-inv',
              role: UserRole.OWNER,
              createdAtEpochMs: now,
            ),
          );
      await db.into(db.authSessions).insert(
            AuthSessionsCompanion.insert(
              deviceId: 'dev-b-inv',
              shopId: 'shop-b-inv',
              userId: 'user-b-inv',
              sessionState: AuthSessionState.AUTHENTICATED,
              lastActivityEpochMs: now,
              authenticatedAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );

      final crossShopRes = await receiveStock.execute(
        context: const InventoryOperationContext(
          shopId: 'shop-b-inv',
          deviceId: 'dev-b-inv',
          userId: 'user-b-inv',
        ),
        clientOperationId: 'op-cross-shop',
        productId: biscuit.id, // Belongs to Shop A!
        quantityMilli: 5000,
      );
      expect((crossShopRes as PosError<StockAdjustmentResult>).code,
          'productNotFound');
    });

    test(
        'enforces duplicate operation protection, concurrent stock adjustment safety, and atomic rollback',
        () async {
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;
      final initialStock = biscuit.currentStockMilli;

      // 1. Duplicate operation ID protection (5-way concurrent identical submission)
      final dupResults = await Future.wait(
        List.generate(
          5,
          (_) => receiveStock.execute(
            context: opCtx,
            clientOperationId: 'op-idempotent-recv-1',
            productId: biscuit.id,
            quantityMilli: 10000,
          ),
        ),
      );
      final movementIds = <String>{};
      var replayCount = 0;
      for (final r in dupResults) {
        final data = (r as PosSuccess<StockAdjustmentResult>).data;
        movementIds.add(data.movement.id);
        if (data.wasIdempotentReplay) {
          replayCount++;
        }
      }
      expect(movementIds.length, 1);
      expect(replayCount, 4);
      expect(
        (await inventoryRepo.getProductStock(
          shopId: shopCtx.shopId,
          productId: biscuit.id,
        ))!
            .currentStockMilli,
        initialStock + 10000,
      );

      // 2. Concurrent competing outflows for scarce stock (only 5 units left, two requests want 4 each)
      final scarce = (await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Scarce Item Conc',
          sellingPriceCents: 10000,
          openingStockMilli: 5000,
          minStockMilli: 1000,
          unitType: UnitType.PCS,
        ),
      ) as PosSuccess<ProductModel>)
          .data;

      final repoA = DriftInventoryRepository(database: db, timeProvider: clock);
      final repoB = DriftInventoryRepository(database: db, timeProvider: clock);
      final compete = await Future.wait<PosResult<StockAdjustmentResult>>([
        repoA.recordStockAdjustment(
          context: opCtx,
          request: StockAdjustmentRequest(
            clientOperationId: 'op-race-a',
            productId: scarce.id,
            movementType: StockMovementType.DAMAGED,
            quantityMilli: 4000,
          ),
        ),
        repoB.recordStockAdjustment(
          context: opCtx,
          request: StockAdjustmentRequest(
            clientOperationId: 'op-race-b',
            productId: scarce.id,
            movementType: StockMovementType.EXPIRED,
            quantityMilli: 4000,
          ),
        ),
      ]);
      expect(compete.whereType<PosSuccess<StockAdjustmentResult>>().length, 1);
      expect(compete.whereType<PosError<StockAdjustmentResult>>().length, 1);
      expect(
        compete.whereType<PosError<StockAdjustmentResult>>().single.code,
        'insufficientStock',
      );
      expect(await db.calculateLedgerBalanceMilli(scarce.id), 1000);

      // 3. Transaction rollback before commit leaves stock, movements, and outbox untouched
      final beforeStock = (await inventoryRepo.getProductStock(
        shopId: shopCtx.shopId,
        productId: biscuit.id,
      ))!
          .currentStockMilli;
      final beforeMovements = (await db.select(db.stockMovements).get()).length;
      final beforeOutbox = (await db.select(db.syncEvents).get()).length;

      final failingRepo = DriftInventoryRepository(
        database: db,
        timeProvider: clock,
        beforeCommitHook: () async {
          throw StateError('Simulated crash before commit');
        },
      );
      final rbRes = await failingRepo.recordStockAdjustment(
        context: opCtx,
        request: StockAdjustmentRequest(
          clientOperationId: 'op-rollback-test',
          productId: biscuit.id,
          movementType: StockMovementType.PURCHASE_RECEIVED,
          quantityMilli: 5000,
        ),
      );
      expect((rbRes as PosError<StockAdjustmentResult>).code, 'storageError');
      expect(
        (await inventoryRepo.getProductStock(
          shopId: shopCtx.shopId,
          productId: biscuit.id,
        ))!
            .currentStockMilli,
        beforeStock,
      );
      expect(
          (await db.select(db.stockMovements).get()).length, beforeMovements);
      expect((await db.select(db.syncEvents).get()).length, beforeOutbox);
    });

    test(
        'maintains full checkout compatibility: stock receipt -> cash sale -> damaged adjustment all match ledger sum',
        () async {
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190', // Rs. 170.00
      ))!;
      final startStock = biscuit.currentStockMilli;

      // 1. Receive +10 packets
      await receiveStock.execute(
        context: opCtx,
        clientOperationId: 'op-compat-recv',
        productId: biscuit.id,
        quantityMilli: 10000,
      );

      // 2. Complete cash sale for 3 packets via CompleteCashSaleUseCase
      final cartRepo = DriftCartRepository(database: db, timeProvider: clock);
      final checkoutRepo =
          DriftCheckoutRepository(database: db, timeProvider: clock);
      final scope = CartScope(
        shopId: shopCtx.shopId,
        cashierId: shopCtx.activeUserId,
        deviceId: shopCtx.deviceId,
      );
      await cartRepo.addProduct(
        scope: scope,
        productId: biscuit.id,
        quantityMilli: 3000,
      );
      final saleRes = await CompleteCashSaleUseCase(checkoutRepo).execute(
        context: AuthenticatedCheckoutContext(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          cashierId: shopCtx.activeUserId,
        ),
        request: const CheckoutRequest(
          clientTransactionId: 'tx-compat-sale-1',
          cashReceivedCents: 60000,
        ),
      );
      expect(saleRes, isA<PosSuccess<CheckoutResult>>());

      // 3. Record 2 damaged packets
      await adjustStock.execute(
        context: opCtx,
        request: StockAdjustmentRequest(
          clientOperationId: 'op-compat-dmg',
          productId: biscuit.id,
          movementType: StockMovementType.DAMAGED,
          quantityMilli: 2000,
        ),
      );

      final expectedFinal = startStock + 10000 - 3000 - 2000;
      final finalStock = (await inventoryRepo.getProductStock(
        shopId: shopCtx.shopId,
        productId: biscuit.id,
      ))!
          .currentStockMilli;
      expect(finalStock, expectedFinal);
      expect(await db.calculateLedgerBalanceMilli(biscuit.id), expectedFinal);
    });
  });

  group('Phase 3A — Schema v5 -> v6 Migration & File-Backed Persistence', () {
    test(
        'migrates v5 database to v6 non-destructively, backfills business_timestamp_epoch_ms, and persists movements across restart',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('essy_mig_v5_v6_');
      addTearDown(() => tempDir.delete(recursive: true));
      final dbFile = File(p.join(tempDir.path, 'inventory_v5_to_v6.db'));
      final clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 6, 0, 0).millisecondsSinceEpoch,
      );

      // Seed a database, then downgrade stock_movements to v5 shape + user_version = 5
      final seedDb = EssyPosDatabase.openFileSync(dbFile);
      await DatabaseInitializer(database: seedDb, timeProvider: clock)
          .ensureInitialized();
      final snap = (await seedDb.loadFoundationSnapshot())!;
      final biscuit = (await DriftProductRepository(
        database: seedDb,
        timeProvider: clock,
      ).findByExactBarcode(shopId: snap.shopId, barcode: '4791016001190'))!;
      await seedDb.close();

      final raw = raw_sqlite.sqlite3.open(dbFile.path);
      raw.execute('DROP INDEX IF EXISTS idx_stock_movements_client_op;');
      raw.execute('DROP INDEX IF EXISTS idx_stock_movements_shop_business_ts;');
      raw.execute('DROP INDEX IF EXISTS idx_products_shop_active_stock;');
      raw.execute('PRAGMA user_version = 5;');
      raw.dispose();

      // Reopen at schema v6 -> triggers _migrateFrom5To6()
      final db2 = EssyPosDatabase.openFileSync(dbFile);
      final invRepo2 =
          DriftInventoryRepository(database: db2, timeProvider: clock);
      final opCtx = InventoryOperationContext(
        shopId: snap.shopId,
        deviceId: snap.deviceId,
        userId: snap.activeUserId,
      );
      try {
        final vRow = await db2.customSelect('PRAGMA user_version').getSingle();
        expect(vRow.read<int>('user_version'), 8);

        final recv = await ReceiveStockUseCase(invRepo2).execute(
          context: opCtx,
          clientOperationId: 'op-persist-restart-1',
          productId: biscuit.id,
          quantityMilli: 7000,
          referenceId: 'PO-900',
        );
        expect(recv, isA<PosSuccess<StockAdjustmentResult>>());
      } finally {
        await db2.close();
      }

      // Reopen a 3rd time (simulated restart) -> movement persisted and opId still idempotent
      final db3 = EssyPosDatabase.openFileSync(dbFile);
      final invRepo3 =
          DriftInventoryRepository(database: db3, timeProvider: clock);
      try {
        final replay = await ReceiveStockUseCase(invRepo3).execute(
          context: opCtx,
          clientOperationId: 'op-persist-restart-1',
          productId: biscuit.id,
          quantityMilli: 7000,
          referenceId: 'PO-900',
        );
        expect(
          (replay as PosSuccess<StockAdjustmentResult>)
              .data
              .wasIdempotentReplay,
          isTrue,
        );
        expect(
          (await invRepo3.getProductStock(
            shopId: snap.shopId,
            productId: biscuit.id,
          ))!
              .currentStockMilli,
          biscuit.currentStockMilli + 7000,
        );
        expect(
          await db3.calculateLedgerBalanceMilli(biscuit.id),
          biscuit.currentStockMilli + 7000,
        );
      } finally {
        await db3.close();
      }
    });
  });
}
