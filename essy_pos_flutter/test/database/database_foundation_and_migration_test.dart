import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/credential_hasher.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('EssyPosDatabase Drift v2 schema, constraints, and initialization', () {
    late EssyPosDatabase db;
    late FixedTimeProvider clock;
    late DatabaseInitializer initializer;

    setUp(() {
      db = EssyPosDatabase.inMemory();
      clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 4, 0, 0).millisecondsSinceEpoch,
      );
      initializer = DatabaseInitializer(
        database: db,
        timeProvider: clock,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('creates all 18 v7 tables and all named SQLite indexes', () async {
      // Trigger database open & schema creation
      await db.getPrimaryShop();

      final tableRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%' ORDER BY name",
          )
          .get();
      final actualTables = tableRows.map((r) => r.read<String>('name')).toSet();

      expect(actualTables.length, 18);
      expect(
        actualTables,
        containsAll(EssyPosDatabase.expectedTableNamesV7),
      );

      final indexRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name NOT LIKE 'sqlite_autoindex_%'",
          )
          .get();
      final actualIndexes =
          indexRows.map((r) => r.read<String>('name')).toSet();

      const expectedIndexes = <String>[
        'index_users_phone_or_username',
        'index_shop_members_shop_id_user_id',
        'index_shop_members_user_id',
        'index_shop_members_shop_id_role',
        'index_devices_shop_id',
        'index_categories_shop_id_name',
        'index_categories_shop_id_is_active_sort_order',
        'idx_products_shop_active_name',
        'idx_products_shop_barcode',
        'idx_products_shop_sku',
        'idx_products_shop_category',
        'idx_products_shop_frequent',
        'idx_products_shop_active_stock',
        'index_products_category_id',
        'index_customers_shop_id_name',
        'index_customers_shop_id_phone',
        'idx_sales_client_tx',
        'idx_sales_shop_date',
        'idx_sales_shop_cashier',
        'idx_sales_sync_status',
        'index_sales_device_id',
        'index_sales_cashier_id',
        'index_sales_customer_id',
        'index_sale_items_sale_id',
        'index_sale_items_product_id',
        'index_sale_refunds_original_sale_id',
        'index_sale_refunds_shop_id_created_at_epoch_ms',
        'index_sale_refunds_device_id',
        'index_sale_refunds_cashier_id',
        'index_sale_refund_items_refund_id',
        'index_sale_refund_items_original_sale_item_id',
        'index_sale_refund_items_product_id',
        'index_payments_sale_id',
        'index_payments_shop_id_created_at_epoch_ms',
        'index_stock_movements_shop_id_product_id_created_at_epoch_ms',
        'index_stock_movements_product_id',
        'index_stock_movements_device_id',
        'index_stock_movements_user_id',
        'index_stock_movements_reference_id',
        'index_stock_movements_sync_status',
        'idx_stock_movements_client_op',
        'idx_stock_movements_shop_business_ts',
        'idx_sync_events_status_created',
        'index_sync_events_shop_id',
        'index_cart_draft_items_product_id',
        'idx_cart_draft_scope_order',
        'idx_checkout_sessions_client_tx',
        'idx_auth_sessions_shop_user',
      ];

      expect(actualIndexes, containsAll(expectedIndexes));
    });

    test(
        'seeds starter Sri Lankan shop idempotently and verifies stock ledger balance parity',
        () async {
      // Concurrent initialization calls must serialize and seed exactly one shop.
      final results = await Future.wait<String>([
        initializer.ensureInitialized(),
        initializer.ensureInitialized(),
        initializer.ensureInitialized(),
      ]);
      expect(results.toSet().length, 1);

      final allShops = await db.select(db.shops).get();
      expect(allShops.length, 1);
      final shop = allShops.single;
      expect(shop.name, 'Sampath Grocery & Stores');
      expect(shop.currencyCode, 'LKR');
      expect(shop.timezoneId, 'Asia/Colombo');
      expect(shop.nextSaleSequence, 1);

      final device = await db.getPrimaryDeviceForShop(shop.id);
      expect(device, isNotNull);
      expect(device!.deviceCode, 'C1');

      final members = await db.select(db.shopMembers).get();
      expect(members.length, 2);
      expect(
        members.map((m) => m.role).toSet(),
        {UserRole.OWNER, UserRole.CASHIER},
      );

      final users = await db.select(db.users).get();
      final owner = users.firstWhere((u) => u.phoneOrUsername == 'owner');
      final cashier = users.firstWhere((u) => u.phoneOrUsername == 'cashier1');
      expect(CredentialHasher.verifySecret('1234', owner.pinHash), isTrue);
      expect(CredentialHasher.verifySecret('0000', cashier.pinHash), isTrue);

      final categories = await db.select(db.categories).get();
      expect(categories.length, 6);

      final products = await db.select(db.products).get();
      expect(products.length, 55);

      for (final product in products) {
        final ledgerSum = await db.calculateLedgerBalanceMilli(product.id);
        expect(
          ledgerSum,
          product.currentStockMilli,
          reason: 'Opening stock mismatch for ${product.name}',
        );
      }

      final snapshot = await db.loadFoundationSnapshot();
      expect(snapshot, isNotNull);
      expect(snapshot!.activeProductCount, 55);
      expect(snapshot.categoryCount, 6);
      expect(snapshot.stockMovementCount, 55);
      expect(snapshot.cashierCount, 2);
    });

    test(
        'enforces foreign keys (RESTRICT, CASCADE, SET NULL) and unique constraints',
        () async {
      final shopId = await initializer.ensureInitialized();
      final now = clock.nowEpochMs();

      final fkRow = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fkRow.read<int>('foreign_keys'), 1);

      // 1. Unique barcode within shop rejected
      final existingMilk = await db.findProductByBarcode(
        shopId: shopId,
        barcode: '4791045001123',
      );
      expect(existingMilk, isNotNull);

      await expectLater(
        db.into(db.products).insert(
              ProductsCompanion.insert(
                id: 'dup-prod-1',
                shopId: shopId,
                name: 'Duplicate Milk',
                nameSearchKey: 'duplicate milk',
                barcode: const Value('4791045001123'),
                sellingPriceCents: 99000,
                currentStockMilli: 5000,
                minStockMilli: 1000,
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            ),
        throwsA(anything),
      );

      // 2. Foreign key violation: nonexistent shop_id rejected
      await expectLater(
        db.into(db.products).insert(
              ProductsCompanion.insert(
                id: 'orphan-prod-1',
                shopId: 'non-existent-shop-uuid',
                name: 'Orphan Item',
                nameSearchKey: 'orphan item',
                sellingPriceCents: 10000,
                currentStockMilli: 1000,
                minStockMilli: 0,
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            ),
        throwsA(anything),
      );

      // 3. ON DELETE RESTRICT prevents deleting a product referenced by stock_movements
      await expectLater(
        (db.delete(db.products)..where((t) => t.id.equals(existingMilk!.id)))
            .go(),
        throwsA(anything),
      );

      // 4. ON DELETE SET NULL on categories preserves products with category_id = null
      final categoryId = existingMilk!.categoryId!;
      await (db.delete(db.categories)..where((t) => t.id.equals(categoryId)))
          .go();
      final milkAfterCatDelete = await db.findProductByBarcode(
        shopId: shopId,
        barcode: '4791045001123',
      );
      expect(milkAfterCatDelete, isNotNull);
      expect(milkAfterCatDelete!.categoryId, isNull);

      // 5. ON DELETE CASCADE on cart_draft_items when an unreferenced draft product is removed
      await db.into(db.products).insert(
            ProductsCompanion.insert(
              id: 'temp-prod-cascade',
              shopId: shopId,
              name: 'Temp Item',
              nameSearchKey: 'temp item',
              sellingPriceCents: 5000,
              currentStockMilli: 0,
              minStockMilli: 0,
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.cartDraftItems).insert(
            CartDraftItemsCompanion.insert(
              shopId: shopId,
              productId: 'temp-prod-cascade',
              quantityMilli: 2000,
              addedOrder: 1,
              updatedAtEpochMs: now,
            ),
          );
      await (db.delete(db.products)
            ..where((t) => t.id.equals('temp-prod-cascade')))
          .go();
      final remainingDrafts = await db.select(db.cartDraftItems).get();
      expect(remainingDrafts, isEmpty);
    });

    test('rolls back multi-table transaction atomically when an error occurs',
        () async {
      final shopId = await initializer.ensureInitialized();
      final device = (await db.getPrimaryDeviceForShop(shopId))!;
      final owner = (await db.select(db.users).get())
          .firstWhere((u) => u.phoneOrUsername == 'owner');
      final now = clock.nowEpochMs();

      await expectLater(
        db.transaction(() async {
          await db.into(db.sales).insert(
                SalesCompanion.insert(
                  id: 'tx-rollback-sale',
                  shopId: shopId,
                  deviceId: device.id,
                  cashierId: owner.id,
                  saleNumber: 'C1-20261226-0001',
                  clientTransactionId: 'client-tx-rollback-1',
                  subtotalCents: 17000,
                  discountCents: 0,
                  totalCents: 17000,
                  amountPaidCents: 20000,
                  changeGivenCents: 3000,
                  createdAtEpochMs: now,
                ),
              );
          throw StateError('Simulated power/validation failure before commit');
        }),
        throwsStateError,
      );

      final salesAfterRollback = await db.select(db.sales).get();
      expect(salesAfterRollback, isEmpty);
    });
  });

  group('File-backed persistence reopen and v1 -> v2 schema migration', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('essy_pos_phase1_db_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
        'persists shop, catalog, and cart draft across cold database close and reopen',
        () async {
      final dbFile = File(p.join(tempDir.path, 'essy_pos_reopen.db'));
      final clock = FixedTimeProvider(1766721600000);

      final db1 = EssyPosDatabase.openFileSync(dbFile);
      final init1 = DatabaseInitializer(database: db1, timeProvider: clock);
      final shopId = await init1.ensureInitialized();

      final biscuit = await db1.findProductByBarcode(
        shopId: shopId,
        barcode: '4791016001190',
      );
      expect(biscuit, isNotNull);

      await db1.into(db1.cartDraftItems).insert(
            CartDraftItemsCompanion.insert(
              shopId: shopId,
              productId: biscuit!.id,
              quantityMilli: 3000,
              addedOrder: 1,
              updatedAtEpochMs: clock.nowEpochMs(),
            ),
          );
      await db1.close();

      // Reopen cold database connection on same file
      final db2 = EssyPosDatabase.openFileSync(dbFile);
      try {
        final reopenedShop = await db2.getPrimaryShop();
        expect(reopenedShop, isNotNull);
        expect(reopenedShop!.id, shopId);

        final drafts = await db2.select(db2.cartDraftItems).get();
        expect(drafts.length, 1);
        expect(drafts.single.productId, biscuit.id);
        expect(drafts.single.quantityMilli, 3000);
      } finally {
        await db2.close();
      }
    });

    test(
        'migrates 14-table Room v1 database to 16-table Drift v2 without losing data',
        () async {
      final dbFile = File(p.join(tempDir.path, 'essy_pos_v1_to_v2.db'));

      // 1. Build an authentic 14-table v1 SQLite database (PRAGMA user_version = 1)
      // WITHOUT sale_refunds or sale_refund_items, populated with historical records.
      final rawDb = raw_sqlite.sqlite3.open(dbFile.path);
      rawDb.execute('PRAGMA foreign_keys = ON;');
      rawDb.execute('''
        CREATE TABLE shops (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          address TEXT,
          phone TEXT,
          currency_code TEXT NOT NULL,
          timezone_id TEXT NOT NULL,
          next_sale_sequence INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL,
          updated_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE users (
          id TEXT NOT NULL PRIMARY KEY,
          full_name TEXT NOT NULL,
          phone_or_username TEXT NOT NULL,
          pin_hash TEXT NOT NULL,
          password_hash TEXT,
          is_active INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE shop_members (
          id TEXT NOT NULL PRIMARY KEY,
          shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
          user_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
          role TEXT NOT NULL,
          is_active INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE devices (
          id TEXT NOT NULL PRIMARY KEY,
          shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
          device_name TEXT NOT NULL,
          device_code TEXT NOT NULL,
          last_synced_at_epoch_ms INTEGER,
          registered_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE categories (
          id TEXT NOT NULL PRIMARY KEY,
          shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
          name TEXT NOT NULL,
          sort_order INTEGER NOT NULL,
          is_active INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL,
          updated_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE products (
          id TEXT NOT NULL PRIMARY KEY,
          shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
          category_id TEXT REFERENCES categories(id) ON DELETE SET NULL,
          name TEXT NOT NULL,
          name_search_key TEXT NOT NULL,
          barcode TEXT,
          selling_price_cents INTEGER NOT NULL,
          cost_price_cents INTEGER,
          current_stock_milli INTEGER NOT NULL,
          min_stock_milli INTEGER NOT NULL,
          unit_type TEXT NOT NULL,
          sales_count INTEGER NOT NULL,
          last_sold_at_epoch_ms INTEGER,
          is_active INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL,
          updated_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE customers (
          id TEXT NOT NULL PRIMARY KEY,
          shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
          name TEXT NOT NULL,
          phone TEXT,
          notes TEXT,
          is_active INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL,
          updated_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE sales (
          id TEXT NOT NULL PRIMARY KEY,
          shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE RESTRICT,
          device_id TEXT NOT NULL REFERENCES devices(id) ON DELETE RESTRICT,
          cashier_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
          customer_id TEXT REFERENCES customers(id) ON DELETE SET NULL,
          sale_number TEXT NOT NULL,
          client_transaction_id TEXT NOT NULL,
          status TEXT NOT NULL,
          subtotal_cents INTEGER NOT NULL,
          discount_cents INTEGER NOT NULL,
          total_cents INTEGER NOT NULL,
          amount_paid_cents INTEGER NOT NULL,
          change_given_cents INTEGER NOT NULL,
          payment_method TEXT NOT NULL,
          sync_status TEXT NOT NULL,
          reversal_of_sale_id TEXT,
          created_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE sale_items (
          id TEXT NOT NULL PRIMARY KEY,
          sale_id TEXT NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
          product_id TEXT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
          product_name_snapshot TEXT NOT NULL,
          unit_type_snapshot TEXT NOT NULL,
          unit_price_cents_snapshot INTEGER NOT NULL,
          unit_cost_cents_snapshot INTEGER,
          quantity_milli INTEGER NOT NULL,
          line_discount_cents INTEGER NOT NULL,
          line_total_cents INTEGER NOT NULL
        );
        CREATE TABLE payments (
          id TEXT NOT NULL PRIMARY KEY,
          sale_id TEXT NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
          shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE RESTRICT,
          method TEXT NOT NULL,
          amount_tendered_cents INTEGER NOT NULL,
          change_given_cents INTEGER NOT NULL,
          net_amount_cents INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE stock_movements (
          id TEXT NOT NULL PRIMARY KEY,
          shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE RESTRICT,
          product_id TEXT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
          device_id TEXT NOT NULL REFERENCES devices(id) ON DELETE RESTRICT,
          user_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
          movement_type TEXT NOT NULL,
          quantity_delta_milli INTEGER NOT NULL,
          balance_after_milli INTEGER NOT NULL,
          reference_id TEXT,
          note TEXT,
          sync_status TEXT NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE sync_events (
          event_id TEXT NOT NULL PRIMARY KEY,
          shop_id TEXT NOT NULL,
          device_id TEXT NOT NULL,
          entity_type TEXT NOT NULL,
          entity_id TEXT NOT NULL,
          operation TEXT NOT NULL,
          payload_json TEXT NOT NULL,
          sync_status TEXT NOT NULL,
          retry_count INTEGER NOT NULL,
          last_error TEXT,
          created_at_epoch_ms INTEGER NOT NULL,
          updated_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE device_sync_cursors (
          shop_id TEXT NOT NULL,
          stream_name TEXT NOT NULL,
          server_cursor TEXT NOT NULL,
          updated_at_epoch_ms INTEGER NOT NULL,
          PRIMARY KEY (shop_id, stream_name)
        );
        CREATE TABLE cart_draft_items (
          shop_id TEXT NOT NULL,
          product_id TEXT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
          quantity_milli INTEGER NOT NULL,
          added_order INTEGER NOT NULL,
          updated_at_epoch_ms INTEGER NOT NULL,
          PRIMARY KEY (shop_id, product_id)
        );
      ''');

      rawDb.execute('''
        INSERT INTO shops VALUES ('shop-v1', 'Kade V1 Legacy', 'Colombo', '0710000000', 'LKR', 'Asia/Colombo', 2, 1700000000000, 1700000000000);
        INSERT INTO devices VALUES ('dev-v1', 'shop-v1', 'Phone 1', 'C1', NULL, 1700000000000);
        INSERT INTO users VALUES ('usr-v1', 'Owner V1', 'owner', '32000:AAECAwQFBgcICQoLDA0ODw:U4nzTjtx2L3r_FdAbiSFHT8JzmUrtPs4fPmDMMYhW3s', NULL, 1, 1700000000000);
        INSERT INTO products VALUES ('prd-v1', 'shop-v1', NULL, 'Samba Rice', 'samba rice', '4792001001054', 125000, 114000, 10000, 2000, 'PACK', 1, 1700000000000, 1, 1700000000000, 1700000000000);
        INSERT INTO sales VALUES ('sale-v1', 'shop-v1', 'dev-v1', 'usr-v1', NULL, 'C1-20261225-0001', 'tx-v1-1', 'COMPLETED', 125000, 0, 125000, 150000, 25000, 'CASH', 'PENDING', NULL, 1700000000000);
        INSERT INTO sale_items VALUES ('item-v1', 'sale-v1', 'prd-v1', 'Samba Rice', 'PACK', 125000, 114000, 1000, 0, 125000);
        PRAGMA user_version = 1;
      ''');
      rawDb.dispose();

      // 2. Open with Drift EssyPosDatabase (schemaVersion = 2) -> triggers from1To2 upgrade
      final upgradedDb = EssyPosDatabase.openFileSync(dbFile);
      try {
        final shop = await upgradedDb.getPrimaryShop();
        expect(shop, isNotNull);
        expect(shop!.name, 'Kade V1 Legacy');

        final versionRow =
            await upgradedDb.customSelect('PRAGMA user_version').getSingle();
        expect(versionRow.read<int>('user_version'), 8);

        final preservedSales = await upgradedDb.select(upgradedDb.sales).get();
        expect(preservedSales.length, 1);
        expect(preservedSales.single.saleNumber, 'C1-20261225-0001');
        expect(preservedSales.single.totalCents, 125000);

        // 3. Insert a v2 refund record referencing the migrated v1 sale & sale_item
        await upgradedDb.into(upgradedDb.saleRefunds).insert(
              SaleRefundsCompanion.insert(
                id: 'refund-v2-1',
                shopId: 'shop-v1',
                originalSaleId: 'sale-v1',
                deviceId: 'dev-v1',
                cashierId: 'usr-v1',
                refundNumber: 'RF-C1-0001',
                reason: 'Damaged packet',
                totalRefundCents: 125000,
                createdAtEpochMs: 1700000500000,
              ),
            );
        await upgradedDb.into(upgradedDb.saleRefundItems).insert(
              SaleRefundItemsCompanion.insert(
                id: 'refund-item-v2-1',
                refundId: 'refund-v2-1',
                originalSaleItemId: 'item-v1',
                productId: 'prd-v1',
                quantityRefundedMilli: 1000,
                refundAmountCents: 125000,
              ),
            );

        final refunds = await upgradedDb.select(upgradedDb.saleRefunds).get();
        expect(refunds.length, 1);
        expect(refunds.single.totalRefundCents, 125000);
      } finally {
        await upgradedDb.close();
      }
    });
  });
}
