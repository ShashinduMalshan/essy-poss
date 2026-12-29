import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/localization/locale_controller.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_overview_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/low_stock_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/receive_stock_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/stock_adjustment_screen.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/stock_movement_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'navigates inventory overview, receive stock, adjust stock, low-stock, and movement history in English, Sinhala, and Tamil without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 720);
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
            DateTime.utc(2026, 12, 26, 4, 30, 0).millisecondsSinceEpoch,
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

    // Navigate to Stock tab -> InventoryOverviewScreen
    await tester.tap(find.text('Stock'));
    await tester.pumpAndSettle();
    expect(find.byKey(InventoryOverviewScreen.screenKey), findsOneWidget);

    // Open Receive Stock screen
    await tester.tap(find.byKey(InventoryOverviewScreen.receiveStockActionKey));
    await tester.pumpAndSettle();
    expect(find.byKey(ReceiveStockScreen.screenKey), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Stock Adjustment screen
    await tester.tap(find.byKey(InventoryOverviewScreen.adjustStockActionKey));
    await tester.pumpAndSettle();
    expect(find.byKey(StockAdjustmentScreen.screenKey), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Low Stock screen
    await tester.tap(find.byKey(InventoryOverviewScreen.lowStockActionKey));
    await tester.pumpAndSettle();
    expect(find.byKey(LowStockScreen.screenKey), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Movement History screen
    await tester.tap(find.byKey(InventoryOverviewScreen.historyActionKey));
    await tester.pumpAndSettle();
    expect(find.byKey(StockMovementHistoryScreen.screenKey), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Verify Sinhala and Tamil render cleanly on 360dp width without overflow
    container
        .read(localeControllerProvider.notifier)
        .setLocale(EssyLocales.sinhala);
    await tester.pumpAndSettle();
    expect(find.byKey(InventoryOverviewScreen.screenKey), findsOneWidget);
    expect(tester.takeException(), isNull);

    container
        .read(localeControllerProvider.notifier)
        .setLocale(EssyLocales.tamil);
    await tester.pumpAndSettle();
    expect(find.byKey(InventoryOverviewScreen.screenKey), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
