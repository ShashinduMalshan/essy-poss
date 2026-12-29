import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/localization/generated/app_localizations.dart';
import 'package:essy_pos_flutter/app/localization/locale_controller.dart';
import 'package:essy_pos_flutter/app/theme/essy_colors.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/app/theme/theme_mode_controller.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/cart/presentation/sell_cart_workspace_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_overview_screen.dart';
import 'package:essy_pos_flutter/features/products/presentation/products_screen.dart';
import 'package:essy_pos_flutter/features/sales/presentation/sales_receipts_screen.dart';
import 'package:essy_pos_flutter/shared/widgets/adaptive_pos_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EssyTheme Material 3 design system', () {
    test(
        'configures Kade Emerald primary, Harvest Amber secondary, tabular figures, and touch targets',
        () {
      final light = EssyTheme.light();
      final dark = EssyTheme.dark();

      expect(light.useMaterial3, isTrue);
      expect(light.colorScheme.primary, EssyColors.kadeEmeraldLight);
      expect(light.colorScheme.secondary, EssyColors.harvestAmberLight);
      expect(light.colorScheme.tertiary, EssyColors.slateTealLight);

      expect(dark.useMaterial3, isTrue);
      expect(dark.colorScheme.primary, EssyColors.kadeEmeraldDark);
      expect(dark.colorScheme.secondary, EssyColors.harvestAmberDark);

      final spacing = light.extension<EssySpacing>()!;
      expect(spacing.minTouchTarget, 48.0);
      expect(spacing.primaryButtonHeight, 54.0);

      final extLight = light.extension<EssyExtendedColors>()!;
      expect(extLight.success, EssyColors.crispGreenLight);
      expect(extLight.warning, EssyColors.harvestAmberLight);

      expect(
        light.textTheme.displaySmall!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(
        light.textTheme.titleMedium!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });
  });

  group('Adaptive GoRouter navigation, bootstrap, and trilingual localization',
      () {
    ProviderScope buildTestApp({
      required EssyPosDatabase database,
      List<Override> extraOverrides = const <Override>[],
    }) {
      return ProviderScope(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(database),
          seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
          timeProvider.overrideWithValue(
            FixedTimeProvider(1766721600000),
          ),
          ...extraOverrides,
        ],
        child: const EssyPosApp(),
      );
    }

    testWidgets(
        'launches on Sell primary screen with mobile bottom NavigationBar (< 720dp) and switches all 5 tabs',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = EssyPosDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(buildTestApp(database: db));
      await tester.pumpAndSettle();

      expect(find.byKey(AdaptivePosScaffold.mobileNavigationBarKey),
          findsOneWidget);
      expect(find.byKey(AdaptivePosScaffold.desktopNavigationRailKey),
          findsNothing);

      // Sell is the primary initial destination
      expect(find.byKey(SellCartWorkspaceScreen.screenKey), findsOneWidget);

      await tester.tap(find.text('Products'));
      await tester.pumpAndSettle();
      expect(find.byKey(ProductsScreen.screenKey), findsOneWidget);

      await tester.tap(find.text('Stock'));
      await tester.pumpAndSettle();
      expect(find.byKey(InventoryOverviewScreen.screenKey), findsOneWidget);

      await tester.tap(find.text('Sales'));
      await tester.pumpAndSettle();
      expect(find.byKey(SalesReceiptsScreen.screenKey), findsOneWidget);

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('phase1_placeholder_more')), findsOneWidget);

      // Unmount tree and flush Drift StreamQueryStore cleanup timer before test invariants check
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'upgrades automatically to desktop NavigationRail when viewport width >= 720dp',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = EssyPosDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(buildTestApp(database: db));
      await tester.pumpAndSettle();

      expect(find.byKey(AdaptivePosScaffold.desktopNavigationRailKey),
          findsOneWidget);
      expect(
          find.byKey(AdaptivePosScaffold.mobileNavigationBarKey), findsNothing);
      expect(find.byKey(SellCartWorkspaceScreen.screenKey), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets(
        'resolves English, Sinhala, and Tamil ARB resources and survives 1.3x text scaling on 360dp screen without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // Verify ARB resource resolution directly across all 3 locales
      final l10nEn = lookupAppLocalizations(EssyLocales.english);
      final l10nSi = lookupAppLocalizations(EssyLocales.sinhala);
      final l10nTa = lookupAppLocalizations(EssyLocales.tamil);

      expect(l10nEn.navSell, 'Sell');
      expect(l10nSi.navSell, 'විකුණුම්');
      expect(l10nTa.navSell, 'விற்பனை');
      expect(l10nSi.currencyPrefix, 'රු.');
      expect(l10nTa.currencyPrefix, 'ரூ.');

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

      // Navigate to More and switch language to Sinhala, then Tamil, and toggle Dark theme
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      final siButton = find.byKey(const Key('locale_btn_si'));
      await tester.ensureVisible(siButton);
      await tester.pumpAndSettle();

      // Verify >= 48dp touch targets on language buttons
      expect(
        tester.getSize(siButton).height,
        greaterThanOrEqualTo(48.0),
      );

      await tester.tap(siButton);
      await tester.pumpAndSettle();
      expect(find.text('විකුණුම්'), findsOneWidget);
      expect(find.text('භාණ්ඩ'), findsOneWidget);

      // Visit every tab in Sinhala at 1.3x text scale to verify zero layout overflow
      for (final navLabel in <String>[
        'විකුණුම්',
        'භාණ්ඩ',
        'තොග',
        'බිල්පත්',
        'තවත්'
      ]) {
        await tester.tap(find.text(navLabel).last);
        await tester.pumpAndSettle();
      }

      final taButton = find.byKey(const Key('locale_btn_ta'));
      await tester.ensureVisible(taButton);
      await tester.pumpAndSettle();
      await tester.tap(taButton);
      await tester.pumpAndSettle();
      expect(find.text('விற்பனை'), findsOneWidget);
      expect(find.text('பொருட்கள்'), findsOneWidget);

      // Visit every tab in Tamil at 1.3x text scale to verify zero layout overflow
      for (final navLabel in <String>[
        'விற்பனை',
        'பொருட்கள்',
        'இருப்பு',
        'பில்கள்',
        'மேலும்'
      ]) {
        await tester.tap(find.text(navLabel).last);
        await tester.pumpAndSettle();
      }

      final darkButton = find.byKey(const Key('theme_btn_dark'));
      await tester.ensureVisible(darkButton);
      await tester.pumpAndSettle();
      await tester.tap(darkButton);
      await tester.pumpAndSettle();
      expect(container.read(themeModeControllerProvider), ThemeMode.dark);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
