import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/localization/locale_controller.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_panel.dart';
import 'package:essy_pos_flutter/features/cart/presentation/sell_cart_workspace_screen.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Persistent Cart UI Flows & Localization', () {
    testWidgets(
        'adds items, adjusts exact fractional qty, handles price change & unavailable item, and confirms clear cart',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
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
          child: const EssyPosApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(SellCartWorkspaceScreen.screenKey), findsOneWidget);
      expect(find.byKey(CartPanel.panelKey), findsOneWidget);

      // Find Red Dhal (KG, Rs. 310.00) and tap to add to persistent cart
      final snapshot =
          (await container.read(shopFoundationBootstrapProvider.future))!;
      final prodRepo = container.read(productRepositoryProvider);
      final dhal = (await prodRepo.findByExactBarcode(
        shopId: snapshot.shopId,
        barcode: '8901001000028',
      ))!;

      await tester.enterText(
        find.byKey(const Key('sell_catalog_search_field')),
        'parippu',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('sell_add_product_${dhal.id}')));
      await tester.pumpAndSettle();

      expect(find.byKey(Key('cart_item_${dhal.id}')), findsOneWidget);
      expect(find.text('Rs. 310.00'), findsWidgets);

      // Verify >= 48dp touch targets on quantity controls
      expect(
        tester.getSize(find.byKey(Key('cart_inc_${dhal.id}'))).height,
        greaterThanOrEqualTo(48.0),
      );
      expect(
        tester.getSize(find.byKey(Key('cart_dec_${dhal.id}'))).height,
        greaterThanOrEqualTo(48.0),
      );

      // Open exact quantity dialog and enter fractional 0.75 kg -> Rs. 232.50
      await tester.tap(find.byKey(Key('cart_qty_${dhal.id}')));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('cart_exact_qty_field')), '0.75');
      await tester.tap(find.byKey(const Key('cart_exact_qty_apply')));
      await tester.pumpAndSettle();
      expect(find.text('Rs. 232.50'), findsWidgets);

      // Update catalog price while in cart -> banner appears & subtotal stays Rs. 232.50
      await prodRepo.updateProduct(
        UpdateProductInput(
          shopId: snapshot.shopId,
          deviceId: snapshot.deviceId,
          userId: snapshot.activeUserId,
          productId: dhal.id,
          name: dhal.name,
          barcode: dhal.barcode,
          categoryId: dhal.categoryId,
          sellingPriceCents: 40000,
          costPriceCents: dhal.costPriceCents,
          minStockMilli: dhal.minStockMilli,
          unitType: dhal.unitType,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(Key('cart_price_change_banner_${dhal.id}')),
        findsOneWidget,
      );
      expect(find.text('Rs. 232.50'), findsWidgets);

      // Tap Apply New Price -> subtotal updates to 0.75 * 400.00 = Rs. 300.00
      await tester.tap(find.byKey(Key('cart_confirm_price_${dhal.id}')));
      await tester.pumpAndSettle();
      expect(find.text('Rs. 300.00'), findsWidgets);

      // Deactivate product while in cart -> preserved with UNAVAILABLE banner
      await prodRepo.setProductActiveStatus(
        shopId: snapshot.shopId,
        deviceId: snapshot.deviceId,
        userId: snapshot.activeUserId,
        productId: dhal.id,
        isActive: false,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(Key('cart_unavailable_banner_${dhal.id}')),
        findsOneWidget,
      );

      // Clear cart requires confirmation dialog
      await tester.tap(find.byKey(CartPanel.clearCartButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cart_clear_confirm_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('cart_item_${dhal.id}')), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'renders mobile Cart UI cleanly in Sinhala and Tamil at 1.3x text scale on 360dp width',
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

      // Switch to mobile Cart tab in Sinhala & Tamil -> zero overflow
      container
          .read(localeControllerProvider.notifier)
          .setLocale(EssyLocales.sinhala);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SellCartWorkspaceScreen.mobileCartTabKey));
      await tester.pumpAndSettle();
      expect(find.byKey(CartPanel.panelKey), findsOneWidget);

      container
          .read(localeControllerProvider.notifier)
          .setLocale(EssyLocales.tamil);
      await tester.pumpAndSettle();
      expect(find.byKey(CartPanel.panelKey), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
