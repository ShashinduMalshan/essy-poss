import 'dart:async';
import 'dart:io';

import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/data/drift_auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/owner_onboarding_screen.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:essy_pos_flutter/features/settings/presentation/shop_settings_providers.dart';
import 'package:essy_pos_flutter/features/settings/presentation/shop_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// Controllable [AuthRepository] decorator for deterministic AUDIT-02/AUDIT-03 tests.
class _ControllableAuthRepository implements AuthRepository {
  _ControllableAuthRepository(this._inner);

  final AuthRepository _inner;

  final Map<String, Completer<void>> authByPinGates =
      <String, Completer<void>>{};
  Completer<void>? restoreSessionGate;
  bool failUpdateShopSettings = false;

  @override
  Future<PosResult<AuthSessionModel>> authenticateByPin({
    required String shopId,
    required String deviceId,
    required String userId,
    required String pin,
  }) async {
    final gate = authByPinGates[userId];
    if (gate != null && !gate.isCompleted) {
      await gate.future;
    }
    return _inner.authenticateByPin(
      shopId: shopId,
      deviceId: deviceId,
      userId: userId,
      pin: pin,
    );
  }

  @override
  Future<AuthSessionModel?> restoreSession({
    required String shopId,
    required String deviceId,
  }) async {
    final gate = restoreSessionGate;
    if (gate != null && !gate.isCompleted) {
      await gate.future;
    }
    return _inner.restoreSession(shopId: shopId, deviceId: deviceId);
  }

  @override
  Future<PosResult<AuthSessionModel>> registerOwnerAndShop(
    OwnerOnboardingInput input,
  ) =>
      _inner.registerOwnerAndShop(input);

  @override
  Future<PosResult<AuthSessionModel>> switchCashier({
    required String shopId,
    required String deviceId,
    required String targetUserId,
    required String pin,
  }) =>
      _inner.switchCashier(
        shopId: shopId,
        deviceId: deviceId,
        targetUserId: targetUserId,
        pin: pin,
      );

  @override
  Future<PosResult<void>> lockSession({
    required String shopId,
    required String deviceId,
  }) =>
      _inner.lockSession(shopId: shopId, deviceId: deviceId);

  @override
  Future<PosResult<void>> logoutSession({
    required String shopId,
    required String deviceId,
  }) =>
      _inner.logoutSession(shopId: shopId, deviceId: deviceId);

  @override
  Future<void> touchSessionActivity({
    required String shopId,
    required String deviceId,
  }) =>
      _inner.touchSessionActivity(shopId: shopId, deviceId: deviceId);

  @override
  Future<List<ActiveShopCashierProfile>> listActiveShopCashiers({
    required String shopId,
  }) =>
      _inner.listActiveShopCashiers(shopId: shopId);

  @override
  Future<PosResult<UserRole>> verifyPermissionInDb({
    required AuthActorContext actor,
    required PosPermission permission,
  }) =>
      _inner.verifyPermissionInDb(actor: actor, permission: permission);

  @override
  Future<PosResult<void>> updateShopSettings({
    required AuthActorContext actor,
    required UpdateShopSettingsInput input,
  }) async {
    if (failUpdateShopSettings) {
      return const PosError<void>(
        'Simulated database failure while saving shop settings.',
        code: 'storageError',
      );
    }
    return _inner.updateShopSettings(actor: actor, input: input);
  }
}

