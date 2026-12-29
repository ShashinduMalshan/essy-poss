import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_panel.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/cart/presentation/sell_cart_workspace_screen.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/cash_checkout_dialog.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/receipt_detail_screen.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedClock extends SystemTimeProvider {
  _FixedClock(this._epochMs);
  final int _epochMs;

  @override
  int nowEpochMs() => _epochMs;
}

void main() {
  group('Pilot UI Defect Repair Regression Suite (DEF-PILOT-01 & DEF-PILOT-02)',
      () {
    testWidgets(
      'DEF-PILOT-01 (Mobile 411x914): Completing sale and tapping Next Customer closes mobile cart overlay, keeps cart empty, and lets cashier start a new sale immediately',
      (tester) async {
        // Galaxy A32 logical viewport: 1080/2.625 x 2400/2.625 ≈ 411x914
        tester.view.physicalSize = const Size(411, 914);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = EssyPosDatabase.inMemory();
        final clock = _FixedClock(1766800000000);
        final store = InMemorySecureCredentialStore();
        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const EssyPosApp(),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Add first product and open mobile cart overlay
        final products = await container.read(filteredProductsProvider.future);
        final firstProduct = products.first;
        await tester.tap(
          find.byKey(SellCartWorkspaceScreen.productCardKey(firstProduct.id)),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(SellCartWorkspaceScreen.openCartDockButtonKey),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(CartPanel.panelKey), findsOneWidget);
        expect(container.read(mobileCartOverlayVisibleProvider), isTrue);

        // 2. Open Cash Payment dialog and verify DEF-PILOT-02 keypad visibility at 411x914
        await tester.tap(find.byKey(CartPanel.checkoutButtonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(CashCheckoutDialog.dialogKey), findsOneWidget);

        // Every keypad button including bottom row ('00', '0', 'back') must be
        // >= 48dp tall and strictly above the pinned Complete Sale CTA without scrolling.
        final completeBtnRect = tester.getRect(
          find.byKey(CashCheckoutDialog.completeSaleButtonKey),
        );
        for (final label in [
          '1',
          '2',
          '3',
          '4',
          '5',
          '6',
          '7',
          '8',
          '9',
          '00',
          '0',
          'back',
        ]) {
          final keyFinder = find.byKey(Key('checkout_keypad_$label'));
          expect(keyFinder, findsOneWidget);
          final rect = tester.getRect(keyFinder);
          expect(rect.height, greaterThanOrEqualTo(48.0));
          expect(
            rect.bottom,
            lessThanOrEqualTo(completeBtnRect.top),
            reason: 'Keypad key "$label" must not be clipped behind footer',
          );
        }

        // Verify keypad tapping works on bottom row ('5', '00' -> Rs. 500)
        await tester.tap(find.byKey(const Key('checkout_keypad_5')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('checkout_keypad_00')));
        await tester.pump();
        await tester.tap(find.byKey(CashCheckoutDialog.denomButtonKey(100000)));
        await tester.pumpAndSettle();

        // 3. Complete sale -> Receipt screen
        await tester.tap(find.byKey(CashCheckoutDialog.completeSaleButtonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(ReceiptDetailScreen.screenKey), findsOneWidget);

        // 4. Tap "+ Next Customer" -> MUST land directly on Sell catalog, NOT empty CartPanel!
        final nextBtn = find.byKey(ReceiptDetailScreen.newSaleButtonKey);
        await tester.ensureVisible(nextBtn);
        await tester.tap(nextBtn);
        await tester.pumpAndSettle();

        expect(container.read(mobileCartOverlayVisibleProvider), isFalse);
        expect(find.byKey(CartPanel.panelKey), findsNothing);
        expect(
          find.byKey(SellCartWorkspaceScreen.productGridKey),
          findsOneWidget,
        );

        // 5. Previous cart items must not reappear
        final emptyCart = await container.read(activeCartProvider.future);
        expect(emptyCart.isEmpty, isTrue);

        // 6. Cashier can start a new sale immediately
        await tester.tap(
          find.byKey(SellCartWorkspaceScreen.productCardKey(firstProduct.id)),
        );
        await tester.pumpAndSettle();
        final newCart = await container.read(activeCartProvider.future);
        expect(newCart.itemCount, 1);
      },
    );

    testWidgets(
      'DEF-PILOT-01 (Tablet/Desktop 1280x800): Two-pane Sell + Cart behavior remains unchanged after checkout and Next Customer',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = EssyPosDatabase.inMemory();
        final clock = _FixedClock(1766800000000);
        final store = InMemorySecureCredentialStore();
        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const EssyPosApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Both catalog grid and CartPanel visible side-by-side
        expect(
          find.byKey(SellCartWorkspaceScreen.productGridKey),
          findsOneWidget,
        );
        expect(find.byKey(CartPanel.panelKey), findsOneWidget);

        final products = await container.read(filteredProductsProvider.future);
        await tester.tap(
          find.byKey(SellCartWorkspaceScreen.productCardKey(products.first.id)),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(CartPanel.checkoutButtonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(CashCheckoutDialog.completeSaleButtonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(ReceiptDetailScreen.screenKey), findsOneWidget);

        await tester.tap(find.byKey(ReceiptDetailScreen.newSaleButtonKey));
        await tester.pumpAndSettle();

        // Side-by-side catalog and empty CartPanel both remain visible on tablet
        expect(
          find.byKey(SellCartWorkspaceScreen.productGridKey),
          findsOneWidget,
        );
        expect(find.byKey(CartPanel.panelKey), findsOneWidget);
      },
    );

    testWidgets(
      'DEF-PILOT-02 (Compact 360x640): CashCheckoutDialog renders cleanly without overflow and keeps Complete Sale CTA pinned and tappable',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = EssyPosDatabase.inMemory();
        final clock = _FixedClock(1766800000000);
        final store = InMemorySecureCredentialStore();
        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const EssyPosApp(),
          ),
        );
        await tester.pumpAndSettle();

        final products = await container.read(filteredProductsProvider.future);
        await tester.tap(
          find.byKey(SellCartWorkspaceScreen.productCardKey(products.first.id)),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(SellCartWorkspaceScreen.openCartDockButtonKey),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(CartPanel.checkoutButtonKey));
        await tester.pumpAndSettle();

        // Zero layout overflow on 360x640, Complete Sale CTA is visible and tappable
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(CashCheckoutDialog.completeSaleButtonKey),
          findsOneWidget,
        );
        await tester.tap(find.byKey(CashCheckoutDialog.completeSaleButtonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(ReceiptDetailScreen.screenKey), findsOneWidget);
      },
    );
  });
}
