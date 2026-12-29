import 'dart:io';

import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/categories/data/drift_category_repository.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('Product and Category Repositories (Phase 2A)', () {
    late EssyPosDatabase db;
    late FixedTimeProvider clock;
    late DatabaseInitializer initializer;
    late DriftCategoryRepository categoryRepo;
    late DriftProductRepository productRepo;
    late ShopFoundationSnapshot shopCtx;

    setUp(() async {
      db = EssyPosDatabase.inMemory();
      clock = FixedTimeProvider(1766721600000);
      initializer = DatabaseInitializer(database: db, timeProvider: clock);
      categoryRepo = DriftCategoryRepository(database: db, timeProvider: clock);
      productRepo = DriftProductRepository(database: db, timeProvider: clock);
      await initializer.ensureInitialized();
      shopCtx = (await db.loadFoundationSnapshot())!;
    });

    tearDown(() async {
      await db.close();
    });

    test(
        'validates product name, SKU, barcode, exact cent prices, and milli-unit rules',
        () async {
      final badName = await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: ' ',
          sellingPriceCents: 10000,
          openingStockMilli: 1000,
          minStockMilli: 0,
          unitType: UnitType.PCS,
        ),
      );
      expect(badName, isA<PosError<ProductModel>>());
      expect((badName as PosError<ProductModel>).code, 'nameRequired');

      final badSku = await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Kiri Toffee',
          sku: 'INVALID SKU!',
          sellingPriceCents: 10000,
          openingStockMilli: 1000,
          minStockMilli: 0,
          unitType: UnitType.PCS,
        ),
      );
      expect((badSku as PosError<ProductModel>).code, 'invalidSkuFormat');

      final badPrice = await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Kiri Toffee',
          sellingPriceCents: 0,
          openingStockMilli: 1000,
          minStockMilli: 0,
          unitType: UnitType.PCS,
        ),
      );
      expect((badPrice as PosError<ProductModel>).code, 'sellingPriceInvalid');

      final fractionalPcs = await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Soap Bar',
          sellingPriceCents: 14500,
          openingStockMilli: 1500, // 1.5 pcs not allowed for PCS
          minStockMilli: 0,
          unitType: UnitType.PCS,
        ),
      );
      expect(
        (fractionalPcs as PosError<ProductModel>).code,
        'decimalNotAllowedForUnit',
      );
    });

    test(
        'creates product atomically with opening stock ledger and sync event, and rejects duplicate barcode/SKU',
        () async {
      final categories =
          await categoryRepo.listCategories(shopId: shopCtx.shopId);
      final riceCat = categories.first;

      final createRes = await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Keeri Samba Loose',
          sku: 'rice-ks-01',
          barcode: '4791099000011',
          categoryId: riceCat.id,
          sellingPriceCents: 26000,
          costPriceCents: 23500,
          openingStockMilli: 12500, // 12.5 kg
          minStockMilli: 2500,
          unitType: UnitType.KG,
        ),
      );
      expect(createRes, isA<PosSuccess<ProductModel>>());
      final created = (createRes as PosSuccess<ProductModel>).data;
      expect(created.sku, 'RICE-KS-01');
      expect(created.barcode, '4791099000011');
      expect(created.sellingPriceCents, 26000);
      expect(created.costPriceCents, 23500);
      expect(created.unitProfitCents, 2500);
      expect(created.currentStockMilli, 12500);
      expect(created.categoryName, riceCat.name);

      // Verify atomic OPENING_STOCK movement & SyncEvent
      final ledgerSum = await db.calculateLedgerBalanceMilli(created.id);
      expect(ledgerSum, 12500);

      final syncRows = await (db.select(db.syncEvents)
            ..where((t) => t.entityId.equals(created.id)))
          .get();
      expect(syncRows.length, 1);
      expect(syncRows.single.entityType, SyncEntityType.PRODUCT);
      expect(syncRows.single.operation, SyncOperation.CREATE);

      // Reject duplicate barcode in same shop
      final dupBarcode = await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Another Rice',
          barcode: '4791099000011',
          sellingPriceCents: 25000,
          openingStockMilli: 1000,
          minStockMilli: 0,
          unitType: UnitType.KG,
        ),
      );
      expect((dupBarcode as PosError<ProductModel>).code, 'duplicateBarcode');

      // Reject duplicate SKU (case-insensitive) in same shop
      final dupSku = await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Another Rice SKU',
          sku: 'RICE-KS-01',
          sellingPriceCents: 25000,
          openingStockMilli: 1000,
          minStockMilli: 0,
          unitType: UnitType.KG,
        ),
      );
      expect((dupSku as PosError<ProductModel>).code, 'duplicateSku');
    });

    test(
        'edits product, deactivates (clearing cart draft), and reactivates cleanly',
        () async {
      final created = (await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Maliban Marie 80g',
          sku: 'BIS-MM-80',
          barcode: '4791016999001',
          sellingPriceCents: 11000,
          costPriceCents: 9500,
          openingStockMilli: 20000,
          minStockMilli: 5000,
          unitType: UnitType.PACK,
        ),
      ) as PosSuccess<ProductModel>)
          .data;

      // Put product into cart_draft_items to verify deactivation clears drafts
      await db.into(db.cartDraftItems).insert(
            CartDraftItemsCompanion.insert(
              shopId: shopCtx.shopId,
              productId: created.id,
              quantityMilli: 2000,
              addedOrder: 1,
              updatedAtEpochMs: clock.nowEpochMs(),
            ),
          );

      // Update product keeping same barcode & SKU
      final updatedRes = await productRepo.updateProduct(
        UpdateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          productId: created.id,
          name: 'Maliban Gold Marie 80g',
          sku: 'BIS-MM-80',
          barcode: '4791016999001',
          sellingPriceCents: 12000,
          costPriceCents: 10000,
          minStockMilli: 4000,
          unitType: UnitType.PACK,
        ),
      );
      expect(updatedRes, isA<PosSuccess<ProductModel>>());
      final updated = (updatedRes as PosSuccess<ProductModel>).data;
      expect(updated.name, 'Maliban Gold Marie 80g');
      expect(updated.sellingPriceCents, 12000);
      expect(updated.currentStockMilli, 20000); // Preserved on edit

      // Deactivate
      final deactivatedRes = await productRepo.setProductActiveStatus(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        productId: created.id,
        isActive: false,
      );
      expect(
          (deactivatedRes as PosSuccess<ProductModel>).data.isActive, isFalse);

      // Phase 2B-1 safety rule: cart draft row is preserved (never silently deleted)
      // so the cashier sees an explicit unavailable-product warning and removes it.
      final draftsAfterDeactivate = await db.select(db.cartDraftItems).get();
      expect(draftsAfterDeactivate.length, 1);
      expect(draftsAfterDeactivate.single.productId, created.id);

      // Hidden from activeOnly, visible in inactiveOnly
      final activeSearch = await productRepo.findBySku(
        shopId: shopCtx.shopId,
        skuQuery: 'BIS-MM-80',
        statusFilter: ProductStatusFilter.activeOnly,
      );
      expect(activeSearch, isEmpty);

      final inactiveSearch = await productRepo.findBySku(
        shopId: shopCtx.shopId,
        skuQuery: 'BIS-MM-80',
        statusFilter: ProductStatusFilter.inactiveOnly,
      );
      expect(inactiveSearch.length, 1);

      // Reactivate
      final reactivated = await productRepo.setProductActiveStatus(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        productId: created.id,
        isActive: true,
      );
      expect((reactivated as PosSuccess<ProductModel>).data.isActive, isTrue);
    });

    test(
        'manages categories, blocks deleting non-empty categories, and handles inactive categories safely',
        () async {
      final createdCatRes = await categoryRepo.createCategory(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        name: 'Fresh Produce',
        sortOrder: 7,
      );
      expect(createdCatRes, isA<PosSuccess<CategoryModel>>());
      final cat = (createdCatRes as PosSuccess<CategoryModel>).data;

      // Reject case-insensitive duplicate category name
      final dupCat = await categoryRepo.createCategory(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        name: 'fresh produce',
      );
      expect((dupCat as PosError<CategoryModel>).code, 'duplicateName');

      // Edit category
      final editedCat = (await categoryRepo.updateCategory(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        categoryId: cat.id,
        name: 'Vegetables & Fruits',
        sortOrder: 8,
      ) as PosSuccess<CategoryModel>)
          .data;
      expect(editedCat.name, 'Vegetables & Fruits');
      expect(editedCat.sortOrder, 8);

      // Assign a product to this category
      final prod = (await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Big Onions (Loose)',
          categoryId: cat.id,
          sellingPriceCents: 38000,
          openingStockMilli: 10000,
          minStockMilli: 2000,
          unitType: UnitType.KG,
        ),
      ) as PosSuccess<ProductModel>)
          .data;

      // Deletion of category containing products MUST be blocked
      final deleteBlocked = await categoryRepo.deleteCategoryIfEmpty(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        categoryId: cat.id,
      );
      expect(deleteBlocked, isA<PosError<void>>());
      expect((deleteBlocked as PosError<void>).code, 'hasProducts');

      // Deactivate category -> product stays intact and flags hasInactiveCategory
      final deactivatedCat = (await categoryRepo.setCategoryActiveStatus(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        categoryId: cat.id,
        isActive: false,
      ) as PosSuccess<CategoryModel>)
          .data;
      expect(deactivatedCat.isActive, isFalse);

      final loadedProd = await productRepo.getProductById(
        shopId: shopCtx.shopId,
        productId: prod.id,
      );
      expect(loadedProd, isNotNull);
      expect(loadedProd!.categoryName, 'Vegetables & Fruits');
      expect(loadedProd.hasInactiveCategory, isTrue);

      // Creating a NEW product in an inactive category is rejected
      final blockedNewInInactive = await productRepo.createProduct(
        CreateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          name: 'Red Onions',
          categoryId: cat.id,
          sellingPriceCents: 42000,
          openingStockMilli: 5000,
          minStockMilli: 1000,
          unitType: UnitType.KG,
        ),
      );
      expect(
        (blockedNewInInactive as PosError<ProductModel>).code,
        'categoryInactive',
      );

      // Empty category can be deleted cleanly
      final emptyCat = (await categoryRepo.createCategory(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        name: 'Temp Seasonal',
      ) as PosSuccess<CategoryModel>)
          .data;
      final deletedEmpty = await categoryRepo.deleteCategoryIfEmpty(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        categoryId: emptyCat.id,
      );
      expect(deletedEmpty, isA<PosSuccess<void>>());
    });

    test('enforces strict shop-level data isolation across two shops',
        () async {
      final now = clock.nowEpochMs();
      const shopBId = 'shop-b-uuid';
      const deviceBId = 'device-b-uuid';

      await db.into(db.shops).insert(
            ShopsCompanion.insert(
              id: shopBId,
              name: 'Nimal Mini Mart (Shop B)',
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.devices).insert(
            DevicesCompanion.insert(
              id: deviceBId,
              shopId: shopBId,
              deviceName: 'Counter B1',
              deviceCode: 'B1',
              registeredAtEpochMs: now,
            ),
          );
      await db.into(db.shopMembers).insert(
            ShopMembersCompanion.insert(
              id: 'mem-shop-b-owner',
              shopId: shopBId,
              userId: shopCtx.activeUserId,
              role: UserRole.OWNER,
              createdAtEpochMs: now,
            ),
          );
      await db.into(db.authSessions).insert(
            AuthSessionsCompanion.insert(
              deviceId: deviceBId,
              shopId: shopBId,
              userId: shopCtx.activeUserId,
              sessionState: AuthSessionState.AUTHENTICATED,
              lastActivityEpochMs: now,
              authenticatedAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );

      // Shop B can reuse exact same category name, barcode, and SKU as Shop A
      final shopBCat = (await categoryRepo.createCategory(
        shopId: shopBId,
        deviceId: deviceBId,
        userId: shopCtx.activeUserId,
        name: 'Rice & Pulses',
      ) as PosSuccess<CategoryModel>)
          .data;

      final shopBProd = (await productRepo.createProduct(
        CreateProductInput(
          shopId: shopBId,
          deviceId: deviceBId,
          userId: shopCtx.activeUserId,
          name: 'Shop B Anchor Milk',
          sku: 'SHARED-SKU-01',
          barcode: '4791045001123', // Same barcode as Shop A's Anchor Milk!
          categoryId: shopBCat.id,
          sellingPriceCents: 109000,
          openingStockMilli: 5000,
          minStockMilli: 1000,
          unitType: UnitType.PACK,
        ),
      ) as PosSuccess<ProductModel>)
          .data;

      // Shop A queries must never see Shop B's product or category
      final shopAExact = await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791045001123',
      );
      expect(shopAExact!.shopId, shopCtx.shopId);
      expect(shopAExact.id, isNot(equals(shopBProd.id)));

      final shopASku = await productRepo.findBySku(
        shopId: shopCtx.shopId,
        skuQuery: 'SHARED-SKU-01',
      );
      expect(shopASku, isEmpty);

      // Shop A cannot read, edit, or deactivate Shop B's product
      expect(
        await productRepo.getProductById(
          shopId: shopCtx.shopId,
          productId: shopBProd.id,
        ),
        isNull,
      );
      final crossEdit = await productRepo.updateProduct(
        UpdateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          productId: shopBProd.id,
          name: 'Tampered',
          sellingPriceCents: 500,
          minStockMilli: 0,
          unitType: UnitType.PACK,
        ),
      );
      expect((crossEdit as PosError<ProductModel>).code, 'notFound');
    });

    test(
        'migrates v2 database non-destructively to v3 adding indexed sku column',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('essy_v2_to_v3_');
      addTearDown(() => tempDir.delete(recursive: true));
      final dbFile = File(p.join(tempDir.path, 'v2_shop.db'));

      // Create authentic v2 products table without `sku` column
      final raw = raw_sqlite.sqlite3.open(dbFile.path);
      raw.execute('''
        CREATE TABLE shops (
          id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL, address TEXT, phone TEXT,
          currency_code TEXT NOT NULL, timezone_id TEXT NOT NULL, next_sale_sequence INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL, updated_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE categories (
          id TEXT NOT NULL PRIMARY KEY, shop_id TEXT NOT NULL, name TEXT NOT NULL,
          sort_order INTEGER NOT NULL, is_active INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL, updated_at_epoch_ms INTEGER NOT NULL
        );
        CREATE TABLE products (
          id TEXT NOT NULL PRIMARY KEY, shop_id TEXT NOT NULL, category_id TEXT,
          name TEXT NOT NULL, name_search_key TEXT NOT NULL, barcode TEXT,
          selling_price_cents INTEGER NOT NULL, cost_price_cents INTEGER,
          current_stock_milli INTEGER NOT NULL, min_stock_milli INTEGER NOT NULL,
          unit_type TEXT NOT NULL, sales_count INTEGER NOT NULL,
          last_sold_at_epoch_ms INTEGER, is_active INTEGER NOT NULL,
          created_at_epoch_ms INTEGER NOT NULL, updated_at_epoch_ms INTEGER NOT NULL
        );
        INSERT INTO shops VALUES ('s1', 'V2 Shop', NULL, NULL, 'LKR', 'Asia/Colombo', 1, 1700000000000, 1700000000000);
        INSERT INTO products VALUES ('p1', 's1', NULL, 'V2 Tea', 'v2 tea', '4790001', 45000, 40000, 5000, 1000, 'PACK', 0, NULL, 1, 1700000000000, 1700000000000);
        PRAGMA user_version = 2;
      ''');
      raw.dispose();

      final upgraded = EssyPosDatabase.openFileSync(dbFile);
      try {
        final vRow =
            await upgraded.customSelect('PRAGMA user_version').getSingle();
        expect(vRow.read<int>('user_version'), 8);

        final migratedRepo = DriftProductRepository(
          database: upgraded,
          timeProvider: clock,
        );
        final p1 =
            await migratedRepo.getProductById(shopId: 's1', productId: 'p1');
        expect(p1, isNotNull);
        expect(p1!.name, 'V2 Tea');
        expect(p1.sku, isNull);
      } finally {
        await upgraded.close();
      }
    });
  });
}
