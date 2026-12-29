import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/theme/essy_theme.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/cart/presentation/sell_cart_workspace_screen.dart';
import 'package:essy_pos_flutter/features/categories/presentation/category_providers.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:essy_pos_flutter/shared/widgets/product_visual_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _ControllableClock extends SystemTimeProvider {
  _ControllableClock(this._epochMs);

  int _epochMs;

  void advanceMs(int deltaMs) => _epochMs += deltaMs;

  @override
  int nowEpochMs() => _epochMs;
}

/// Counting subclass of [DriftProductRepository] to verify exact stream
/// subscription counts across pointer activity, cart updates, and filters.
class _CountingProductRepository extends DriftProductRepository {
  _CountingProductRepository({
    required super.database,
    required super.timeProvider,
  });

  int watchProductsCalls = 0;

  @override
  Stream<List<ProductModel>> watchProducts({
    required String shopId,
    required ProductSearchFilter filter,
  }) {
    watchProductsCalls++;
    return super.watchProducts(shopId: shopId, filter: filter);
  }
}

void main() {
  group('Essy POS Freezing & Stream Stability Regression Suite', () {
    test(
      '1–3. Repeated pointer activity does not rebuild identity providers, resets inactivity timeout, and respects 15s SQLite throttle',
      () async {
        final db = EssyPosDatabase.inMemory();
        final clock = _ControllableClock(1766800000000);
        final store = InMemorySecureCredentialStore();
        final countingRepo = _CountingProductRepository(
          database: db,
          timeProvider: clock,
        );

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            productRepositoryProvider.overrideWithValue(countingRepo),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });

        await container
            .read(authSessionControllerProvider.notifier)
            .initializeSession(
              shopId: snap.shopId,
              deviceId: snap.deviceId,
            );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.authenticated,
        );

        // Subscribe to identity-dependent providers
        var cartScopeBuilds = 0;
        var checkoutCtxBuilds = 0;
        var categoryStreamEvents = 0;

        container.listen(activeCartScopeProvider, (_, __) => cartScopeBuilds++);
        container.listen(
          authenticatedCheckoutContextProvider,
          (_, __) => checkoutCtxBuilds++,
        );
        container.listen(
          activeShopCategoriesProvider,
          (_, __) => categoryStreamEvents++,
        );
        final queryKey = SellCatalogQuery(shopId: snap.shopId);
        final sub = container.listen(
          sellCatalogProductsProvider(queryKey),
          (_, __) {},
        );
        addTearDown(sub.close);

        await container.read(sellCatalogProductsProvider(queryKey).future);
        await container.read(activeShopCategoriesProvider.future);
        final initialWatchCalls = countingRepo.watchProductsCalls;
        final initialCategoryEvents = categoryStreamEvents;

        final authController =
            container.read(authSessionControllerProvider.notifier);

        // Fire 10 rapid pointer activity events within the 15s throttle window
        for (var i = 0; i < 10; i++) {
          clock.advanceMs(1000);
          final persisted = await authController.recordUserActivity();
          expect(persisted, isFalse);
        }

        // Identity providers and SQLite streams must NOT rebuild or re-subscribe
        expect(cartScopeBuilds, 0);
        expect(checkoutCtxBuilds, 0);
        expect(countingRepo.watchProductsCalls, initialWatchCalls);
        expect(categoryStreamEvents, initialCategoryEvents);

        // Advance past the 15s throttle (total 20s since start) -> persists to SQLite
        clock.advanceMs(10000);
        final persistedAfterThrottle =
            await authController.recordUserActivity();
        expect(persistedAfterThrottle, isTrue);

        // Verify SQLite auth_sessions.last_activity_epoch_ms updated accurately
        final persistedRow = await (db.select(db.authSessions)
              ..where((t) => t.deviceId.equals(snap.deviceId)))
            .getSingle();
        expect(persistedRow.lastActivityEpochMs, clock.nowEpochMs());

        // Even after a persisted timestamp update, identity-scoped streams stay stable!
        expect(cartScopeBuilds, 0);
        expect(checkoutCtxBuilds, 0);
        expect(countingRepo.watchProductsCalls, initialWatchCalls);

        // Inactivity timeout reset verification:
        // Default lock timeout is 300s. Advance 200s, record activity, advance 200s -> still unlocked!
        clock.advanceMs(200 * 1000);
        expect(await authController.recordUserActivity(), isTrue);
        clock.advanceMs(200 * 1000);
        expect(await authController.checkInactivityNow(), isFalse);
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.authenticated,
        );

        // Advance another 105s (total 305s since last activity) -> auto-locks!
        clock.advanceMs(105 * 1000);
        expect(await authController.checkInactivityNow(), isTrue);
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.locked,
        );
      },
    );

    test(
      '4–7. Sell catalog stream stays stable across cart updates, updates on search/category changes, and blocks cross-shop access',
      () async {
        final db = EssyPosDatabase.inMemory();
        final clock = _ControllableClock(1766800000000);
        final store = InMemorySecureCredentialStore();
        final countingRepo = _CountingProductRepository(
          database: db,
          timeProvider: clock,
        );

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            productRepositoryProvider.overrideWithValue(countingRepo),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });

        await container
            .read(authSessionControllerProvider.notifier)
            .initializeSession(
              shopId: snap.shopId,
              deviceId: snap.deviceId,
            );

        final defaultKey = SellCatalogQuery(shopId: snap.shopId);
        final defaultSub = container.listen(
          sellCatalogProductsProvider(defaultKey),
          (_, __) {},
        );
        addTearDown(defaultSub.close);

        final initialProducts = await container
            .read(sellCatalogProductsProvider(defaultKey).future);
        expect(initialProducts, isNotEmpty);
        expect(countingRepo.watchProductsCalls, 1);

        // Mutate cart multiple times (add, increase, decrease)
        final firstProduct = initialProducts.first;
        await container
            .read(cartControllerProvider)
            .addProduct(firstProduct.id);
        await container
            .read(cartControllerProvider)
            .increaseQuantity(firstProduct.id);
        await container
            .read(cartControllerProvider)
            .decreaseQuantity(firstProduct.id);

        // Catalog stream MUST NOT be recreated during cart updates
        expect(countingRepo.watchProductsCalls, 1);

        // Search change creates a dedicated filtered stream
        final searchKey = SellCatalogQuery(
          shopId: snap.shopId,
          query: 'Munchee',
        );
        final searchSub = container.listen(
          sellCatalogProductsProvider(searchKey),
          (_, __) {},
        );
        addTearDown(searchSub.close);
        final searchResults =
            await container.read(sellCatalogProductsProvider(searchKey).future);
        expect(searchResults, isNotEmpty);
        expect(
          searchResults.every((p) => p.name.toLowerCase().contains('munchee')),
          isTrue,
        );
        expect(countingRepo.watchProductsCalls, 2);

        // Category change creates a dedicated category-filtered stream
        final categories =
            await container.read(activeShopCategoriesProvider.future);
        final targetCategory = categories.first;
        final catKey = SellCatalogQuery(
          shopId: snap.shopId,
          categoryId: targetCategory.id,
        );
        final catSub = container.listen(
          sellCatalogProductsProvider(catKey),
          (_, __) {},
        );
        addTearDown(catSub.close);
        final catResults =
            await container.read(sellCatalogProductsProvider(catKey).future);
        expect(
          catResults.every((p) => p.categoryId == targetCategory.id),
          isTrue,
        );
        expect(countingRepo.watchProductsCalls, 3);

        // Cross-shop isolation: querying another shopId must NEVER call watchProducts
        const foreignKey = SellCatalogQuery(shopId: 'foreign-shop-id');
        final foreignSub = container.listen(
          sellCatalogProductsProvider(foreignKey),
          (_, __) {},
        );
        addTearDown(foreignSub.close);
        expect(countingRepo.watchProductsCalls, 3);
      },
    );

    testWidgets(
      '8. Tapping a product on Sell screen adds to cart without loading flash or unmounting grid, even during bootstrap refresh',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = EssyPosDatabase.inMemory();
        final clock = _ControllableClock(1766800000000);
        final store = InMemorySecureCredentialStore();
        final countingRepo = _CountingProductRepository(
          database: db,
          timeProvider: clock,
        );

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            productRepositoryProvider.overrideWithValue(countingRepo),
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

        expect(find.byKey(SellCartWorkspaceScreen.screenKey), findsOneWidget);
        expect(
            find.byKey(SellCartWorkspaceScreen.productGridKey), findsOneWidget);

        // Read target product BEFORE capturing watchProductsCalls baseline
        final products = await container.read(filteredProductsProvider.future);
        final targetProduct = products.first;
        final cardFinder = find
            .byKey(SellCartWorkspaceScreen.productCardKey(targetProduct.id));
        expect(cardFinder, findsOneWidget);

        final callsBeforeTap = countingRepo.watchProductsCalls;

        await tester.tap(cardFinder);
        await tester.pump(); // Immediate frame right after tap
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
            find.byKey(SellCartWorkspaceScreen.productGridKey), findsOneWidget);

        await tester.pumpAndSettle();
        expect(countingRepo.watchProductsCalls, callsBeforeTap);
        final cart = await container.read(activeCartProvider.future);
        expect(cart.itemCount, 1);

        // Invalidating shopFoundationBootstrapProvider while authenticated must NOT
        // block the Sell screen with a loading indicator (Stage 3).
        container.invalidate(shopFoundationBootstrapProvider);
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
            find.byKey(SellCartWorkspaceScreen.productGridKey), findsOneWidget);
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      '9. Step 1: Updating one product cart quantity updates only its control and cart dock without rebuilding Sell GridView or untouched product cards',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = EssyPosDatabase.inMemory();
        final clock = _ControllableClock(1766800000000);
        final store = InMemorySecureCredentialStore();
        final countingRepo = _CountingProductRepository(
          database: db,
          timeProvider: clock,
        );

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            productRepositoryProvider.overrideWithValue(countingRepo),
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
        expect(products.length, greaterThanOrEqualTo(2));
        final productA = products[0];
        final productB = products[1];

        // Capture exact GridView and untouched Product B widget instances before cart mutations
        final gridWidgetBefore = tester.widget<GridView>(
          find.byKey(SellCartWorkspaceScreen.productGridKey),
        );
        final untouchedCardBefore = tester.widget<InkWell>(
          find.byKey(SellCartWorkspaceScreen.productCardKey(productB.id)),
        );
        final watchCallsBefore = countingRepo.watchProductsCalls;

        // Tap Product A twice -> qty becomes 2, cart dock updates immediately
        final cardAFinder =
            find.byKey(SellCartWorkspaceScreen.productCardKey(productA.id));
        await tester.tap(cardAFinder);
        await tester.pumpAndSettle();
        await tester.tap(cardAFinder);
        await tester.pumpAndSettle();

        // Cart dock updated immediately with item count and exact subtotal
        expect(
          find.byKey(SellCartWorkspaceScreen.openCartDockButtonKey),
          findsOneWidget,
        );
        final cart = await container.read(activeCartProvider.future);
        expect(cart.itemCount, 1);
        expect(cart.items.first.quantityMilli, 2000);

        // Neither the GridView nor the untouched Product B card widget was rebuilt!
        final gridWidgetAfter = tester.widget<GridView>(
          find.byKey(SellCartWorkspaceScreen.productGridKey),
        );
        final untouchedCardAfter = tester.widget<InkWell>(
          find.byKey(SellCartWorkspaceScreen.productCardKey(productB.id)),
        );
        expect(identical(gridWidgetBefore, gridWidgetAfter), isTrue);
        expect(identical(untouchedCardBefore, untouchedCardAfter), isTrue);
        expect(countingRepo.watchProductsCalls, watchCallsBefore);
      },
    );

    testWidgets(
      '10. Step 2: Sell product cards avoid redundant outer Clip.antiAlias while keeping ProductVisualBadge strictly inside card bounds and preserving rounded InkWell ripples',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = EssyPosDatabase.inMemory();
        final clock = _ControllableClock(1766800000000);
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
        final firstProduct = products.first;
        final inkWellFinder =
            find.byKey(SellCartWorkspaceScreen.productCardKey(firstProduct.id));
        expect(inkWellFinder, findsOneWidget);

        // InkWell clips ripples to the card's rounded corners
        final inkWell = tester.widget<InkWell>(inkWellFinder);
        expect(inkWell.borderRadius, EssyShapes.borderLarge);

        // Parent Card avoids redundant full-card anti-aliased clipping
        final cardFinder = find.ancestor(
          of: inkWellFinder,
          matching: find.byType(Card),
        );
        expect(cardFinder, findsOneWidget);
        final card = tester.widget<Card>(cardFinder);
        expect(card.clipBehavior, Clip.none);

        // ProductVisualBadge remains strictly inside Card bounds (zero overflow)
        final badgeFinder = find.descendant(
          of: cardFinder,
          matching: find.byType(ProductVisualBadge),
        );
        expect(badgeFinder, findsOneWidget);
        final cardRect = tester.getRect(cardFinder);
        final badgeRect = tester.getRect(badgeFinder);
        expect(badgeRect.left, greaterThanOrEqualTo(cardRect.left));
        expect(badgeRect.top, greaterThanOrEqualTo(cardRect.top));
        expect(badgeRect.right, lessThanOrEqualTo(cardRect.right));
        expect(badgeRect.bottom, lessThanOrEqualTo(cardRect.bottom));
      },
    );
  });
}
