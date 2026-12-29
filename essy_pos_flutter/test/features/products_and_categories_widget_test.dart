import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/localization/locale_controller.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/categories/presentation/categories_screen.dart';
import 'package:essy_pos_flutter/features/products/presentation/products_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Products & Categories Management UI Flows', () {
    testWidgets(
        'searches products, creates a product with validation, opens detail, edits, and manages categories',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = EssyPosDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            timeProvider.overrideWithValue(FixedTimeProvider(1766721600000)),
          ],
          child: const EssyPosApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Products tab
      await tester.tap(find.text('Products'));
      await tester.pumpAndSettle();
      expect(find.byKey(ProductsScreen.screenKey), findsOneWidget);

      // Search by Sri Lankan name term ("parippu" -> Red Dhal)
      await tester.enterText(
          find.byKey(ProductsScreen.searchFieldKey), 'parippu');
      await tester.pumpAndSettle();
      expect(find.text('Red Dhal (Mysore Parippu)'), findsOneWidget);
      expect(find.text('Rs. 310.00'), findsOneWidget);

      // Search by barcode
      await tester.enterText(
        find.byKey(ProductsScreen.searchFieldKey),
        '4791016001190',
      );
      await tester.pumpAndSettle();
      expect(find.text('Munchee Cream Cracker 190g'), findsOneWidget);

      // Open New Product screen
      await tester.tap(find.byKey(ProductsScreen.newProductButtonKey));
      await tester.pumpAndSettle();

      // Submit empty form -> shows clear inline validation banner
      await tester
          .ensureVisible(find.byKey(const Key('product_form_save_button')));
      await tester.tap(find.byKey(const Key('product_form_save_button')));
      await tester.pumpAndSettle();
      expect(
          find.byKey(const Key('product_form_error_banner')), findsOneWidget);

      // Fill valid product with SKU, barcode, LKR selling/cost price, opening stock
      await tester.enterText(
        find.byKey(const Key('product_form_name')),
        'Kist Jam 200g',
      );
      await tester.enterText(
        find.byKey(const Key('product_form_sku')),
        'JAM-KIST-200',
      );
      await tester.enterText(
        find.byKey(const Key('product_form_barcode')),
        '4791088002001',
      );
      await tester.enterText(
        find.byKey(const Key('product_form_selling_price')),
        '480.00',
      );
      await tester.enterText(
        find.byKey(const Key('product_form_cost_price')),
        '410.00',
      );
      await tester.enterText(
        find.byKey(const Key('product_form_opening_stock')),
        '12',
      );
      await tester
          .ensureVisible(find.byKey(const Key('product_form_save_button')));
      await tester.tap(find.byKey(const Key('product_form_save_button')));
      await tester.pumpAndSettle();

      // Search by SKU mode to verify newly created product
      await tester.tap(find.byKey(const Key('mode_chip_sku')));
      await tester.enterText(
        find.byKey(ProductsScreen.searchFieldKey),
        'JAM-KIST',
      );
      await tester.pumpAndSettle();
      expect(find.text('Kist Jam 200g'), findsOneWidget);
      expect(find.text('Rs. 480.00'), findsOneWidget);

      // Tap product to open Product Detail screen
      await tester.tap(find.text('Kist Jam 200g'));
      await tester.pumpAndSettle();
      expect(find.text('Product Details'), findsOneWidget);
      expect(find.text('JAM-KIST-200'), findsOneWidget);
      expect(find.text('Rs. 70.00'),
          findsOneWidget); // Exact integer margin: 480 - 410

      // Navigate back to Products and open Categories screen
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ProductsScreen.categoriesButtonKey));
      await tester.pumpAndSettle();
      expect(find.byKey(CategoriesScreen.screenKey), findsOneWidget);

      // Create a new category via dialog
      await tester.tap(find.byKey(CategoriesScreen.newCategoryButtonKey));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('category_dialog_name')),
        'Jams & Spreads',
      );
      await tester.tap(find.byKey(const Key('category_dialog_save')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Jams & Spreads'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Jams & Spreads'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'renders Products and Categories cleanly in Sinhala and Tamil at 1.3x text scale on 360dp width',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = EssyPosDatabase.inMemory();
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(db),
          seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
          timeProvider.overrideWithValue(FixedTimeProvider(1766721600000)),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: EssyPosApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Sinhala and verify Products screen has zero overflow
      container
          .read(localeControllerProvider.notifier)
          .setLocale(EssyLocales.sinhala);
      await tester.pumpAndSettle();
      await tester.tap(find.text('භාණ්ඩ').last);
      await tester.pumpAndSettle();
      expect(find.byKey(ProductsScreen.screenKey), findsOneWidget);

      // Switch to Tamil and verify Products screen has zero overflow
      container
          .read(localeControllerProvider.notifier)
          .setLocale(EssyLocales.tamil);
      await tester.pumpAndSettle();
      expect(find.byKey(ProductsScreen.screenKey), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
