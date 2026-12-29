import 'dart:async';

import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_panel.dart';
import 'package:essy_pos_flutter/features/cart/presentation/sell_cart_workspace_screen.dart';
import 'package:essy_pos_flutter/features/categories/presentation/category_providers.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/adaptive_pos_scaffold.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_empty_error_state.dart';
import 'package:essy_pos_flutter/shared/widgets/essy_pos_app_bar.dart';
import 'package:essy_pos_flutter/shared/widgets/product_visual_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Stage 2 Design System & Stage 3.1 Sell Screen Redesign', () {
    test('design system exposes exact Stage 2 color palette tokens', () {
      expect(EssyColors.kadeEmeraldLight, const Color(0xFF0B6E4F));
      expect(EssyColors.darkGreen, const Color(0xFF064E3B));
      expect(EssyColors.accentOrangeLight, const Color(0xFFF97316));
      expect(EssyColors.backgroundLight, const Color(0xFFF8FAFC));
      expect(EssyColors.surfaceLight, const Color(0xFFFFFFFF));
      expect(EssyColors.inkPrimaryLight, const Color(0xFF111827));
      expect(EssyColors.inkSecondaryLight, const Color(0xFF64748B));
      expect(EssyColors.crispGreenLight, const Color(0xFF16A34A));
      expect(EssyColors.errorLight, const Color(0xFFDC2626));

      final light = EssyTheme.light();
      final dark = EssyTheme.dark();
      expect(light.scaffoldBackgroundColor, const Color(0xFFF8FAFC));
      expect(
        light.extension<EssyExtendedColors>()!.accentOrange,
        const Color(0xFFF97316),
      );
      expect(
        dark.extension<EssyExtendedColors>()!.darkGreen,
        const Color(0xFF064E3B),
      );
    });

    testWidgets(
      'Sell screen on standard phone: displays branding, shop/cashier banner, filters real categories, searches, adds to cart, and updates cart count & total',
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
            timeProvider.overrideWithValue(FixedTimeProvider(1766721600000)),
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

        // Clean white header with cashier avatar, shop name, offline status, and 2-col grid
        expect(find.byKey(SellCartWorkspaceScreen.screenKey), findsOneWidget);
        expect(find.byKey(EssyPosAppBar.cashierAvatarKey), findsOneWidget);
        expect(
            find.byKey(SellCartWorkspaceScreen.shopBannerKey), findsOneWidget);
        expect(find.text('Sampath Grocery & Stores'), findsOneWidget);
        expect(find.byType(ProductVisualBadge), findsWidgets);
        expect(
          find.byKey(SellCartWorkspaceScreen.categoryAllChipKey),
          findsOneWidget,
        );

        final grid = tester.widget<GridView>(
          find.byKey(SellCartWorkspaceScreen.productGridKey),
        );
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, 2);

        // Real database category filtering
        final categories =
            await container.read(activeShopCategoriesProvider.future);
        expect(categories, isNotEmpty);
        final biscuitsCategory = categories.firstWhere(
          (c) => c.name.toLowerCase().contains('biscuit'),
        );
        final biscuitsChip = find.byKey(
          SellCartWorkspaceScreen.categoryChipKey(biscuitsCategory.id),
        );
        await tester.scrollUntilVisible(
          biscuitsChip,
          120,
          scrollable: find.descendant(
            of: find.byKey(SellCartWorkspaceScreen.categoryListKey),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.ensureVisible(biscuitsChip);
        await tester.pumpAndSettle();
        await tester.tap(biscuitsChip);
        await tester.pumpAndSettle();

        expect(find.textContaining('Munchee'), findsWidgets);
        expect(find.text('Red Dhal (Mysore Parippu)'), findsNothing);

        // Return to All Items
        final allChip = find.byKey(SellCartWorkspaceScreen.categoryAllChipKey);
        await tester.scrollUntilVisible(
          allChip,
          -120,
          scrollable: find.descendant(
            of: find.byKey(SellCartWorkspaceScreen.categoryListKey),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.ensureVisible(allChip);
        await tester.pumpAndSettle();
        await tester.tap(allChip);
        await tester.pumpAndSettle();

        // Search by product name ("parippu") and one-tap Add to Cart
        await tester.enterText(
          find.byKey(SellCartWorkspaceScreen.searchFieldKey),
          'parippu',
        );
        await tester.pumpAndSettle();

        final snapshot =
            (await container.read(shopFoundationBootstrapProvider.future))!;
        final dhal =
            (await container.read(productRepositoryProvider).findByExactBarcode(
                  shopId: snapshot.shopId,
                  barcode: '8901001000028',
                ))!;
        await tester
            .tap(find.byKey(SellCartWorkspaceScreen.productCardKey(dhal.id)));
        await tester.pumpAndSettle();

        // Cart count & exact LKR total update immediately on mobile tab and bottom dock
        expect(find.text('Cart (1)'), findsWidgets);
        expect(find.text('Rs. 310.00'), findsWidgets);
        expect(
          find.byKey(SellCartWorkspaceScreen.openCartDockButtonKey),
          findsOneWidget,
        );

        // Tap dock button -> opens CartPanel
        await tester.tap(
          find.byKey(SellCartWorkspaceScreen.openCartDockButtonKey),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(CartPanel.panelKey), findsOneWidget);

        // Return to catalog and search non-existent product -> Empty catalog state
        await tester
            .tap(find.byKey(SellCartWorkspaceScreen.mobileCatalogTabKey));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(SellCartWorkspaceScreen.searchFieldKey),
          'nonexistent-item-xyz-999',
        );
        await tester.pumpAndSettle();
        expect(find.byType(EssyEmptyErrorState), findsOneWidget);
        expect(
            find.text('No matching products found offline.'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'Sell screen responsive layout: 360dp phone uses 2 columns with zero overflow and 1280dp tablet uses side-by-side grid + CartPanel',
      (tester) async {
        // 1. Small 360dp phone at 1.3x text scale
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final dbSmall = EssyPosDatabase.inMemory();
        addTearDown(dbSmall.close);
        final containerSmall = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(dbSmall),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            timeProvider.overrideWithValue(FixedTimeProvider(1766721600000)),
            secureCredentialStoreProvider
                .overrideWithValue(InMemorySecureCredentialStore()),
          ],
        );
        addTearDown(containerSmall.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: containerSmall,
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

        expect(
          find.byKey(AdaptivePosScaffold.mobileNavigationBarKey),
          findsOneWidget,
        );
        final smallGrid = tester.widget<GridView>(
          find.byKey(SellCartWorkspaceScreen.productGridKey),
        );
        final smallDelegate =
            smallGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(smallDelegate.crossAxisCount, 2);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);

        // 2. Tablet/Desktop 1280x800 -> NavigationRail + two-pane Catalog & CartPanel
        tester.view.physicalSize = const Size(1280, 800);
        final dbTablet = EssyPosDatabase.inMemory();
        addTearDown(dbTablet.close);
        final containerTablet = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(dbTablet),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            timeProvider.overrideWithValue(FixedTimeProvider(1766721600000)),
            secureCredentialStoreProvider
                .overrideWithValue(InMemorySecureCredentialStore()),
          ],
        );
        addTearDown(containerTablet.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: containerTablet,
            child: const EssyPosApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(AdaptivePosScaffold.desktopNavigationRailKey),
          findsOneWidget,
        );
        expect(
            find.byKey(SellCartWorkspaceScreen.productGridKey), findsOneWidget);
        expect(find.byKey(CartPanel.panelKey), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'Sell screen renders loading and retryable error states cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        // 1. Loading state
        final pendingBootstrap = Completer<ShopFoundationSnapshot?>();
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('loading_scope'),
            overrides: [
              shopFoundationBootstrapProvider
                  .overrideWith((_) => pendingBootstrap.future),
            ],
            child: MaterialApp(
              theme: EssyTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const SellCartWorkspaceScreen(),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byType(EssyEmptyErrorState), findsOneWidget);

        // 2. Error state with retry button
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('error_scope'),
            overrides: [
              shopFoundationBootstrapProvider.overrideWith(
                (_) => Future<ShopFoundationSnapshot?>.error(
                  Exception('Simulated DB error'),
                ),
              ),
            ],
            child: MaterialApp(
              theme: EssyTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const SellCartWorkspaceScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(find.byType(EssyEmptyErrorState), findsOneWidget);
        expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
      },
    );
  });
}
