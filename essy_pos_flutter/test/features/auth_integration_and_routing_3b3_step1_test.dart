import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/cashier_login_screen.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/pin_lock_screen.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/splash_screen.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/cashiers/presentation/cashiers_management_screen.dart';
import 'package:essy_pos_flutter/features/categories/presentation/category_providers.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_providers.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Phase 3B-3 Step 1 — INT-01..INT-05 Integration & Route Guards', () {
    test(
      'INT-01: detects no-shop and setup_completed == 0 as onboardingRequired and never restores session',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 4, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            // Prevent auto-seeding starter shop for empty-DB onboarding test
            shopFoundationBootstrapProvider.overrideWith(
              (ref) => Completer<ShopFoundationSnapshot>().future,
            ),
          ],
        );
        addTearDown(container.dispose);

        final controller =
            container.read(authSessionControllerProvider.notifier);

        // 1. Empty DB (no shop) -> onboardingRequired -> routes to /onboarding
        await controller.initializeSession();
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.onboardingRequired,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);
        expect(
          resolveAuthRedirect(
            authState: container.read(authSessionControllerProvider),
            matchedLocation: AppRoutes.sell,
          ),
          AppRoutes.onboarding,
        );

        // 2. Seed starter shop, then mark setup_completed = 0 even with AUTHENTICATED auth_sessions
        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;
        await (db.update(db.shops)..where((t) => t.id.equals(snap.shopId)))
            .write(const ShopsCompanion(setupCompleted: Value(false)));

        await controller.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.onboardingRequired,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);
        expect(
          await container.read(authRepositoryProvider).restoreSession(
                shopId: snap.shopId,
                deviceId: snap.deviceId,
              ),
          isNull,
        );
      },
    );

    test(
      'INT-05: resolveAuthRedirect enforces all auth states, OWNER-only routes, and prevents redirect loops',
      () {
        const allRoutes = <String>[
          AppRoutes.splash,
          AppRoutes.onboarding,
          AppRoutes.login,
          AppRoutes.lock,
          AppRoutes.sell,
          AppRoutes.products,
          AppRoutes.productNew,
          AppRoutes.categories,
          '/products/prod-1/edit',
          AppRoutes.stock,
          AppRoutes.stockReceive,
          AppRoutes.stockAdjust,
          AppRoutes.sales,
          AppRoutes.more,
          AppRoutes.moreCashiers,
          AppRoutes.moreShopSettings,
        ];

        AuthSessionControllerState authedState(UserRole role) {
          final model = AuthSessionModel(
            shopId: 'shop-1',
            shopName: 'Kade',
            deviceId: 'dev-1',
            userId: 'user-${role.name}',
            userFullName: role.name,
            phoneOrUsername: role.name.toLowerCase(),
            role: role,
            sessionState: AuthSessionState.AUTHENTICATED,
            lastActivityEpochMs: 1000,
            authenticatedAtEpochMs: 1000,
            inactivityLockSeconds: 300,
          );
          return AuthSessionControllerState(
            status: AuthSessionStatus.authenticated,
            session: AuthenticatedSessionContext.fromVerifiedSession(model),
          );
        }

        final states = <AuthSessionControllerState>[
          const AuthSessionControllerState(
            status: AuthSessionStatus.initializing,
          ),
          const AuthSessionControllerState(
            status: AuthSessionStatus.error,
          ),
          const AuthSessionControllerState(
            status: AuthSessionStatus.onboardingRequired,
          ),
          const AuthSessionControllerState(
            status: AuthSessionStatus.unauthenticated,
          ),
          const AuthSessionControllerState(
            status: AuthSessionStatus.locked,
          ),
          authedState(UserRole.OWNER),
          authedState(UserRole.MANAGER),
          authedState(UserRole.CASHIER),
        ];

        // Exhaustive redirect-loop prevention: every redirect target MUST stabilize in 1 hop (return null)
        for (final st in states) {
          for (final route in allRoutes) {
            final target = resolveAuthRedirect(
              authState: st,
              matchedLocation: route,
            );
            if (target != null) {
              expect(
                target,
                isNot(route),
                reason: 'Self-redirect loop for ${st.status} on $route',
              );
              final secondHop = resolveAuthRedirect(
                authState: st,
                matchedLocation: target,
              );
              expect(
                secondHop,
                isNull,
                reason:
                    'Multi-hop/loop redirect for ${st.status}: $route -> $target -> $secondHop',
              );
            }
          }
        }

        // Verify OWNER vs MANAGER vs CASHIER route protections explicitly
        final owner = authedState(UserRole.OWNER);
        final manager = authedState(UserRole.MANAGER);
        final cashier = authedState(UserRole.CASHIER);

        expect(
          resolveAuthRedirect(
            authState: owner,
            matchedLocation: AppRoutes.moreCashiers,
          ),
          isNull,
        );
        expect(
          resolveAuthRedirect(
            authState: owner,
            matchedLocation: AppRoutes.moreShopSettings,
          ),
          isNull,
        );
        expect(
          resolveAuthRedirect(
            authState: manager,
            matchedLocation: AppRoutes.moreCashiers,
          ),
          AppRoutes.more,
        );
        expect(
          resolveAuthRedirect(
            authState: manager,
            matchedLocation: AppRoutes.moreShopSettings,
          ),
          AppRoutes.more,
        );
        expect(
          resolveAuthRedirect(
            authState: cashier,
            matchedLocation: AppRoutes.moreCashiers,
          ),
          AppRoutes.more,
        );
        expect(
          resolveAuthRedirect(
            authState: cashier,
            matchedLocation: AppRoutes.productNew,
          ),
          AppRoutes.products,
        );
        expect(
          resolveAuthRedirect(
            authState: cashier,
            matchedLocation: AppRoutes.stockReceive,
          ),
          AppRoutes.stock,
        );
        expect(
          resolveAuthRedirect(
            authState: owner,
            matchedLocation: AppRoutes.login,
          ),
          AppRoutes.sell,
        );
        expect(
          resolveAuthRedirect(
            authState: owner,
            matchedLocation: AppRoutes.onboarding,
          ),
          AppRoutes.sell,
        );
      },
    );

    test(
      'INT-03: cashier switching resets in-memory CheckoutController & InventoryActionController while preserving SQLite carts and checkout recovery idempotency',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('essy_3b3_s1_');
        addTearDown(() => tempDir.delete(recursive: true));
        final dbFile = File(p.join(tempDir.path, 'int03_switch.db'));
        final db = EssyPosDatabase.openFileSync(dbFile);
        addTearDown(db.close);

        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 5, 0, 0).millisecondsSinceEpoch,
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

        final snap =
            (await container.read(shopFoundationBootstrapProvider.future))!;
        final authController =
            container.read(authSessionControllerProvider.notifier);
        await authController.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );

        final users = await db.select(db.users).get();
        final cashierUser =
            users.firstWhere((u) => u.phoneOrUsername == 'cashier1');
        final biscuit =
            (await container.read(productRepositoryProvider).findByExactBarcode(
                  shopId: snap.shopId,
                  barcode: '4791016001190',
                ))!;

        // 1. Owner completes Sale 1 (populates CheckoutController.lastReceipt),
        //    adds new cart item + unresolved checkout token, and generates an Inventory op ID
        await container.read(cartControllerProvider).addProduct(biscuit.id);
        final ownerSale1 = await container
            .read(checkoutControllerProvider.notifier)
            .submitCashCheckout(cashReceivedCents: 20000);
        expect(ownerSale1, isA<PosSuccess<CheckoutResult>>());
        expect(
          container.read(checkoutControllerProvider).lastReceipt,
          isNotNull,
        );

        await container.read(cartControllerProvider).addProduct(
              biscuit.id,
              quantityMilli: 2000,
            );
        final ownerPendingToken = (await container
            .read(checkoutControllerProvider.notifier)
            .ensureSessionToken())!;
        final ownerInvOpId = container
            .read(inventoryActionControllerProvider.notifier)
            .ensureOperationId();
        expect(ownerInvOpId, isNotEmpty);

        // 2. Switch to Cashier 1 -> in-memory CheckoutController & InventoryActionController RESET!
        final switched = await authController.switchCashier(
          targetUserId: cashierUser.id,
          pin: '0000',
        );
        expect(switched, isA<PosSuccess<AuthenticatedSessionContext>>());

        final cashierCheckoutState = container.read(checkoutControllerProvider);
        expect(cashierCheckoutState.lastReceipt, isNull);
        expect(cashierCheckoutState.clientTransactionId, isNull);
        expect(cashierCheckoutState.errorMessage, isNull);

        final cashierInvState =
            container.read(inventoryActionControllerProvider);
        expect(cashierInvState.pendingOperationId, isNull);
        expect(cashierInvState.lastMovement, isNull);

        // Cashier 1 completes a separate sale
        await container.read(cartControllerProvider).addProduct(biscuit.id);
        final cashierSale = await container
            .read(checkoutControllerProvider.notifier)
            .submitCashCheckout(cashReceivedCents: 20000);
        expect(cashierSale, isA<PosSuccess<CheckoutResult>>());

        // 3. Switch back to Owner -> SQLite cart & pending checkout token are intact and idempotent!
        expect(
          await authController.switchCashier(
            targetUserId: snap.activeUserId,
            pin: '1234',
          ),
          isA<PosSuccess<AuthenticatedSessionContext>>(),
        );
        // Cashier 1's lastReceipt did NOT leak to Owner
        expect(container.read(checkoutControllerProvider).lastReceipt, isNull);

        final ownerCart = await container
            .read(cartRepositoryProvider)
            .getCart(container.read(activeCartScopeProvider)!);
        expect(ownerCart.itemCount, 1);
        expect(ownerCart.items.single.quantityMilli, 2000);

        final recoveredToken = (await container
            .read(checkoutControllerProvider.notifier)
            .ensureSessionToken())!;
        expect(recoveredToken, ownerPendingToken);

        // Complete Owner's pending sale and verify idempotent replay with exact same token
        final ownerSale2 = await container
            .read(checkoutControllerProvider.notifier)
            .submitCashCheckout(cashReceivedCents: 50000);
        final ownerReceipt2 =
            (ownerSale2 as PosSuccess<CheckoutResult>).data.receipt;
        expect(ownerReceipt2.clientTransactionId, ownerPendingToken);

        final replay = await container
            .read(checkoutRepositoryProvider)
            .completeCashSale(
              context: container.read(authenticatedCheckoutContextProvider)!,
              request: CheckoutRequest(
                clientTransactionId: ownerPendingToken,
                cashReceivedCents: 50000,
              ),
            );
        expect((replay as PosSuccess<CheckoutResult>).data.wasIdempotentReplay,
            isTrue);
        expect(replay.data.receipt.saleId, ownerReceipt2.saleId);
      },
    );

    testWidgets(
      'INT-02, INT-04, INT-05: GoRouter guards splash/login/lock/owner routes, Listener tracks activity without blocking gestures, and paused/resumed lifecycle locks cleanly with zero timer leaks',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 6, 0, 0).millisecondsSinceEpoch,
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

        // 1. While initializing, GoRouter shows /splash (never flashes /sell!)
        expect(find.byKey(SessionBootstrapScreen.screenKey), findsOneWidget);

        // After bootstrap + session restore completes, GoRouter redirects to /sell
        await tester.pumpAndSettle();
        expect(find.byKey(SessionBootstrapScreen.screenKey), findsNothing);
        expect(
          find.byKey(const Key('pos_activity_listener')),
          findsOneWidget,
        );

        // 2. Normal gestures/navigation work unobstructed through translucent Listener
        //    and update last_activity_epoch_ms when throttle window elapses
        clock.setEpochMs(clock.nowEpochMs() + 20000);
        await tester.tap(find.text('Products'));
        await tester.pumpAndSettle();
        final snap = container.read(authenticatedSessionContextProvider)!;
        final afterTapSession = await (db.select(db.authSessions)
              ..where((t) => t.deviceId.equals(snap.deviceId)))
            .getSingle();
        expect(afterTapSession.lastActivityEpochMs, clock.nowEpochMs());

        // 3. OWNER can navigate to /more/cashiers; CASHIER is redirected back to /more
        container.read(appRouterProvider).go(AppRoutes.moreCashiers);
        await tester.pumpAndSettle();
        expect(
          find.byKey(CashiersManagementScreen.screenKey),
          findsOneWidget,
        );

        final users = await db.select(db.users).get();
        final cashierUser =
            users.firstWhere((u) => u.phoneOrUsername == 'cashier1');
        await tester.runAsync(
          () => container
              .read(authSessionControllerProvider.notifier)
              .switchCashier(targetUserId: cashierUser.id, pin: '0000'),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(CashiersManagementScreen.screenKey),
          findsNothing,
        );

        // Switch back to Owner and add an item to cart before testing paused/resumed lifecycle
        await tester.runAsync(
          () => container
              .read(authSessionControllerProvider.notifier)
              .switchCashier(targetUserId: snap.userId, pin: '1234'),
        );
        await tester.pumpAndSettle();
        final biscuit =
            (await container.read(productRepositoryProvider).findByExactBarcode(
                  shopId: snap.shopId,
                  barcode: '4791016001190',
                ))!;
        await container.read(cartControllerProvider).addProduct(biscuit.id);

        // 4. AppLifecycleState.paused persists exact activity timestamp
        clock.setEpochMs(clock.nowEpochMs() + 10000);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pumpAndSettle();
        final pausedSession = await (db.select(db.authSessions)
              ..where((t) => t.deviceId.equals(snap.deviceId)))
            .getSingle();
        expect(pausedSession.lastActivityEpochMs, clock.nowEpochMs());

        // 5. AppLifecycleState.resumed after >300s auto-locks -> redirects to /lock,
        //    catalog read providers stop emitting, and cart is preserved!
        clock.setEpochMs(clock.nowEpochMs() + 305 * 1000);
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
        expect(find.byKey(PinLockScreen.screenKey), findsOneWidget);
        expect(container.read(authenticatedSessionContextProvider), isNull);
        expect(container.read(filteredProductsProvider).isLoading, isTrue);
        expect(container.read(allShopCategoriesProvider).isLoading, isTrue);

        // 6. Logout redirects to /login
        await container.read(authSessionControllerProvider.notifier).logout();
        await tester.pumpAndSettle();
        expect(find.byKey(CashierLoginScreen.screenKey), findsOneWidget);

        // Cart remained preserved in SQLite through lock and logout
        final savedCart = await container.read(cartRepositoryProvider).getCart(
              CartScope(
                shopId: snap.shopId,
                cashierId: snap.userId,
                deviceId: snap.deviceId,
              ),
            );
        expect(savedCart.itemCount, 1);

        // 7. Unmount widget tree cleanly -> zero pending inactivity timers!
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );
  });
}
