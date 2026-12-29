import 'dart:io';

import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_panel.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/cart/presentation/sell_cart_workspace_screen.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/cash_checkout_dialog.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/receipt_detail_screen.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Stage 3.2 — Cart, Payment, and Receipt UI Redesign', () {
    testWidgets(
      'Cart quantity updates, item removal, exact integer totals, insufficient cash, exact payment, change calculation, receipt rendering, and New Sale return',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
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
                DateTime.utc(2026, 12, 26, 5, 15, 0).millisecondsSinceEpoch,
              ),
            ),
            secureCredentialStoreProvider
                .overrideWithValue(InMemorySecureCredentialStore()),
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

        final snap =
            (await container.read(shopFoundationBootstrapProvider.future))!;
        final prodRepo = container.read(productRepositoryProvider);
        final biscuit = (await prodRepo.findByExactBarcode(
          shopId: snap.shopId,
          barcode: '4791016001190', // Rs. 170.00
        ))!;
        final dhal = (await prodRepo.findByExactBarcode(
          shopId: snap.shopId,
          barcode: '8901001000028', // Rs. 310.00
        ))!;

        await container.read(cartControllerProvider).addProduct(biscuit.id);
        await container.read(cartControllerProvider).addProduct(dhal.id);
        await tester.pumpAndSettle();

        // Open Cart on phone via orange dock button
        await tester.tap(
          find.byKey(SellCartWorkspaceScreen.openCartDockButtonKey),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(CartPanel.panelKey), findsOneWidget);

        // Initial total: 170.00 + 310.00 = Rs. 480.00
        expect(find.byKey(CartPanel.subtotalTextKey), findsOneWidget);
        expect(find.text('Rs. 480.00'), findsWidgets);

        // Increment biscuit -> 2 * 170.00 + 310.00 = Rs. 650.00
        await tester.tap(find.byKey(Key('cart_inc_${biscuit.id}')));
        await tester.pumpAndSettle();
        expect(find.text('Rs. 650.00'), findsWidgets);

        // Decrement biscuit -> back to Rs. 480.00
        await tester.tap(find.byKey(Key('cart_dec_${biscuit.id}')));
        await tester.pumpAndSettle();
        expect(find.text('Rs. 480.00'), findsWidgets);

        // Remove dhal -> total becomes Rs. 170.00
        await tester.tap(find.byKey(Key('cart_remove_${dhal.id}')));
        await tester.pumpAndSettle();
        expect(find.byKey(Key('cart_item_${dhal.id}')), findsNothing);
        expect(find.text('Rs. 170.00'), findsWidgets);

        // Open Payment Dialog via orange Proceed button
        await tester.tap(find.byKey(CartPanel.checkoutButtonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(CashCheckoutDialog.dialogKey), findsOneWidget);

        // Insufficient cash (Rs. 100.00 < Rs. 170.00) -> shortfall Rs. 70.00 & Complete button disabled
        await tester.enterText(
          find.byKey(CashCheckoutDialog.cashInputKey),
          '100',
        );
        await tester.pumpAndSettle();
        expect(find.text('Rs. 70.00'), findsWidgets);
        final disabledBtn = tester.widget<FilledButton>(
          find.byKey(CashCheckoutDialog.completeSaleButtonKey),
        );
        expect(disabledBtn.onPressed, isNull);

        // Tap Exact -> Rs. 0.00 change & Complete button enabled
        await tester.tap(find.byKey(CashCheckoutDialog.exactCashButtonKey));
        await tester.pumpAndSettle();
        expect(find.text('Rs. 0.00'), findsWidgets);
        final enabledExactBtn = tester.widget<FilledButton>(
          find.byKey(CashCheckoutDialog.completeSaleButtonKey),
        );
        expect(enabledExactBtn.onPressed, isNotNull);

        // Tap Rs. 500.00 quick denomination -> Change Rs. 330.00
        await tester.tap(find.byKey(CashCheckoutDialog.denomButtonKey(50000)));
        await tester.pumpAndSettle();
        expect(find.text('Rs. 330.00'), findsOneWidget);

        // Complete Cash Sale -> opens redesigned ReceiptDetailScreen
        await tester.tap(find.byKey(CashCheckoutDialog.completeSaleButtonKey));
        await tester.pumpAndSettle();

        expect(find.byKey(ReceiptDetailScreen.screenKey), findsOneWidget);
        expect(find.text('Sampath Grocery & Stores'), findsOneWidget);
        expect(find.textContaining('C1-20261226-0001'), findsOneWidget);
        expect(find.text('Munchee Cream Cracker 190g'), findsOneWidget);
        expect(find.text('Rs. 170.00'), findsWidgets);
        expect(find.text('Rs. 500.00'), findsOneWidget);
        expect(find.text('Rs. 330.00'), findsOneWidget);

        // Tap New Sale button -> navigates cleanly back to /sell
        await tester.ensureVisible(
          find.byKey(ReceiptDetailScreen.newSaleButtonKey),
        );
        await tester.tap(find.byKey(ReceiptDetailScreen.newSaleButtonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(SellCartWorkspaceScreen.screenKey), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    test(
      'Duplicate checkout prevention and interrupted checkout recovery return original immutable receipt without creating duplicate sales',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('essy_stage32_recovery_');
        addTearDown(() async {
          if (tempDir.existsSync()) {
            await tempDir.delete(recursive: true);
          }
        });
        final dbFile = File(p.join(tempDir.path, 'stage32_checkout.db'));
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 6, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        late String committedSaleId;
        late String persistedToken;

        // Session 1: Duplicate tap protection + simulated interruption before UI clears session
        final db1 = EssyPosDatabase.openFileSync(dbFile);
        final c1 = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db1),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
          ],
        );
        try {
          final snap = (await c1.read(shopFoundationBootstrapProvider.future))!;
          await c1
              .read(authSessionControllerProvider.notifier)
              .initializeSession(shopId: snap.shopId, deviceId: snap.deviceId);
          final biscuit =
              (await c1.read(productRepositoryProvider).findByExactBarcode(
                    shopId: snap.shopId,
                    barcode: '4791016001190',
                  ))!;

          await c1.read(cartControllerProvider).addProduct(biscuit.id);

          // 1. Duplicate checkout prevention: simultaneous double tap creates exactly 1 sale
          final ctrl1 = c1.read(checkoutControllerProvider.notifier);
          final tap1 = ctrl1.submitCashCheckout(cashReceivedCents: 20000);
          final tap2 = ctrl1.submitCashCheckout(cashReceivedCents: 20000);
          final results = await Future.wait([tap1, tap2]);
          expect(results[0], isA<PosSuccess<CheckoutResult>>());
          expect(results[1], isNull);
          expect((await db1.select(db1.sales).get()).length, 1);

          // 2. Simulate interrupted checkout: commit sale via repository with persisted token
          //    while checkout_sessions still holds that token (crash right after SQLite commit)
          await c1.read(cartControllerProvider).addProduct(biscuit.id);
          persistedToken = (await ctrl1.ensureSessionToken())!;
          final session = c1.read(authenticatedSessionContextProvider)!;
          final directCommit =
              await c1.read(completeCashSaleUseCaseProvider).execute(
                    context: AuthenticatedCheckoutContext(
                      shopId: session.shopId,
                      deviceId: session.deviceId,
                      cashierId: session.userId,
                    ),
                    request: CheckoutRequest(
                      clientTransactionId: persistedToken,
                      cashReceivedCents: 50000,
                    ),
                  );
          committedSaleId =
              (directCommit as PosSuccess<CheckoutResult>).data.receipt.saleId;
          expect((await db1.select(db1.sales).get()).length, 2);
        } finally {
          c1.dispose();
          await db1.close();
        }

        // Session 2: Cold restart -> recoverPendingCheckout returns the original receipt with zero duplicate sales
        final db2 = EssyPosDatabase.openFileSync(dbFile);
        final c2 = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db2),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
          ],
        );
        try {
          final snap2 =
              (await c2.read(shopFoundationBootstrapProvider.future))!;
          await c2
              .read(authSessionControllerProvider.notifier)
              .initializeSession(
                shopId: snap2.shopId,
                deviceId: snap2.deviceId,
              );

          final recovered = await c2
              .read(checkoutControllerProvider.notifier)
              .recoverPendingCheckout();
          expect(recovered, isNotNull);
          expect(recovered!.receipt.saleId, committedSaleId);
          expect(recovered.receipt.cashReceivedCents, 50000);
          expect(recovered.receipt.changeGivenCents, 33000);
          expect((await db2.select(db2.sales).get()).length, 2);
        } finally {
          c2.dispose();
          await db2.close();
        }
      },
    );
  });
}
