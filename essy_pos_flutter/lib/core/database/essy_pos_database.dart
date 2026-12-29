import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/tables/pos_tables.dart';

part 'essy_pos_database.g.dart';

/// Read-only snapshot of live operational metadata for the active local shop.
class ShopFoundationSnapshot {
  const ShopFoundationSnapshot({
    required this.shopId,
    required this.shopName,
    required this.deviceId,
    required this.deviceCode,
    required this.activeUserId,
    required this.currencyCode,
    required this.timezoneId,
    required this.activeProductCount,
    required this.categoryCount,
    required this.stockMovementCount,
    required this.cashierCount,
    required this.pendingSyncCount,
  });

  final String shopId;
  final String shopName;
  final String deviceId;
  final String deviceCode;
  final String activeUserId;
  final String currencyCode;
  final String timezoneId;
  final int activeProductCount;
  final int categoryCount;
  final int stockMovementCount;
  final int cashierCount;
  final int pendingSyncCount;
}

@DriftDatabase(
  tables: [
    Shops,
    Users,
    ShopMembers,
    Devices,
    Categories,
    Products,
    Customers,
    Sales,
    SaleItems,
    SaleRefunds,
    SaleRefundItems,
    Payments,
    StockMovements,
    SyncEvents,
    DeviceSyncCursors,
    CartDraftItems,
    CheckoutSessions,
    AuthSessions,
  ],
)
class EssyPosDatabase extends _$EssyPosDatabase {
  EssyPosDatabase(
    super.e, {
    this.enableWal = true,
  });

  /// Creates an isolated in-memory database for unit/widget tests.
  factory EssyPosDatabase.inMemory() {
    return EssyPosDatabase(
      NativeDatabase.memory(),
      enableWal: false,
    );
  }

  /// Opens a file-backed SQLite database synchronously on the current isolate
  /// (useful for deterministic reopen & migration tests).
  factory EssyPosDatabase.openFileSync(File file, {bool enableWal = true}) {
    return EssyPosDatabase(
      NativeDatabase(file),
      enableWal: enableWal,
    );
  }

  static const String databaseFileName = 'essy_pos.db';

  /// Canonical ordered list of all 16 operational tables in v2.
  static const List<String> expectedTableNamesV2 = <String>[
    'shops',
    'users',
    'shop_members',
    'devices',
    'categories',
    'products',
    'customers',
    'sales',
    'sale_items',
    'sale_refunds',
    'sale_refund_items',
    'payments',
    'stock_movements',
    'sync_events',
    'device_sync_cursors',
    'cart_draft_items',
  ];

  /// Canonical ordered list of all 17 operational tables in v5.
  static const List<String> expectedTableNamesV5 = <String>[
    ...expectedTableNamesV2,
    'checkout_sessions',
  ];

  /// Canonical ordered list of all 18 operational tables in v7.
  static const List<String> expectedTableNamesV7 = <String>[
    ...expectedTableNamesV5,
    'auth_sessions',
  ];

