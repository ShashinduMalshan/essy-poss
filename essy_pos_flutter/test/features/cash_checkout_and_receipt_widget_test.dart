import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_panel.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/cash_checkout_dialog.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/receipt_detail_screen.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:essy_pos_flutter/features/sales/presentation/sales_receipts_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'completes Rs. 850.00 cash checkout with Rs. 1,000.00 paid -> Rs. 150.00 change and reopens immutable receipt',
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
        timeProvider.overrideWithValue(
          FixedTimeProvider(
            DateTime.utc(2026, 12, 26, 4, 0, 0).millisecondsSinceEpoch,
          ),
        ),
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

    final snapshot =
        (await container.read(shopFoundationBootstrapProvider.future))!;
    final prodRepo = container.read(productRepositoryProvider);
    final biscuit = (await prodRepo.findByExactBarcode(
      shopId: snapshot.shopId,
      barcode: '4791016001190', // Munchee Cream Cracker: Rs. 170.00
    ))!;

    // Add 5 packets -> Rs. 850.00
    await tester.enterText(
      find.byKey(const Key('sell_catalog_search_field')),
      '4791016001190',
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(Key('sell_add_product_${biscuit.id}')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Rs. 850.00'), findsWidgets);

    // Tap Charge Rs. 850.00 -> opens CashCheckoutDialog
    await tester.tap(find.byKey(CartPanel.checkoutButtonKey));
    await tester.pumpAndSettle();

    // Tap Rs. 1,000.00 quick note -> live Change Rs. 150.00
    await tester.tap(find.text('Rs. 1,000.00'));
    await tester.pumpAndSettle();
    expect(find.text('Rs. 150.00'), findsOneWidget);

    // Complete Cash Sale -> opens ReceiptDetailScreen
    await tester.tap(find.byKey(CashCheckoutDialog.completeSaleButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(ReceiptDetailScreen.screenKey), findsOneWidget);
    expect(find.textContaining('C1-20261226-0001'), findsOneWidget);
    expect(find.text('Rs. 850.00'), findsWidgets);
    expect(find.text('Rs. 1,000.00'), findsOneWidget);
    expect(find.text('Rs. 150.00'), findsOneWidget);

    // Change product price afterwards and reopen receipt from Sales tab -> snapshot unchanged!
    await prodRepo.updateProduct(
      UpdateProductInput(
        shopId: snapshot.shopId,
        deviceId: snapshot.deviceId,
        userId: snapshot.activeUserId,
        productId: biscuit.id,
        name: 'Renamed Cracker',
        barcode: biscuit.barcode,
        categoryId: biscuit.categoryId,
        sellingPriceCents: 22000,
        costPriceCents: biscuit.costPriceCents,
        minStockMilli: biscuit.minStockMilli,
        unitType: biscuit.unitType,
      ),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(SalesReceiptsScreen.screenKey), findsOneWidget);

    await tester.tap(find.text('C1-20261226-0001'));
    await tester.pumpAndSettle();
    expect(find.text('Munchee Cream Cracker 190g'), findsOneWidget);
    expect(find.text('Rs. 850.00'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
