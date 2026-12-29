import 'dart:io';

import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('Persistent Cart Repository — Core Rules, Integrity & Concurrency', () {
    late EssyPosDatabase db;
    late FixedTimeProvider clock;
    late DatabaseInitializer initializer;
    late DriftProductRepository productRepo;
    late DriftCartRepository cartRepo;
    late ShopFoundationSnapshot shopCtx;
    late CartScope scope;

    setUp(() async {
      db = EssyPosDatabase.inMemory();
      clock = FixedTimeProvider(1766721600000);
      initializer = DatabaseInitializer(database: db, timeProvider: clock);
      productRepo = DriftProductRepository(database: db, timeProvider: clock);
      cartRepo = DriftCartRepository(database: db, timeProvider: clock);
      await initializer.ensureInitialized();
      shopCtx = (await db.loadFoundationSnapshot())!;
      scope = CartScope(
        shopId: shopCtx.shopId,
        cashierId: shopCtx.activeUserId,
        deviceId: shopCtx.deviceId,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
        'adds products, prevents duplicates, increases/decreases, sets exact fractional qty, and removes/clears',
        () async {
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190', // Munchee Cream Cracker: Rs. 170.00 (PACK)
      ))!;
      final dhal = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '8901001000028', // Red Dhal: Rs. 310.00 (KG)
      ))!;

      // 1. Add biscuit twice -> single row with qty 2 (no duplicate cart entries)
      await cartRepo.addProduct(scope: scope, productId: biscuit.id);
      final addRes =
          await cartRepo.addProduct(scope: scope, productId: biscuit.id);
      expect(addRes, isA<PosSuccess<CartSummary>>());
      var cart = (addRes as PosSuccess<CartSummary>).data;
      expect(cart.itemCount, 1);
      expect(cart.items.single.quantityMilli, 2000);
      expect(cart.subtotalCents, 34000); // 2 * Rs. 170.00

      // 2. Increase biscuit by 1 -> qty 3
      cart = (await cartRepo.increaseQuantity(
        scope: scope,
        productId: biscuit.id,
      ) as PosSuccess<CartSummary>)
          .data;
      expect(cart.items.single.quantityMilli, 3000);
      expect(cart.subtotalCents, 51000);

      // 3. Add fractional dhal (0.75 kg * Rs. 310.00 = Rs. 232.50)
      cart = (await cartRepo.addProduct(
        scope: scope,
        productId: dhal.id,
        quantityMilli: 750,
      ) as PosSuccess<CartSummary>)
          .data;
      expect(cart.itemCount, 2);
      expect(cart.totalQuantityMilli, 3750);
      expect(cart.subtotalCents, 51000 + 23250);

      // 4. Set exact fractional quantity on dhal: 0.333 kg * Rs. 310.00 = 103.23 (103,230 / 1000)
      cart = (await cartRepo.setExactQuantity(
        scope: scope,
        productId: dhal.id,
        quantityMilli: 333,
      ) as PosSuccess<CartSummary>)
          .data;
      expect(cart.items.last.lineTotalCents, 10323);
      expect(cart.subtotalCents, 51000 + 10323);

      // 5. Decrease biscuit down to 0 removes it cleanly
      await cartRepo.decreaseQuantity(scope: scope, productId: biscuit.id);
      await cartRepo.decreaseQuantity(scope: scope, productId: biscuit.id);
      cart = (await cartRepo.decreaseQuantity(
        scope: scope,
        productId: biscuit.id,
      ) as PosSuccess<CartSummary>)
          .data;
      expect(cart.itemCount, 1);
      expect(cart.items.single.productId, dhal.id);

      // 6. Remove item & clear cart
      cart = (await cartRepo.removeItem(
        scope: scope,
        productId: dhal.id,
      ) as PosSuccess<CartSummary>)
          .data;
      expect(cart.isEmpty, isTrue);

      await cartRepo.addProduct(scope: scope, productId: biscuit.id);
      cart = (await cartRepo.clearCart(scope) as PosSuccess<CartSummary>).data;
      expect(cart.isEmpty, isTrue);
    });

    test(
        'prevents invalid, zero, negative, non-decimal-unit fractional, and overflow quantities',
        () async {
      final egg = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '8901001000042', // Farm Fresh Egg (PCS - whole numbers only)
      ))!;

      // Zero & negative rejected
      expect(
        (await cartRepo.addProduct(
          scope: scope,
          productId: egg.id,
          quantityMilli: 0,
        ) as PosError<CartSummary>)
            .code,
        'quantityMustBePositive',
      );
      expect(
        (await cartRepo.addProduct(
          scope: scope,
          productId: egg.id,
          quantityMilli: -1000,
        ) as PosError<CartSummary>)
            .code,
        'quantityMustBePositive',
      );

      // Fractional quantity rejected for PCS unit
      expect(
        (await cartRepo.addProduct(
          scope: scope,
          productId: egg.id,
          quantityMilli: 500,
        ) as PosError<CartSummary>)
            .code,
        'decimalNotAllowedForUnit',
      );

      // Exceeding maxQuantityMilli rejected
      expect(
        (await cartRepo.addProduct(
          scope: scope,
          productId: egg.id,
          quantityMilli: CartValidator.maxQuantityMilli + 1000,
        ) as PosError<CartSummary>)
            .code,
        'quantityExceedsLimit',
      );

      // Extreme price * quantity 64-bit integer overflow rejected & rolled back cleanly
      const hugePrice = 92233720368547700; // Near maxInt64 / 100
      final hugeProd1 = (await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Gold Bullion Item 1',
          sellingPriceCents: hugePrice,
          openingStockMilli: 10000,
          minStockMilli: 0,
          unitType: UnitType.PCS,
        ),
      ) as PosSuccess<ProductModel>)
          .data;

      // Single line total overflow: hugePrice * 200 units > maxInt64
      final lineOverflow = await cartRepo.addProduct(
        scope: scope,
        productId: hugeProd1.id,
        quantityMilli: 200000,
      );
      expect(lineOverflow, isA<PosError<CartSummary>>());
      expect((lineOverflow as PosError<CartSummary>).code, 'numericOverflow');
      expect((await cartRepo.getCart(scope)).isEmpty, isTrue);

      // Multi-item subtotal overflow rollback: add 1 unit of 60% maxInt64, then add 2nd item of 60% maxInt64
      const sixtyPercentMax = 5500000000000000000;
      final pA = (await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Huge A',
          sellingPriceCents: sixtyPercentMax,
          openingStockMilli: 5000,
          minStockMilli: 0,
          unitType: UnitType.PCS,
        ),
      ) as PosSuccess<ProductModel>)
          .data;
      final pB = (await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Huge B',
          sellingPriceCents: sixtyPercentMax,
          openingStockMilli: 5000,
          minStockMilli: 0,
          unitType: UnitType.PCS,
        ),
      ) as PosSuccess<ProductModel>)
          .data;

      final firstOk = await cartRepo.addProduct(scope: scope, productId: pA.id);
      expect(firstOk, isA<PosSuccess<CartSummary>>());

      final subtotalOverflow =
          await cartRepo.addProduct(scope: scope, productId: pB.id);
      expect(subtotalOverflow, isA<PosError<CartSummary>>());
      expect(
        (subtotalOverflow as PosError<CartSummary>).code,
        'numericOverflow',
      );
      // Transaction rolled back: pA remains intact, pB was NOT persisted!
      final afterRollback = await cartRepo.getCart(scope);
      expect(afterRollback.itemCount, 1);
      expect(afterRollback.items.single.productId, pA.id);
    });

    test(
        'preserves deactivated product in cart as unavailable, blocks checkout, and allows removal',
        () async {
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;

      await cartRepo.addProduct(
        scope: scope,
        productId: biscuit.id,
        quantityMilli: 2000,
      );

      // Owner deactivates the product while it is already in the cashier's cart
      await productRepo.setProductActiveStatus(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        productId: biscuit.id,
        isActive: false,
      );

      // Cart MUST preserve the item, mark it unavailable, and block checkout
      final cart = await cartRepo.getCart(scope);
      expect(cart.itemCount, 1);
      expect(cart.hasUnavailableItems, isTrue);
      expect(cart.isReadyForCheckout, isFalse);
      expect(
        cart.items.single.availability,
        CartItemAvailability.productInactive,
      );

      // Cannot increase quantity on an unavailable item
      final incRes = await cartRepo.increaseQuantity(
        scope: scope,
        productId: biscuit.id,
      );
      expect((incRes as PosError<CartSummary>).code, 'productInactive');

      // Cashier can explicitly remove the unavailable item
      final removed = (await cartRepo.removeItem(
        scope: scope,
        productId: biscuit.id,
      ) as PosSuccess<CartSummary>)
          .data;
      expect(removed.isEmpty, isTrue);
    });

    test(
        'detects catalog price changes without silently altering total until cashier confirms',
        () async {
      final milk = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791045001123', // Anchor Milk: Rs. 1,050.00
      ))!;

      await cartRepo.addProduct(
        scope: scope,
        productId: milk.id,
        quantityMilli: 2000,
      );

      // Catalog price changes from Rs. 1,050.00 to Rs. 1,120.00
      await productRepo.updateProduct(
        UpdateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          productId: milk.id,
          name: milk.name,
          barcode: milk.barcode,
          categoryId: milk.categoryId,
          sellingPriceCents: 112000,
          costPriceCents: milk.costPriceCents,
          minStockMilli: milk.minStockMilli,
          unitType: milk.unitType,
        ),
      );

      // Cart detects price change, preserves old snapshot total, and blocks checkout
      final beforeConfirm = await cartRepo.getCart(scope);
      expect(beforeConfirm.hasPendingPriceChanges, isTrue);
      expect(beforeConfirm.isReadyForCheckout, isFalse);
      final item = beforeConfirm.items.single;
      expect(item.snapshotUnitPriceCents, 105000);
      expect(item.currentUnitPriceCents, 112000);
      expect(beforeConfirm.subtotalCents, 210000); // Still 2 * 1,050.00!

      // Increasing quantity must NOT silently apply the new price either
      final incWhileChanged = (await cartRepo.increaseQuantity(
        scope: scope,
        productId: milk.id,
      ) as PosSuccess<CartSummary>)
          .data;
      expect(incWhileChanged.hasPendingPriceChanges, isTrue);
      expect(incWhileChanged.subtotalCents, 315000); // 3 * 1,050.00

      // Cashier explicitly confirms the new price -> total updates deterministically
      final afterConfirm = (await cartRepo.confirmPriceChange(
        scope: scope,
        productId: milk.id,
      ) as PosSuccess<CartSummary>)
          .data;
      expect(afterConfirm.hasPendingPriceChanges, isFalse);
      expect(afterConfirm.isReadyForCheckout, isTrue);
      expect(afterConfirm.items.single.snapshotUnitPriceCents, 112000);
      expect(afterConfirm.subtotalCents, 336000); // 3 * 1,120.00
    });

    test('enforces strict shop, cashier, and device cart isolation', () async {
      final users = await db.select(db.users).get();
      final cashier2 = users.firstWhere((u) => u.phoneOrUsername == 'cashier1');
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;

      final ownerScope = scope;
      final cashier2Scope = CartScope(
        shopId: shopCtx.shopId,
        cashierId: cashier2.id,
        deviceId: shopCtx.deviceId,
      );

      // Both Owner and Cashier 2 add the SAME product in the SAME shop without collision
      await cartRepo.addProduct(
        scope: ownerScope,
        productId: biscuit.id,
        quantityMilli: 2000,
      );
      await cartRepo.addProduct(
        scope: cashier2Scope,
        productId: biscuit.id,
        quantityMilli: 5000,
      );

      expect((await cartRepo.getCart(ownerScope)).items.single.quantityMilli,
          2000);
      expect((await cartRepo.getCart(cashier2Scope)).items.single.quantityMilli,
          5000);

      // Clearing Owner's cart does not affect Cashier 2's cart
      await cartRepo.clearCart(ownerScope);
      expect((await cartRepo.getCart(ownerScope)).isEmpty, isTrue);
      expect((await cartRepo.getCart(cashier2Scope)).items.single.quantityMilli,
          5000);

      // Second shop isolation
      const shopBId = 'shop-b-cart-iso';
      final now = clock.nowEpochMs();
      await db.into(db.shops).insert(
            ShopsCompanion.insert(
              id: shopBId,
              name: 'Shop B',
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      final shopBScope = CartScope(
        shopId: shopBId,
        cashierId: cashier2.id,
        deviceId: 'dev-b',
      );
      // Shop B cannot add Shop A's product
      final crossShopAdd = await cartRepo.addProduct(
        scope: shopBScope,
        productId: biscuit.id,
      );
      expect((crossShopAdd as PosError<CartSummary>).code, 'productNotFound');
    });

    test(
        'handles 10 concurrent cart modifications deterministically with zero lost updates',
        () async {
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;

      final results = await Future.wait(
        List<Future<PosResult<CartSummary>>>.generate(
          10,
          (_) => cartRepo.addProduct(
            scope: scope,
            productId: biscuit.id,
            quantityMilli: 1000,
          ),
        ),
      );

      for (final res in results) {
        expect(res, isA<PosSuccess<CartSummary>>());
      }

      final finalCart = await cartRepo.getCart(scope);
      expect(finalCart.itemCount, 1);
      expect(finalCart.items.single.quantityMilli, 10000);
      expect(finalCart.subtotalCents, 170000); // 10 * Rs. 170.00
    });
  });

  group(
      'Persistent Cart — File Reconnection, Simulated Restart & v3 -> v4 Migration',
      () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('essy_pos_cart_persist_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
        'persists cart across cold database reconnection and simulated Riverpod app restart',
        () async {
      final dbFile = File(p.join(tempDir.path, 'cart_restart.db'));
      final clock = FixedTimeProvider(1766721600000);

      // Session 1: initialize shop, add 2 products to cart via Riverpod container, then close
      final db1 = EssyPosDatabase.openFileSync(dbFile);
      final container1 = ProviderContainer(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(db1),
          seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
          timeProvider.overrideWithValue(clock),
        ],
      );
      final snapshot1 =
          (await container1.read(shopFoundationBootstrapProvider.future))!;
      await container1
          .read(authSessionControllerProvider.notifier)
          .initializeSession(
            shopId: snapshot1.shopId,
            deviceId: snapshot1.deviceId,
          );
      final prodRepo1 =
          DriftProductRepository(database: db1, timeProvider: clock);
      final biscuit = (await prodRepo1.findByExactBarcode(
        shopId: snapshot1.shopId,
        barcode: '4791016001190',
      ))!;
      final dhal = (await prodRepo1.findByExactBarcode(
        shopId: snapshot1.shopId,
        barcode: '8901001000028',
      ))!;

      await container1.read(cartControllerProvider).addProduct(
            biscuit.id,
            quantityMilli: 3000,
          );
      await container1.read(cartControllerProvider).addProduct(
            dhal.id,
            quantityMilli: 500,
          );

      container1.dispose();
      await db1.close();

      // Session 2 (simulated force-stop & cold restart): new DB + new ProviderContainer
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
        final restoredCart = await container2.read(activeCartProvider.future);
        expect(restoredCart.itemCount, 2);
        expect(restoredCart.totalQuantityMilli, 3500);
        // 3 * 170.00 (510.00) + 0.5 * 310.00 (155.00) = Rs. 665.00
        expect(restoredCart.subtotalCents, 66500);
      } finally {
        container2.dispose();
        await db2.close();
      }
    });

    test(
        'migrates v3 cart_draft_items non-destructively to v4 and backfills unit_price_cents_snapshot',
        () async {
      final dbFile = File(p.join(tempDir.path, 'v3_to_v4_cart.db'));

      final raw = raw_sqlite.sqlite3.open(dbFile.path);
      raw.execute('''
        CREATE TABLE shops (
          id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, address TEXT, phone TEXT,
          currency_code TEXT NOT NULL, timezone_id TEXT NOT NULL, next_sale_sequence INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL, updated_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE products (
          id TEXT NOT NULL PRIMARY KEY, shop_id TEXT NOT NULL, category_id TEXT,
          name TEXT NOT NULL, name_search_key TEXT NOT NULL, sku TEXT, barcode TEXT,
          selling_price_cents INTEGER NOT NULL, cost_price_cents INTEGER,
          current_stock_milli INTEGER NOT NULL, min_stock_milli INTEGER NOT NULL,
          unit_type TEXT NOT NULL, sales_count INTEGER NOT NULL,
          last_sold_at_epoch_ms INTEGER, is_active INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL, updated_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE cart_draft_items (
          shop_id TEXT NOT NULL,
          product_id TEXT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
          quantity_milli INTEGER NOT NULL,
          added_order INTEGER NOT NULL,
          updated_at_epoch_ms INTEGER NOT NULL,
          PRIMARY KEY (shop_id, product_id)
        );
        INSERT INTO shops VALUES ('s1', 'V3 Shop', NULL, NULL, 'LKR', 'Asia/Colombo', 1, 1700000000000, 1700000000000);
        INSERT INTO products VALUES ('p1', 's1', NULL, 'V3 Tea', 'v3 tea', 'TEA-1', '4790001', 46000, 40000, 5000, 1000, 'PACK', 0, NULL, 1, 1700000000000, 1700000000000);
        INSERT INTO cart_draft_items VALUES ('s1', 'p1', 2000, 1, 1700000000000);
        PRAGMA user_version = 3;
      ''');
      raw.dispose();

      final upgraded = EssyPosDatabase.openFileSync(dbFile);
      try {
        final vRow =
            await upgraded.customSelect('PRAGMA user_version').getSingle();
        expect(vRow.read<int>('user_version'), 8);

        final cartRepo = DriftCartRepository(
          database: upgraded,
          timeProvider: FixedTimeProvider(1766721600000),
        );
        final migratedCart = await cartRepo.getCart(
          const CartScope(shopId: 's1', cashierId: '', deviceId: ''),
        );
        expect(migratedCart.itemCount, 1);
        expect(migratedCart.items.single.snapshotUnitPriceCents, 46000);
        expect(migratedCart.subtotalCents, 92000);
      } finally {
        await upgraded.close();
      }
    });
  });
}