void main() {
  group('Phase 3B-3.1 — Final Audit Closure Regression Suite', () {
    // =========================================================================
    // AUDIT-01: Remove production demo auto-seeding
    // =========================================================================
    test(
      'AUDIT-01: fresh production database contains no demo shop and no authenticated session',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 10, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        // Notice: seedDemoShopOnEmptyDatabaseProvider is NOT overridden (defaults to false).
        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(seedDemoShopOnEmptyDatabaseProvider), isFalse);

        final snapshot =
            await container.read(shopFoundationBootstrapProvider.future);
        expect(snapshot, isNull);

        expect(await db.select(db.shops).get(), isEmpty);
        expect(await db.select(db.users).get(), isEmpty);
        expect(await db.select(db.devices).get(), isEmpty);
        expect(await db.select(db.authSessions).get(), isEmpty);

        await container
            .read(authSessionControllerProvider.notifier)
            .initializeSession();
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.onboardingRequired,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);
      },
    );

    testWidgets(
      'AUDIT-01: fresh production EssyPosApp routes straight to /onboarding with zero demo rows',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 10, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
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

        expect(find.byKey(OwnerOnboardingScreen.screenKey), findsOneWidget);
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.onboardingRequired,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);
        expect(await db.select(db.shops).get(), isEmpty);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    test(
      'AUDIT-01: explicit opt-in demo initialization still works and existing production DB data survives restart',
      () async {
        // 1. Explicit opt-in dev/test demo seeding works when enabled
        final demoDb = EssyPosDatabase.inMemory();
        addTearDown(demoDb.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 10, 0, 0).millisecondsSinceEpoch,
        );
        final demoContainer = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(demoDb),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider
                .overrideWithValue(InMemorySecureCredentialStore()),
          ],
        );
        addTearDown(demoContainer.dispose);
        final demoSnap =
            await demoContainer.read(shopFoundationBootstrapProvider.future);
        expect(demoSnap, isNotNull);
        expect(demoSnap!.shopName, 'Sampath Grocery & Stores');

        // 2. Existing production file-backed DB created via onboarding retains all data on cold restart
        final tempDir =
            await Directory.systemTemp.createTemp('essy_audit01_restart_');
        addTearDown(() async {
          if (tempDir.existsSync()) {
            await tempDir.delete(recursive: true);
          }
        });
        final dbFile = File(p.join(tempDir.path, 'prod_shop.db'));
        final store = InMemorySecureCredentialStore();

        late String createdShopId;
        late String createdOwnerId;

        final db1 = EssyPosDatabase.openFileSync(dbFile);
        final c1 = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db1),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
          ],
        );
        try {
          expect(
            await c1.read(shopFoundationBootstrapProvider.future),
            isNull,
          );
          final onboardRes = await c1
              .read(authSessionControllerProvider.notifier)
              .completeOnboarding(
                const OwnerOnboardingInput(
                  shopName: 'Kandy Fresh Mart',
                  ownerFullName: 'Nimal Perera',
                  ownerUsername: '0771112223',
                  ownerPin: '4321',
                  phone: '0812223344',
                ),
              );
          final ctx =
              (onboardRes as PosSuccess<AuthenticatedSessionContext>).data;
          createdShopId = ctx.shopId;
          createdOwnerId = ctx.userId;

          // Create a real business product inside this production shop
          final prodRes =
              await c1.read(productRepositoryProvider).createProduct(
                    CreateProductInput(
                      shopId: ctx.shopId,
                      deviceId: ctx.deviceId,
                      userId: ctx.userId,
                      name: 'Ceylon Tea 100g',
                      barcode: '4799990001112',
                      sellingPriceCents: 35000,
                      costPriceCents: 28000,
                      openingStockMilli: 10000,
                      minStockMilli: 2000,
                      unitType: UnitType.PCS,
                    ),
                  );
          expect(prodRes, isA<PosSuccess<ProductModel>>());
        } finally {
          c1.dispose();
          await db1.close();
        }

        // Cold restart in production mode (seedDemoShopOnEmptyDatabaseProvider == false)
        final db2 = EssyPosDatabase.openFileSync(dbFile);
        final c2 = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db2),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
          ],
        );
        try {
          final snap2 = await c2.read(shopFoundationBootstrapProvider.future);
          expect(snap2, isNotNull);
          expect(snap2!.shopId, createdShopId);
          expect(snap2.shopName, 'Kandy Fresh Mart');

          await c2
              .read(authSessionControllerProvider.notifier)
              .initializeSession(
                shopId: snap2.shopId,
                deviceId: snap2.deviceId,
              );
          final restoredCtx = c2.read(authenticatedSessionContextProvider);
          expect(restoredCtx, isNotNull);
          expect(restoredCtx!.shopId, createdShopId);
          expect(restoredCtx.userId, createdOwnerId);

          // Original product still intact & zero demo shops injected
          final shops = await db2.select(db2.shops).get();
          expect(shops.length, 1);
          expect(shops.single.name, 'Kandy Fresh Mart');
          final tea =
              await c2.read(productRepositoryProvider).findByExactBarcode(
                    shopId: createdShopId,
                    barcode: '4799990001112',
                  );
          expect(tea, isNotNull);
          expect(tea!.name, 'Ceylon Tea 100g');
          expect(tea.currentStockMilli, 10000);
        } finally {
          c2.dispose();
          await db2.close();
        }
      },
    );

    // =========================================================================
    // AUDIT-02: Preserve session during shop settings updates
    // =========================================================================
    testWidgets(
      'AUDIT-02: saving shop name & phone keeps session authenticated, never redirects to /splash, and preserves cart & checkout session',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 10, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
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

        final initialCtx = container.read(authenticatedSessionContextProvider)!;
        final biscuit =
            (await container.read(productRepositoryProvider).findByExactBarcode(
                  shopId: initialCtx.shopId,
                  barcode: '4791016001190',
                ))!;

        // Populate unfinished cart and mint persisted checkout_sessions token
        await container
            .read(cartControllerProvider)
            .addProduct(biscuit.id, quantityMilli: 3000);
        final checkoutToken = (await container
            .read(checkoutControllerProvider.notifier)
            .ensureSessionToken())!;

        // Navigate to /more/shop-settings
        final router = container.read(appRouterProvider);
        router.go(AppRoutes.moreShopSettings);
        await tester.pumpAndSettle();
        expect(find.byKey(ShopSettingsScreen.screenKey), findsOneWidget);

        // Track every auth status transition and route transition during save
        final observedStatuses = <AuthSessionStatus>[];
        final observedLocations = <String>[];
        final sub = container.listen<AuthSessionControllerState>(
          authSessionControllerProvider,
          (_, next) => observedStatuses.add(next.status),
        );
        void onRouteChange() {
          observedLocations.add(
            router.routerDelegate.currentConfiguration.uri.path,
          );
        }

        router.routerDelegate.addListener(onRouteChange);
        addTearDown(() {
          sub.close();
          router.routerDelegate.removeListener(onRouteChange);
        });

        await tester.enterText(
          find.byKey(ShopSettingsScreen.shopNameFieldKey),
          'Perera Super Mart',
        );
        await tester.enterText(
          find.byKey(ShopSettingsScreen.shopPhoneFieldKey),
          '0779876543',
        );
        await tester
            .ensureVisible(find.byKey(ShopSettingsScreen.saveButtonKey));
        await tester.tap(find.byKey(ShopSettingsScreen.saveButtonKey));
        await tester.pumpAndSettle();

        // Must stay on /more/shop-settings and NEVER visit /splash or clear auth!
        expect(find.byKey(ShopSettingsScreen.screenKey), findsOneWidget);
        expect(observedLocations, isNot(contains(AppRoutes.splash)));
        expect(
          observedStatuses.every((s) => s == AuthSessionStatus.authenticated),
          isTrue,
        );

        final updatedCtx = container.read(authenticatedSessionContextProvider)!;
        expect(updatedCtx.userId, initialCtx.userId);
        expect(updatedCtx.deviceId, initialCtx.deviceId);
        expect(updatedCtx.shopId, initialCtx.shopId);
        expect(updatedCtx.shopName, 'Perera Super Mart');

        // Unfinished cart and checkout session token remain intact
        final cart = await container
            .read(cartRepositoryProvider)
            .getCart(container.read(activeCartScopeProvider)!);
        expect(cart.itemCount, 1);
        expect(cart.items.single.quantityMilli, 3000);
        final tokenAfter = await container
            .read(checkoutControllerProvider.notifier)
            .ensureSessionToken();
        expect(tokenAfter, checkoutToken);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    test(
      'AUDIT-02: changing inactivity timeout takes effect live without logout/login and DB errors keep session consistent',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 10, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();
        final controllableRepo = _ControllableAuthRepository(
          DriftAuthRepository(
            database: db,
            timeProvider: clock,
            credentialStore: store,
          ),
        );

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            authRepositoryProvider.overrideWithValue(controllableRepo),
          ],
        );
        addTearDown(container.dispose);

        final snap =
            (await container.read(shopFoundationBootstrapProvider.future))!;
        await container
            .read(authSessionControllerProvider.notifier)
            .initializeSession(shopId: snap.shopId, deviceId: snap.deviceId);
        final beforeCtx = container.read(authenticatedSessionContextProvider)!;
        expect(beforeCtx.inactivityLockSeconds, 300);

        // 1. DB error during saveSettings keeps live authenticated session untouched
        controllableRepo.failUpdateShopSettings = true;
        final failedSave = await container
            .read(shopSettingsControllerProvider.notifier)
            .saveSettings(
              shopName: 'Should Not Apply',
              inactivityLockSeconds: 60,
            );
        expect(failedSave, isA<PosError<void>>());
        final afterFailCtx =
            container.read(authenticatedSessionContextProvider)!;
        expect(afterFailCtx.shopName, beforeCtx.shopName);
        expect(afterFailCtx.inactivityLockSeconds, 300);
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.authenticated,
        );

        // 2. Valid update to 60s takes effect immediately in InactivitySessionService
        controllableRepo.failUpdateShopSettings = false;
        final okSave = await container
            .read(shopSettingsControllerProvider.notifier)
            .saveSettings(
              shopName: 'Sampath Quick Mart',
              phone: '0715556677',
              inactivityLockSeconds: 60,
            );
        expect(okSave, isA<PosSuccess<void>>());

        final afterOkCtx = container.read(authenticatedSessionContextProvider)!;
        expect(afterOkCtx.shopName, 'Sampath Quick Mart');
        expect(afterOkCtx.inactivityLockSeconds, 60);
        expect(afterOkCtx.userId, beforeCtx.userId);
        expect(afterOkCtx.deviceId, beforeCtx.deviceId);

        // Advance clock by 61s -> triggers auto-lock under the new 60s timeout (old 300s would NOT lock)
        clock.setEpochMs(clock.nowEpochMs() + 61 * 1000);
        final locked = await container
            .read(authSessionControllerProvider.notifier)
            .checkInactivityNow();
        expect(locked, isTrue);
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.locked,
        );
      },
    );

    // =========================================================================
    // AUDIT-03: Deterministic concurrent session transition ordering
    // =========================================================================
    test(
      'AUDIT-03: stale login completing after logout is discarded in both memory and SQLite',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 11, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();
        await DatabaseInitializer(
          database: db,
          timeProvider: clock,
          seedAuthenticatedSession: false,
        ).ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;

        final controllableRepo = _ControllableAuthRepository(
          DriftAuthRepository(
            database: db,
            timeProvider: clock,
            credentialStore: store,
          ),
        );

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            authRepositoryProvider.overrideWithValue(controllableRepo),
          ],
        );
        addTearDown(container.dispose);

        final ctrl = container.read(authSessionControllerProvider.notifier);
        await ctrl.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );

        // Hold login on a Completer, invoke logout(), then release login
        final loginGate = Completer<void>();
        controllableRepo.authByPinGates[snap.activeUserId] = loginGate;

        final loginFuture = ctrl.authenticateWithPin(
          userId: snap.activeUserId,
          pin: '1234',
        );
        await ctrl.logout();
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );

        loginGate.complete();
        final loginRes = await loginFuture;
        expect(
          (loginRes as PosError<AuthenticatedSessionContext>).code,
          'staleTransition',
        );

        // In-memory state AND SQLite auth_sessions both remain LOGGED_OUT
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);
        final row = await (db.select(db.authSessions)
              ..where((t) => t.deviceId.equals(snap.deviceId)))
            .getSingle();
        expect(row.sessionState, AuthSessionState.LOGGED_OUT);
      },
    );

    test(
      'AUDIT-03: stale initializeSession completing after lockSession does not overwrite locked state in memory or SQLite',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 11, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();
        await DatabaseInitializer(
          database: db,
          timeProvider: clock,
          seedAuthenticatedSession: true,
        ).ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;

        final controllableRepo = _ControllableAuthRepository(
          DriftAuthRepository(
            database: db,
            timeProvider: clock,
            credentialStore: store,
          ),
        );

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            authRepositoryProvider.overrideWithValue(controllableRepo),
          ],
        );
        addTearDown(container.dispose);

        final restoreGate = Completer<void>();
        controllableRepo.restoreSessionGate = restoreGate;

        final ctrl = container.read(authSessionControllerProvider.notifier);
        final initFuture = ctrl.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );

        // Lock happens while startup restore is still in flight
        await ctrl.lockSession();
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.locked,
        );

        restoreGate.complete();
        await initFuture;

        // Locked state must survive both in memory and in SQLite
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.locked,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);
        final row = await (db.select(db.authSessions)
              ..where((t) => t.deviceId.equals(snap.deviceId)))
            .getSingle();
        expect(row.sessionState, AuthSessionState.LOCKED);
      },
    );

    test(
      'AUDIT-03: competing authenticateWithPin calls completing out of order keep the latest cashier active in memory and SQLite',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 11, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();
        await DatabaseInitializer(
          database: db,
          timeProvider: clock,
          seedAuthenticatedSession: false,
        ).ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;
        final users = await db.select(db.users).get();
        final ownerId = snap.activeUserId;
        final cashierId =
            users.firstWhere((u) => u.phoneOrUsername == 'cashier1').id;

        final controllableRepo = _ControllableAuthRepository(
          DriftAuthRepository(
            database: db,
            timeProvider: clock,
            credentialStore: store,
          ),
        );

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            authRepositoryProvider.overrideWithValue(controllableRepo),
          ],
        );
        addTearDown(container.dispose);

        final ctrl = container.read(authSessionControllerProvider.notifier);
        await ctrl.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );

        final ownerGate = Completer<void>();
        final cashierGate = Completer<void>();
        controllableRepo.authByPinGates[ownerId] = ownerGate;
        controllableRepo.authByPinGates[cashierId] = cashierGate;

        // Start Owner login (epoch N), then Cashier login (epoch N+1)
        final ownerFuture = ctrl.authenticateWithPin(
          userId: ownerId,
          pin: '1234',
        );
        final cashierFuture = ctrl.authenticateWithPin(
          userId: cashierId,
          pin: '0000',
        );

        // Newer Cashier login finishes FIRST
        cashierGate.complete();
        final cashierRes = await cashierFuture;
        expect(cashierRes, isA<PosSuccess<AuthenticatedSessionContext>>());
        expect(
          container.read(authenticatedSessionContextProvider)!.userId,
          cashierId,
        );

        // Older Owner login finishes SECOND -> must be discarded & SQLite reconciled to Cashier!
        ownerGate.complete();
        final ownerRes = await ownerFuture;
        expect(
          (ownerRes as PosError<AuthenticatedSessionContext>).code,
          'staleTransition',
        );

        expect(
          container.read(authenticatedSessionContextProvider)!.userId,
          cashierId,
        );
        final row = await (db.select(db.authSessions)
              ..where((t) => t.deviceId.equals(snap.deviceId)))
            .getSingle();
        expect(row.sessionState, AuthSessionState.AUTHENTICATED);
        expect(row.userId, cashierId);
      },
    );

    test(
      'AUDIT-03: switchCashier during pending initializeSession keeps switched cashier active in memory and SQLite',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 11, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();
        await DatabaseInitializer(
          database: db,
          timeProvider: clock,
          seedAuthenticatedSession: true,
        ).ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;
        final users = await db.select(db.users).get();
        final cashierId =
            users.firstWhere((u) => u.phoneOrUsername == 'cashier1').id;

        final controllableRepo = _ControllableAuthRepository(
          DriftAuthRepository(
            database: db,
            timeProvider: clock,
            credentialStore: store,
          ),
        );

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            authRepositoryProvider.overrideWithValue(controllableRepo),
          ],
        );
        addTearDown(container.dispose);

        final restoreGate = Completer<void>();
        controllableRepo.restoreSessionGate = restoreGate;

        final ctrl = container.read(authSessionControllerProvider.notifier);
        final initFuture = ctrl.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );

        // Switch to Cashier 1 while startup restore (Owner) is still pending
        final switchRes = await ctrl.switchCashier(
          targetUserId: cashierId,
          pin: '0000',
        );
        expect(switchRes, isA<PosSuccess<AuthenticatedSessionContext>>());
        expect(
          container.read(authenticatedSessionContextProvider)!.userId,
          cashierId,
        );

        // Stale restoreSession resolves with Owner -> must be discarded!
        restoreGate.complete();
        await initFuture;

        expect(
          container.read(authenticatedSessionContextProvider)!.userId,
          cashierId,
        );
        final row = await (db.select(db.authSessions)
              ..where((t) => t.deviceId.equals(snap.deviceId)))
            .getSingle();
        expect(row.sessionState, AuthSessionState.AUTHENTICATED);
        expect(row.userId, cashierId);
      },
    );
  });
}
