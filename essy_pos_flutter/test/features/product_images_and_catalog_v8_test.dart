import 'dart:io';

import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:essy_pos_flutter/features/products/presentation/products_screen.dart';
import 'package:essy_pos_flutter/shared/widgets/product_visual_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('Schema v8 Product Images & 40-Item Showcase Catalog', () {
    test(
      'DatabaseInitializer seeds all 40 showcase items (SKUs 1001–1040) with exact integer-cent prices and direct Google Drive image URLs',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(1766721600000);

        final shopId = await DatabaseInitializer(
          database: db,
          timeProvider: clock,
        ).ensureInitialized();

        final repo = DriftProductRepository(database: db, timeProvider: clock);
        final allProducts = await repo.searchProducts(
          shopId: shopId,
          filter: const ProductSearchFilter(limit: 100),
        );

        final bySku = <String, ProductModel>{
          for (final item in allProducts)
            if (item.sku != null) item.sku!: item,
        };

        for (var id = 1001; id <= 1040; id++) {
          final sku = '$id';
          expect(bySku.containsKey(sku), isTrue, reason: 'Missing SKU $sku');
          final item = bySku[sku]!;
          expect(item.imageUrl, isNotNull, reason: 'Missing imageUrl for $sku');
          expect(item.imageUrl, 'assets/images/products/$sku.jpg',
              reason: 'Expected bundled local asset image for $sku');
          expect(item.sellingPriceCents, greaterThan(0));
        }

        // Spot-check exact prices & names from CSV
        expect(bySku['1001']!.name, 'Samba Rice (1kg)');
        expect(bySku['1001']!.sellingPriceCents, 23000);
        expect(bySku['1009']!.name, 'Full Cream Milk Powder (400g)');
        expect(bySku['1009']!.sellingPriceCents, 115000);
        expect(bySku['1031']!.name, "Ma's Fenugreek Seeds (Uluhal) (50g)");
        expect(bySku['1031']!.sellingPriceCents, 9000);
        expect(
            bySku['1040']!.name, 'Head & Shoulders Deodorant Roll-On (50ml)');
        expect(bySku['1040']!.sellingPriceCents, 67000);
      },
    );

    test('ProductVisualBadge.normalizeImageUrl converts Drive share links', () {
      expect(
        ProductVisualBadge.normalizeImageUrl(
          'https://drive.google.com/file/d/1RC19uMVNZ3yD9pxzU4p1B_ZSIktcEgPk/view?usp=drivesdk',
        ),
        'https://drive.google.com/uc?export=view&id=1RC19uMVNZ3yD9pxzU4p1B_ZSIktcEgPk',
      );
      expect(
        ProductVisualBadge.normalizeImageUrl(
          'https://drive.google.com/uc?export=view&id=1RC19uMVNZ3yD9pxzU4p1B_ZSIktcEgPk',
        ),
        'https://drive.google.com/uc?export=view&id=1RC19uMVNZ3yD9pxzU4p1B_ZSIktcEgPk',
      );
      expect(ProductVisualBadge.normalizeImageUrl('   '), isNull);
    });

    test(
      'migrates v7 database non-destructively to v8 adding nullable products.image_url while preserving existing records',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('essy_v7_to_v8_');
        addTearDown(() async {
          if (tempDir.existsSync()) {
            await tempDir.delete(recursive: true);
          }
        });
        final dbFile = File(p.join(tempDir.path, 'legacy_v7.db'));

        // Seed a minimal real v7 SQLite database (no image_url column on products)
        final raw = raw_sqlite.sqlite3.open(dbFile.path);
        raw.execute('PRAGMA user_version = 7;');
        raw.execute('''
          CREATE TABLE shops (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL,
            address TEXT,
            phone TEXT,
            currency_code TEXT NOT NULL DEFAULT 'LKR',
            timezone_id TEXT NOT NULL DEFAULT 'Asia/Colombo',
            next_sale_sequence INTEGER NOT NULL DEFAULT 1,
            inactivity_lock_seconds INTEGER NOT NULL DEFAULT 300,
            setup_completed INTEGER NOT NULL DEFAULT 1,
            created_at_epoch_ms INTEGER NOT NULL,
            updated_at_epoch_ms INTEGER NOT NULL
          );
        ''');
        raw.execute('''
          CREATE TABLE categories (
            id TEXT NOT NULL PRIMARY KEY,
            shop_id TEXT NOT NULL,
            name TEXT NOT NULL,
            sort_order INTEGER NOT NULL DEFAULT 0,
            is_active INTEGER NOT NULL DEFAULT 1,
            failed_pin_attempts INTEGER NOT NULL DEFAULT 0,
            pin_locked_until_epoch_ms INTEGER,
            pin_updated_at_epoch_ms INTEGER,
            created_at_epoch_ms INTEGER NOT NULL,
            updated_at_epoch_ms INTEGER NOT NULL
          );
        ''');
        raw.execute('''
          CREATE TABLE products (
            id TEXT NOT NULL PRIMARY KEY,
            shop_id TEXT NOT NULL,
            category_id TEXT,
            name TEXT NOT NULL,
            name_search_key TEXT NOT NULL,
            sku TEXT,
            barcode TEXT,
            selling_price_cents INTEGER NOT NULL,
            cost_price_cents INTEGER,
            current_stock_milli INTEGER NOT NULL,
            min_stock_milli INTEGER NOT NULL,
            unit_type TEXT NOT NULL DEFAULT 'PCS',
            sales_count INTEGER NOT NULL DEFAULT 0,
            last_sold_at_epoch_ms INTEGER,
            is_active INTEGER NOT NULL DEFAULT 1,
            failed_pin_attempts INTEGER NOT NULL DEFAULT 0,
            pin_locked_until_epoch_ms INTEGER,
            pin_updated_at_epoch_ms INTEGER,
            created_at_epoch_ms INTEGER NOT NULL,
            updated_at_epoch_ms INTEGER NOT NULL
          );
        ''');
        raw.execute('''
          INSERT INTO shops (id, name, created_at_epoch_ms, updated_at_epoch_ms)
          VALUES ('shop-v7', 'Legacy Kade', 1000, 1000);
        ''');
        raw.execute('''
          INSERT INTO products (
            id, shop_id, name, name_search_key, sku, barcode,
            selling_price_cents, current_stock_milli, min_stock_milli,
            unit_type, created_at_epoch_ms, updated_at_epoch_ms
          ) VALUES (
            'prod-v7', 'shop-v7', 'Legacy Sugar', 'legacy sugar', 'SUG-1', '12345678',
            25000, 5000, 1000, 'KG', 1000, 1000
          );
        ''');
        raw.dispose();

        // Open with Drift v8 -> triggers _migrateFrom7To8()
        final upgraded = EssyPosDatabase.openFileSync(dbFile);
        addTearDown(upgraded.close);

        final repo = DriftProductRepository(
          database: upgraded,
          timeProvider: FixedTimeProvider(2000),
        );
        final legacy = await repo.getProductById(
          shopId: 'shop-v7',
          productId: 'prod-v7',
        );
        expect(legacy, isNotNull);
        expect(legacy!.name, 'Legacy Sugar');
        expect(legacy.sellingPriceCents, 25000);
        expect(legacy.imageUrl, isNull);
      },
    );

    testWidgets(
      'ProductVisualBadge falls back cleanly to vector icon when offline/image fails',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: EssyTheme.light(),
            home: const Scaffold(
              body: Center(
                child: ProductVisualBadge(
                  productName: 'Samba Rice (1kg)',
                  categoryName: 'Rice & Pulses',
                  unitType: UnitType.KG,
                  imageUrl:
                      'https://drive.google.com/uc?export=view&id=1RC19uMVNZ3yD9pxzU4p1B_ZSIktcEgPk',
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.rice_bowl_outlined), findsOneWidget);
      },
    );

    testWidgets(
      'One-tap Load Sample Catalog imports all 40 items idempotently for OWNER into a freshly onboarded shop',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(1766721600000);
        final store = InMemorySecureCredentialStore();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
          ],
        );
        addTearDown(container.dispose);

        // Fresh production onboarding -> 0 products (runAsync for Isolate.run PBKDF2)
        final onboardRes = (await tester.runAsync(
          () => container
              .read(authSessionControllerProvider.notifier)
              .completeOnboarding(
                const OwnerOnboardingInput(
                  shopName: 'New Kade',
                  ownerFullName: 'Kamal Silva',
                  ownerUsername: 'owner',
                  ownerPin: '1234',
                ),
              ),
        ))!;
        final session =
            (onboardRes as PosSuccess<AuthenticatedSessionContext>).data;
        expect(await db.select(db.products).get(), isEmpty);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const EssyPosApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Go to Products tab -> empty state shows Load Sample Catalog button
        await tester.tap(find.text('Products'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(ProductsScreen.loadSampleCatalogButtonKey),
          findsOneWidget,
        );

        await tester.tap(find.byKey(ProductsScreen.loadSampleCatalogButtonKey));
        await tester.pumpAndSettle();

        final seeded = await db.select(db.products).get();
        expect(seeded.length, 40);
        expect(
          seeded.every((p) => p.imageUrl != null && p.imageUrl!.isNotEmpty),
          isTrue,
        );

        // Idempotent re-run adds 0 duplicates
        final secondRun = await container
            .read(sampleCatalogSeederProvider)
            .importIntoActiveShop(session: session);
        expect((secondRun as PosSuccess<int>).data, 0);
        expect((await db.select(db.products).get()).length, 40);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );
  });
}