  final bool enableWal;

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await _migrateFrom1To2();
          }
          if (from < 3) {
            await _migrateFrom2To3();
          }
          if (from < 4) {
            await _migrateFrom3To4();
          }
          if (from < 5) {
            await _migrateFrom4To5();
          }
          if (from < 6) {
            await _migrateFrom5To6();
          }
          if (from < 7) {
            await _migrateFrom6To7();
          }
          if (from < 8) {
            await _migrateFrom7To8();
          }
        },
        beforeOpen: (OpeningDetails details) async {
          // Enforce foreign-key constraints and low-RAM SQLite cache bounds on every connection.
          await customStatement('PRAGMA foreign_keys = ON');
          if (enableWal) {
            await customSelect('PRAGMA journal_mode = WAL').get();
          }
          await customStatement('PRAGMA synchronous = NORMAL');
          await customStatement('PRAGMA temp_store = MEMORY');
          await customStatement('PRAGMA cache_size = -2000');
        },
      );

  /// Non-destructive `v1 -> v2` upgrade matching Kotlin `EssyPosDatabase.MIGRATION_1_2` verbatim.
  Future<void> _migrateFrom1To2() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS "sale_refunds" (
        "id" TEXT NOT NULL,
        "shop_id" TEXT NOT NULL REFERENCES "shops" ("id") ON DELETE RESTRICT,
        "original_sale_id" TEXT NOT NULL REFERENCES "sales" ("id") ON DELETE RESTRICT,
        "device_id" TEXT NOT NULL REFERENCES "devices" ("id") ON DELETE RESTRICT,
        "cashier_id" TEXT NOT NULL REFERENCES "users" ("id") ON DELETE RESTRICT,
        "refund_number" TEXT NOT NULL,
        "reason" TEXT NOT NULL,
        "total_refund_cents" INTEGER NOT NULL,
        "return_to_stock" INTEGER NOT NULL DEFAULT 1 CHECK ("return_to_stock" IN (0, 1)),
        "sync_status" TEXT NOT NULL DEFAULT 'PENDING',
        "created_at_epoch_ms" INTEGER NOT NULL,
        PRIMARY KEY("id")
      )
    ''');
    await customStatement(
      'CREATE INDEX IF NOT EXISTS "index_sale_refunds_original_sale_id" '
      'ON "sale_refunds" ("original_sale_id")',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS "index_sale_refunds_shop_id_created_at_epoch_ms" '
      'ON "sale_refunds" ("shop_id", "created_at_epoch_ms")',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS "index_sale_refunds_device_id" '
      'ON "sale_refunds" ("device_id")',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS "index_sale_refunds_cashier_id" '
      'ON "sale_refunds" ("cashier_id")',
    );

    await customStatement('''
      CREATE TABLE IF NOT EXISTS "sale_refund_items" (
        "id" TEXT NOT NULL,
        "refund_id" TEXT NOT NULL REFERENCES "sale_refunds" ("id") ON DELETE CASCADE,
        "original_sale_item_id" TEXT NOT NULL REFERENCES "sale_items" ("id") ON DELETE RESTRICT,
        "product_id" TEXT NOT NULL REFERENCES "products" ("id") ON DELETE RESTRICT,
        "quantity_refunded_milli" INTEGER NOT NULL,
        "refund_amount_cents" INTEGER NOT NULL,
        PRIMARY KEY("id")
      )
    ''');
    await customStatement(
      'CREATE INDEX IF NOT EXISTS "index_sale_refund_items_refund_id" '
      'ON "sale_refund_items" ("refund_id")',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS "index_sale_refund_items_original_sale_item_id" '
      'ON "sale_refund_items" ("original_sale_item_id")',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS "index_sale_refund_items_product_id" '
      'ON "sale_refund_items" ("product_id")',
    );
  }

  /// Non-destructive `v2 -> v3` upgrade adding optional shop-unique indexed `sku`
  /// on `products` for fast B-Tree SKU search without modifying existing rows.
  Future<void> _migrateFrom2To3() async {
    final columns = await customSelect('PRAGMA table_info("products")').get();
    final hasSku = columns.any((row) => row.read<String>('name') == 'sku');
    if (!hasSku) {
      await customStatement('ALTER TABLE "products" ADD COLUMN "sku" TEXT');
    }
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS "idx_products_shop_sku" '
      'ON "products" ("shop_id", "sku")',
    );
  }

  /// Non-destructive `v3 -> v4` upgrade expanding `cart_draft_items` to scope drafts
  /// by `(shop_id, cashier_id, device_id, product_id)` and persist the exact
  /// `unit_price_cents_snapshot` captured when each item entered the cart.
  Future<void> _migrateFrom3To4() async {
    final tables = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'cart_draft_items'",
    ).get();
    if (tables.isEmpty) {
      await customStatement('''
        CREATE TABLE IF NOT EXISTS "cart_draft_items" (
          "shop_id" TEXT NOT NULL,
          "cashier_id" TEXT NOT NULL DEFAULT '',
          "device_id" TEXT NOT NULL DEFAULT '',
          "product_id" TEXT NOT NULL REFERENCES "products" ("id") ON DELETE CASCADE,
          "quantity_milli" INTEGER NOT NULL,
          "unit_price_cents_snapshot" INTEGER NOT NULL DEFAULT 0,
          "added_order" INTEGER NOT NULL,
          "updated_at_epoch_ms" INTEGER NOT NULL,
          PRIMARY KEY("shop_id", "cashier_id", "device_id", "product_id")
        )
      ''');
    } else {
      final columns =
          await customSelect('PRAGMA table_info("cart_draft_items")').get();
      final hasCashierId =
          columns.any((row) => row.read<String>('name') == 'cashier_id');
      if (!hasCashierId) {
        await customStatement('''
          CREATE TABLE "cart_draft_items_v4" (
            "shop_id" TEXT NOT NULL,
            "cashier_id" TEXT NOT NULL DEFAULT '',
            "device_id" TEXT NOT NULL DEFAULT '',
            "product_id" TEXT NOT NULL REFERENCES "products" ("id") ON DELETE CASCADE,
            "quantity_milli" INTEGER NOT NULL,
            "unit_price_cents_snapshot" INTEGER NOT NULL DEFAULT 0,
            "added_order" INTEGER NOT NULL,
            "updated_at_epoch_ms" INTEGER NOT NULL,
            PRIMARY KEY("shop_id", "cashier_id", "device_id", "product_id")
          )
        ''');
        await customStatement('''
          INSERT INTO "cart_draft_items_v4" (
            "shop_id",
            "cashier_id",
            "device_id",
            "product_id",
            "quantity_milli",
            "unit_price_cents_snapshot",
            "added_order",
            "updated_at_epoch_ms"
          )
          SELECT
            d."shop_id",
            '',
            '',
            d."product_id",
            d."quantity_milli",
            COALESCE((SELECT p."selling_price_cents" FROM "products" p WHERE p."id" = d."product_id"), 0),
            d."added_order",
            d."updated_at_epoch_ms"
          FROM "cart_draft_items" d
        ''');
        await customStatement('DROP TABLE "cart_draft_items"');
        await customStatement(
          'ALTER TABLE "cart_draft_items_v4" RENAME TO "cart_draft_items"',
        );
      }
    }

    await customStatement(
      'CREATE INDEX IF NOT EXISTS "index_cart_draft_items_product_id" '
      'ON "cart_draft_items" ("product_id")',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS "idx_cart_draft_scope_order" '
      'ON "cart_draft_items" ("shop_id", "cashier_id", "device_id", "added_order")',
    );
  }

  /// Non-destructive `v4 -> v5` upgrade adding `checkout_sessions` to persist
  /// the active `client_transaction_id` per `(shop_id, cashier_id, device_id)`
  /// for crash-safe checkout recovery across app restarts.
  Future<void> _migrateFrom4To5() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS "checkout_sessions" (
        "shop_id" TEXT NOT NULL REFERENCES "shops" ("id") ON DELETE CASCADE,
        "cashier_id" TEXT NOT NULL REFERENCES "users" ("id") ON DELETE CASCADE,
        "device_id" TEXT NOT NULL REFERENCES "devices" ("id") ON DELETE CASCADE,
        "client_transaction_id" TEXT NOT NULL,
        "created_at_epoch_ms" INTEGER NOT NULL,
        "updated_at_epoch_ms" INTEGER NOT NULL,
        PRIMARY KEY("shop_id", "cashier_id", "device_id")
      )
    ''');
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS "idx_checkout_sessions_client_tx" '
      'ON "checkout_sessions" ("client_transaction_id")',
    );
  }

  /// Non-destructive `v5 -> v6` upgrade adding persistent idempotency
  /// (`client_operation_id`), explicit `business_timestamp_epoch_ms`, and
  /// inventory query indexes on `stock_movements` and `products`.
  Future<void> _migrateFrom5To6() async {
    final movementTable = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'stock_movements'",
    ).get();
    if (movementTable.isNotEmpty) {
      final columns =
          await customSelect('PRAGMA table_info("stock_movements")').get();
      final colNames = columns.map((r) => r.read<String>('name')).toSet();

      if (!colNames.contains('client_operation_id')) {
        await customStatement(
          'ALTER TABLE "stock_movements" ADD COLUMN "client_operation_id" TEXT',
        );
      }
      if (!colNames.contains('business_timestamp_epoch_ms')) {
        await customStatement(
          'ALTER TABLE "stock_movements" ADD COLUMN "business_timestamp_epoch_ms" '
          'INTEGER NOT NULL DEFAULT 0',
        );
        await customStatement(
          'UPDATE "stock_movements" '
          'SET "business_timestamp_epoch_ms" = "created_at_epoch_ms" '
          'WHERE "business_timestamp_epoch_ms" = 0',
        );
      }

      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS "idx_stock_movements_client_op" '
        'ON "stock_movements" ("client_operation_id")',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS "idx_stock_movements_shop_business_ts" '
        'ON "stock_movements" ("shop_id", "business_timestamp_epoch_ms")',
      );
    }

    final productsTable = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'products'",
    ).get();
    if (productsTable.isNotEmpty) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS "idx_products_shop_active_stock" '
        'ON "products" ("shop_id", "is_active", "current_stock_milli")',
      );
    }
  }

  /// Non-destructive `v6 -> v7` upgrade adding offline PIN lockout columns on
  /// `users`, inactivity lock timeout & onboarding status on `shops`, and the
  /// local `auth_sessions` table.
  Future<void> _migrateFrom6To7() async {
    final usersTable = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'users'",
    ).get();
    if (usersTable.isNotEmpty) {
      final userCols = (await customSelect('PRAGMA table_info("users")').get())
          .map((r) => r.read<String>('name'))
          .toSet();
      if (!userCols.contains('failed_pin_attempts')) {
        await customStatement(
          'ALTER TABLE "users" ADD COLUMN "failed_pin_attempts" '
          'INTEGER NOT NULL DEFAULT 0',
        );
      }
      if (!userCols.contains('pin_locked_until_epoch_ms')) {
        await customStatement(
          'ALTER TABLE "users" ADD COLUMN "pin_locked_until_epoch_ms" INTEGER',
        );
      }
      if (!userCols.contains('pin_updated_at_epoch_ms')) {
        await customStatement(
          'ALTER TABLE "users" ADD COLUMN "pin_updated_at_epoch_ms" INTEGER',
        );
      }
    }

    final shopsTable = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'shops'",
    ).get();
    if (shopsTable.isNotEmpty) {
      final shopCols = (await customSelect('PRAGMA table_info("shops")').get())
          .map((r) => r.read<String>('name'))
          .toSet();
      if (!shopCols.contains('inactivity_lock_seconds')) {
        await customStatement(
          'ALTER TABLE "shops" ADD COLUMN "inactivity_lock_seconds" '
          'INTEGER NOT NULL DEFAULT 300',
        );
      }
      if (!shopCols.contains('setup_completed')) {
        await customStatement(
          'ALTER TABLE "shops" ADD COLUMN "setup_completed" '
          'INTEGER NOT NULL DEFAULT 1 CHECK ("setup_completed" IN (0, 1))',
        );
      }
    }

    await customStatement('''
      CREATE TABLE IF NOT EXISTS "auth_sessions" (
        "device_id" TEXT NOT NULL REFERENCES "devices" ("id") ON DELETE CASCADE,
        "shop_id" TEXT NOT NULL REFERENCES "shops" ("id") ON DELETE CASCADE,
        "user_id" TEXT NOT NULL REFERENCES "users" ("id") ON DELETE CASCADE,
        "session_state" TEXT NOT NULL,
        "last_activity_epoch_ms" INTEGER NOT NULL,
        "authenticated_at_epoch_ms" INTEGER NOT NULL,
        "updated_at_epoch_ms" INTEGER NOT NULL,
        PRIMARY KEY("device_id")
      )
    ''');
    await customStatement(
      'CREATE INDEX IF NOT EXISTS "idx_auth_sessions_shop_user" '
      'ON "auth_sessions" ("shop_id", "user_id")',
    );
  }

  /// Non-destructive `v7 -> v8` upgrade adding optional `image_url` on `products`.
  Future<void> _migrateFrom7To8() async {
    final productsTable = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'products'",
    ).get();
    if (productsTable.isEmpty) {
      return;
    }
    final columns = await customSelect('PRAGMA table_info("products")').get();
    final hasImageUrl =
        columns.any((row) => row.read<String>('name') == 'image_url');
    if (!hasImageUrl) {
      await customStatement(
        'ALTER TABLE "products" ADD COLUMN "image_url" TEXT',
      );
    }
  }

  // --------------------------------------------------------------------------
  // Foundation & Verification Queries
  // --------------------------------------------------------------------------

  Future<ShopRow?> getPrimaryShop() {
    return (select(shops)
          ..orderBy([(t) => OrderingTerm.asc(t.createdAtEpochMs)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<DeviceRow?> getPrimaryDeviceForShop(String shopId) {
    return (select(devices)
          ..where((t) => t.shopId.equals(shopId))
          ..orderBy([(t) => OrderingTerm.asc(t.registeredAtEpochMs)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<ProductRow?> findProductByBarcode({
    required String shopId,
    required String barcode,
  }) {
    return (select(products)
          ..where((t) => t.shopId.equals(shopId) & t.barcode.equals(barcode))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Calculates the exact sum of `quantity_delta_milli` recorded in `stock_movements`
  /// for [productId] to verify stock-ledger parity.
  Future<int> calculateLedgerBalanceMilli(String productId) async {
    final row = await customSelect(
      'SELECT COALESCE(SUM(quantity_delta_milli), 0) AS ledger_sum '
      'FROM stock_movements WHERE product_id = ?',
      variables: [Variable.withString(productId)],
      readsFrom: {stockMovements},
    ).getSingle();
    return row.read<int>('ledger_sum');
  }

  /// Loads live counts and shop context from SQLite for the active shop.
  Future<ShopFoundationSnapshot?> loadFoundationSnapshot() async {
    final shop = await getPrimaryShop();
    if (shop == null) {
      return null;
    }
    final device = await getPrimaryDeviceForShop(shop.id);
    final activeUserRow = await customSelect(
      '''
      SELECT sm.user_id AS user_id
      FROM shop_members sm
      INNER JOIN users u ON u.id = sm.user_id
      WHERE sm.shop_id = ?1 AND sm.is_active = 1 AND u.is_active = 1
      ORDER BY CASE sm.role WHEN 'OWNER' THEN 0 WHEN 'MANAGER' THEN 1 ELSE 2 END, u.full_name ASC
      LIMIT 1
      ''',
      variables: [Variable.withString(shop.id)],
      readsFrom: {shopMembers, users},
    ).getSingleOrNull();

    final countsRow = await customSelect(
      '''
      SELECT
        (SELECT COUNT(*) FROM products WHERE shop_id = ?1 AND is_active = 1) AS active_products,
        (SELECT COUNT(*) FROM categories WHERE shop_id = ?1 AND is_active = 1) AS active_categories,
        (SELECT COUNT(*) FROM stock_movements WHERE shop_id = ?1) AS movement_count,
        (SELECT COUNT(*) FROM shop_members WHERE shop_id = ?1 AND is_active = 1) AS cashier_count,
        (SELECT COUNT(*) FROM sync_events WHERE shop_id = ?1 AND sync_status IN ('PENDING', 'FAILED')) AS pending_sync
      ''',
      variables: [Variable.withString(shop.id)],
      readsFrom: {
        products,
        categories,
        stockMovements,
        shopMembers,
        syncEvents
      },
    ).getSingle();

    return ShopFoundationSnapshot(
      shopId: shop.id,
      shopName: shop.name,
      deviceId: device?.id ?? '',
      deviceCode: device?.deviceCode ?? 'C1',
      activeUserId: activeUserRow?.read<String>('user_id') ?? '',
      currencyCode: shop.currencyCode,
      timezoneId: shop.timezoneId,
      activeProductCount: countsRow.read<int>('active_products'),
      categoryCount: countsRow.read<int>('active_categories'),
      stockMovementCount: countsRow.read<int>('movement_count'),
      cashierCount: countsRow.read<int>('cashier_count'),
      pendingSyncCount: countsRow.read<int>('pending_sync'),
    );
  }
}
