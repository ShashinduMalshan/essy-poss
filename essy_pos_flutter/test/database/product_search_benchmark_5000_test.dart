import 'package:drift/drift.dart' hide isNotNull;
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('5,000-Product Indexed Search Performance & Query Plan Audit', () {
    late EssyPosDatabase db;
    late DriftProductRepository productRepo;
    late String shopId;
    late List<String> categoryIds;

    setUpAll(() async {
      db = EssyPosDatabase.inMemory();
      final clock = FixedTimeProvider(1766721600000);
      final initializer =
          DatabaseInitializer(database: db, timeProvider: clock);
      productRepo = DriftProductRepository(database: db, timeProvider: clock);
      shopId = await initializer.ensureInitialized();
      final categories = await db.select(db.categories).get();
      categoryIds = categories.map((c) => c.id).toList(growable: false);

      final now = clock.nowEpochMs();
      final companions = List<ProductsCompanion>.generate(5000, (index) {
        final seq = index + 1;
        final padded = seq.toString().padLeft(4, '0');
        final barcode = '47990000$padded';
        final sku = 'SKU-$padded';
        final name = seq == 4321
            ? 'Ceylon Special Cinnamon Pack $padded'
            : 'Grocery Item $padded Pack';
        return ProductsCompanion.insert(
          id: 'bench-prod-$padded',
          shopId: shopId,
          categoryId: Value(categoryIds[index % categoryIds.length]),
          name: name,
          nameSearchKey: name.toLowerCase(),
          sku: Value(sku),
          barcode: Value(barcode),
          sellingPriceCents: 10000 + (seq % 500) * 100,
          costPriceCents: Value(8500 + (seq % 500) * 100),
          currentStockMilli: 25000,
          minStockMilli: 5000,
          unitType: const Value(UnitType.PACK),
          salesCount: Value(seq % 100),
          isActive: Value(seq % 50 != 0), // 4,900 active, 100 inactive
          createdAtEpochMs: now,
          updatedAtEpochMs: now,
        );
      });

      await db.batch((batch) {
        batch.insertAll(db.products, companions);
      });
    });

    tearDownAll(() async {
      await db.close();
    });

    test(
        'EXPLAIN QUERY PLAN confirms B-Tree index usage without full table scans',
        () async {
      Future<String> explain(String sql, List<Variable<Object>> vars) async {
        final rows = await db
            .customSelect('EXPLAIN QUERY PLAN $sql', variables: vars)
            .get();
        return rows.map((r) => r.read<String>('detail')).join(' | ');
      }

      final exactBarcodePlan = await explain(
        'SELECT id FROM products WHERE shop_id = ?1 AND barcode = ?2 AND is_active = 1 LIMIT 1',
        [Variable.withString(shopId), Variable.withString('479900004321')],
      );
      expect(exactBarcodePlan, contains('idx_products_shop_barcode'));

      final prefixBarcodePlan = await explain(
        'SELECT id FROM products WHERE shop_id = ?1 AND barcode >= ?2 AND barcode < ?3 AND is_active = 1 LIMIT 80',
        [
          Variable.withString(shopId),
          Variable.withString('47990000432'),
          Variable.withString('47990000432\uFFFF'),
        ],
      );
      expect(prefixBarcodePlan, contains('idx_products_shop_barcode'));

      final skuPlan = await explain(
        'SELECT id FROM products WHERE shop_id = ?1 AND sku >= ?2 AND sku < ?3 AND is_active = 1 LIMIT 80',
        [
          Variable.withString(shopId),
          Variable.withString('SKU-432'),
          Variable.withString('SKU-432\uFFFF'),
        ],
      );
      expect(skuPlan, contains('idx_products_shop_sku'));

      final categoryPlan = await explain(
        'SELECT id FROM products WHERE shop_id = ?1 AND is_active = 1 AND category_id = ?2 LIMIT 80',
        [Variable.withString(shopId), Variable.withString(categoryIds.first)],
      );
      expect(categoryPlan, contains('idx_products_shop_category'));

      final namePlan = await explain(
        r"SELECT id FROM products WHERE shop_id = ?1 AND is_active = 1 AND name_search_key LIKE ?2 ESCAPE '\' ORDER BY name_search_key ASC LIMIT 80",
        [Variable.withString(shopId), Variable.withString('%cinnamon%')],
      );
      expect(namePlan, contains('idx_products_shop_active_name'));
      expect(namePlan, isNot(contains('SCAN products')));
    });

    test(
        'executes exact barcode, prefix barcode, SKU, name, and paginated category search rapidly across 5,000+ SKUs',
        () async {
      // 1. Exact barcode lookup
      final swExact = Stopwatch()..start();
      final exact = await productRepo.findByExactBarcode(
        shopId: shopId,
        barcode: '479900004321',
      );
      swExact.stop();
      expect(exact, isNotNull);
      expect(exact!.sku, 'SKU-4321');
      expect(swExact.elapsedMilliseconds, lessThan(50));

      // 2. Barcode prefix lookup (10 matches: 4320..4329)
      final swPrefix = Stopwatch()..start();
      final prefixMatches = await productRepo.findByBarcodePrefix(
        shopId: shopId,
        prefix: '47990000432',
      );
      swPrefix.stop();
      expect(prefixMatches.length, 10);
      expect(swPrefix.elapsedMilliseconds, lessThan(50));

      // 3. SKU search
      final swSku = Stopwatch()..start();
      final skuMatches = await productRepo.findBySku(
        shopId: shopId,
        skuQuery: 'sku-4321',
      );
      swSku.stop();
      expect(skuMatches.length, 1);
      expect(skuMatches.single.barcode, '479900004321');
      expect(swSku.elapsedMilliseconds, lessThan(50));

      // 4. Name substring search across 5,015 products
      final swName = Stopwatch()..start();
      final nameMatches = await productRepo.findByName(
        shopId: shopId,
        nameQuery: 'cinnamon',
      );
      swName.stop();
      expect(nameMatches.length, 1);
      expect(nameMatches.single.id, 'bench-prod-4321');
      expect(swName.elapsedMilliseconds, lessThan(100));

      // 5. Bounded pagination: never loads all 5,000 products into memory at once
      final swPage = Stopwatch()..start();
      final page1 = await productRepo.searchProducts(
        shopId: shopId,
        filter: ProductSearchFilter(
          categoryId: categoryIds.first,
          limit: 80,
          offset: 0,
        ),
      );
      final page2 = await productRepo.searchProducts(
        shopId: shopId,
        filter: ProductSearchFilter(
          categoryId: categoryIds.first,
          limit: 80,
          offset: 80,
        ),
      );
      swPage.stop();
      expect(page1.length, 80);
      expect(page2.length, 80);
      expect(
        page1
            .map((p) => p.id)
            .toSet()
            .intersection(page2.map((p) => p.id).toSet()),
        isEmpty,
      );
      expect(swPage.elapsedMilliseconds, lessThan(100));

      // Print measured benchmark timings for Phase 2A report evidence
      // ignore: avoid_print
      print(
        'BENCHMARK_5000_SKUS: exactBarcode=${swExact.elapsedMicroseconds}us, '
        'barcodePrefix=${swPrefix.elapsedMicroseconds}us, '
        'sku=${swSku.elapsedMicroseconds}us, '
        'name=${swName.elapsedMicroseconds}us, '
        'paginatedCategory2Pages=${swPage.elapsedMicroseconds}us',
      );
    });
  });
}
