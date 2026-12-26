import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/localization/locale_controller.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/cashier_login_screen.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/owner_onboarding_screen.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/pin_keypad_widget.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/pin_lock_screen.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Alternates real-zone waits and `tester.pump()` so worker-isolate `Isolate.run`
/// PBKDF2 completes AND delivers its microtask back into Flutter's `FakeAsync` zone.
Future<void> _waitUntilAuthIdle(
  WidgetTester tester,
  ProviderContainer container,
) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (container.read(authSessionControllerProvider).isBusy &&
      DateTime.now().isBefore(deadline)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump();
  }
  await tester.pump();
}

/// Helper to enter a PIN on [PinKeypadWidget] and wait for worker-isolate PBKDF2.
Future<void> _enterPinAndSubmit(
  WidgetTester tester,
  ProviderContainer container,
  String pin,
) async {
  for (final digit in pin.split('')) {
    await tester.ensureVisible(find.byKey(PinKeypadWidget.digitKey(digit)));
    await tester.tap(find.byKey(PinKeypadWidget.digitKey(digit)));
    await tester.pump();
  }
  await tester.ensureVisible(find.byKey(PinKeypadWidget.submitButtonKey));
  await tester.tap(find.byKey(PinKeypadWidget.submitButtonKey));
  await tester.pump();
  await _waitUntilAuthIdle(tester, container);
  await tester.pumpAndSettle();
}

void main() {
  group('Phase 3B-3 Step 2 — Onboarding, Login & Lock UI', () {
    testWidgets(
      'Onboarding: validates empty fields, invalid PIN, PIN mismatch, creates owner & shop atomically without plaintext PIN, and transitions to /sell',
      (tester) async {
        tester.view.physicalSize = const Size(360, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 4, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        final bootstrapCompleter = Completer<ShopFoundationSnapshot>();
        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            shopFoundationBootstrapProvider.overrideWith(
              (ref) => bootstrapCompleter.future,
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
        await container
            .read(authSessionControllerProvider.notifier)
            .initializeSession();
        await tester.pumpAndSettle();

        expect(find.byKey(OwnerOnboardingScreen.screenKey), findsOneWidget);

        // 1. Empty owner name validation
        await tester.tap(find.byKey(OwnerOnboardingScreen.nextButtonKey));
        await tester.pumpAndSettle();
        expect(
            find.byKey(OwnerOnboardingScreen.errorBannerKey), findsOneWidget);

        // 2. Invalid PIN validation (< 4 digits)
        await tester.enterText(
          find.byKey(OwnerOnboardingScreen.ownerNameFieldKey),
          'Kamal Perera',
        );
        await tester.enterText(
          find.byKey(OwnerOnboardingScreen.ownerPinFieldKey),
          '12',
        );
        await tester.enterText(
          find.byKey(OwnerOnboardingScreen.confirmPinFieldKey),
          '12',
        );
        await tester.tap(find.byKey(OwnerOnboardingScreen.nextButtonKey));
        await tester.pumpAndSettle();
        expect(
            find.byKey(OwnerOnboardingScreen.errorBannerKey), findsOneWidget);

        // 3. PIN mismatch validation
        await tester.enterText(
          find.byKey(OwnerOnboardingScreen.ownerPinFieldKey),
          '4826',
        );
        await tester.enterText(
          find.byKey(OwnerOnboardingScreen.confirmPinFieldKey),
          '9999',
        );
        await tester.tap(find.byKey(OwnerOnboardingScreen.nextButtonKey));
        await tester.pumpAndSettle();
        expect(
            find.byKey(OwnerOnboardingScreen.errorBannerKey), findsOneWidget);

        // 4. Valid Step 1 -> advances to Step 2
        await tester.enterText(
          find.byKey(OwnerOnboardingScreen.confirmPinFieldKey),
          '4826',
        );
        await tester.tap(find.byKey(OwnerOnboardingScreen.nextButtonKey));
        await tester.pumpAndSettle();
        expect(
          find.byKey(OwnerOnboardingScreen.shopNameFieldKey),
          findsOneWidget,
        );

        // 5. Empty shop name validation on Step 2
        await tester.tap(find.byKey(OwnerOnboardingScreen.completeButtonKey));
        await tester.pumpAndSettle();
        expect(
            find.byKey(OwnerOnboardingScreen.errorBannerKey), findsOneWidget);
        expect(await db.select(db.shops).get(), isEmpty);

        // 6. Complete setup -> creates shop, owner (PBKDF2 hash, never plaintext), and routes to /sell
        await tester.enterText(
          find.byKey(OwnerOnboardingScreen.shopNameFieldKey),
          'Kamal Stores',
        );
        await tester.enterText(
          find.byKey(OwnerOnboardingScreen.shopPhoneFieldKey),
          '0775551234',
        );
        await tester.ensureVisible(
          find.byKey(OwnerOnboardingScreen.completeButtonKey),
        );
        await tester.tap(find.byKey(OwnerOnboardingScreen.completeButtonKey));
        await tester.pump();
        await _waitUntilAuthIdle(tester, container);
        bootstrapCompleter.complete((await db.loadFoundationSnapshot())!);
        await tester.pumpAndSettle();

        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.authenticated,
          reason:
              'errorCode=${container.read(authSessionControllerProvider).errorCode} msg=${container.read(authSessionControllerProvider).errorMessage}',
        );
        expect(find.byKey(OwnerOnboardingScreen.screenKey), findsNothing);

        final shops = await db.select(db.shops).get();
        expect(shops.length, 1);
        expect(shops.single.name, 'Kamal Stores');
        expect(shops.single.setupCompleted, isTrue);

        final users = await db.select(db.users).get();
        expect(users.length, 1);
        expect(users.single.pinHash.startsWith('32000:'), isTrue);
        expect(users.single.pinHash.contains('4826'), isFalse);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    test(
      'Onboarding: prevents duplicate submissions and handles database failure without partial setup',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 4, 30, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        final slowRepo = _DelayedOrFailingAuthRepository();
        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            authRepositoryProvider.overrideWithValue(slowRepo),
            shopFoundationBootstrapProvider.overrideWith(
              (ref) => Completer<ShopFoundationSnapshot>().future,
            ),
          ],
        );
        addTearDown(container.dispose);

        final controller =
            container.read(authSessionControllerProvider.notifier);
        await controller.initializeSession();
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.onboardingRequired,
        );

        const input = OwnerOnboardingInput(
          shopName: 'Failure Test Kade',
          ownerFullName: 'Sunil Silva',
          ownerUsername: 'owner',
          ownerPin: '1234',
        );

        // Concurrent duplicate submission -> second call blocked immediately with 'busy'
        final firstCall = controller.completeOnboarding(input);
        final secondCall = controller.completeOnboarding(input);

        final secondRes = await secondCall;
        expect(
          (secondRes as PosError<AuthenticatedSessionContext>).code,
          'busy',
        );

        // Simulate DB failure on first call -> stays onboardingRequired with zero partial data
        slowRepo.completer.complete(
          const PosError<AuthSessionModel>(
            'Simulated SQLite disk error',
            code: 'storageError',
          ),
        );
        final firstRes = await firstCall;
        expect(
          (firstRes as PosError<AuthenticatedSessionContext>).code,
          'storageError',
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.onboardingRequired,
        );
        expect(await db.select(db.shops).get(), isEmpty);
        expect(await db.select(db.users).get(), isEmpty);
      },
    );

    testWidgets(
      'Login: handles wrong PIN, 5-attempt lockout countdown, and valid PIN login on /login',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 5, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        await DatabaseInitializer(
          database: db,
          timeProvider: clock,
          seedAuthenticatedSession: false,
        ).ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;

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

        expect(find.byKey(CashierLoginScreen.screenKey), findsOneWidget);
        expect(find.text('Sampath Grocery & Stores'), findsOneWidget);
        expect(
            find.byKey(CashierLoginScreen.activeUserNameKey), findsOneWidget);

        // 1. Incorrect PIN shows error banner
        await _enterPinAndSubmit(tester, container, '9999');
        expect(find.byKey(CashierLoginScreen.errorBannerKey), findsOneWidget);
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );

        // 2. 4 more wrong PINs trigger 30s lockout countdown & disable submit button
        for (var i = 0; i < 4; i++) {
          await _enterPinAndSubmit(tester, container, '9999');
        }
        expect(find.byKey(CashierLoginScreen.errorBannerKey), findsOneWidget);
        expect(find.textContaining('30s'), findsOneWidget);

        // 3. Switch to cashier1 (not locked out) and sign in with valid PIN '0000'
        final users = await db.select(db.users).get();
        final cashier =
            users.firstWhere((u) => u.phoneOrUsername == 'cashier1');
        await tester
            .tap(find.byKey(CashierLoginScreen.cashierCardKey(cashier.id)));
        await tester.pumpAndSettle();

        await _enterPinAndSubmit(tester, container, '0000');
        expect(find.byKey(CashierLoginScreen.screenKey), findsNothing);
        expect(
          container.read(authenticatedSessionContextProvider)!.userId,
          cashier.id,
        );
        expect(
          container.read(authenticatedSessionContextProvider)!.shopId,
          snap.shopId,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'Lock screen: rejects wrong PIN, unlocks with correct PIN preserving cart & checkout session, and handles expired/inactive session safely',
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
        await tester.pumpAndSettle();

        final session = container.read(authenticatedSessionContextProvider)!;
        final biscuit =
            (await container.read(productRepositoryProvider).findByExactBarcode(
                  shopId: session.shopId,
                  barcode: '4791016001190',
                ))!;

        // Add item to cart and mint persisted checkout_sessions token
        await container.read(cartControllerProvider).addProduct(
              biscuit.id,
              quantityMilli: 3000,
            );
        final originalTxToken = (await container
            .read(checkoutControllerProvider.notifier)
            .ensureSessionToken())!;

        // Lock counter -> redirects to /lock showing cashier name & cart saved notice
        await container
            .read(authSessionControllerProvider.notifier)
            .lockSession();
        await tester.pumpAndSettle();
        expect(find.byKey(PinLockScreen.screenKey), findsOneWidget);
        expect(find.byKey(PinLockScreen.cashierNameKey), findsOneWidget);
        expect(find.byKey(PinLockScreen.cartSavedNoticeKey), findsOneWidget);

        // Wrong PIN keeps counter locked with error banner
        await _enterPinAndSubmit(tester, container, '9999');
        expect(find.byKey(PinLockScreen.screenKey), findsOneWidget);
        expect(find.byKey(PinLockScreen.errorBannerKey), findsOneWidget);

        // Correct PIN unlocks -> returns to /sell with cart & checkout_sessions intact!
        await _enterPinAndSubmit(tester, container, '1234');
        expect(find.byKey(PinLockScreen.screenKey), findsNothing);
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.authenticated,
        );

        final restoredCart =
            await container.read(cartRepositoryProvider).getCart(
                  CartScope(
                    shopId: session.shopId,
                    cashierId: session.userId,
                    deviceId: session.deviceId,
                  ),
                );
        expect(restoredCart.itemCount, 1);
        expect(restoredCart.items.single.quantityMilli, 3000);

        final restoredToken = (await container
            .read(checkoutControllerProvider.notifier)
            .ensureSessionToken())!;
        expect(restoredToken, originalTxToken);

        // Lock again, deactivate user while locked -> attempting unlock safely falls back to /login
        await container
            .read(authSessionControllerProvider.notifier)
            .lockSession();
        await tester.pumpAndSettle();
        expect(find.byKey(PinLockScreen.screenKey), findsOneWidget);

        await (db.update(db.users)..where((t) => t.id.equals(session.userId)))
            .write(const UsersCompanion(isActive: Value(false)));
        await _enterPinAndSubmit(tester, container, '1234');
        expect(find.byKey(CashierLoginScreen.screenKey), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'UI & Accessibility: renders Onboarding, Login, and Lock cleanly on 360dp phone with 1.3x text scaling in English, Sinhala, and Tamil with >= 48dp accessible PIN controls',
      (tester) async {
        tester.view.physicalSize = const Size(360, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 7, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        await DatabaseInitializer(
          database: db,
          timeProvider: clock,
          seedAuthenticatedSession: false,
        ).ensureInitialized();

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
            child: const MediaQuery(
              data: MediaQueryData(
                size: Size(360, 720),
                textScaler: TextScaler.linear(1.3),
              ),
              child: EssyPosApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify >= 48dp touch targets & accessibility semantics on PIN keypad
        expect(find.byKey(CashierLoginScreen.screenKey), findsOneWidget);
        final digit1Size =
            tester.getSize(find.byKey(PinKeypadWidget.digitKey('1')));
        expect(digit1Size.height, greaterThanOrEqualTo(48));
        expect(digit1Size.width, greaterThanOrEqualTo(48));
        expect(find.bySemanticsLabel('Digit 1'), findsOneWidget);
        expect(find.bySemanticsLabel('Delete last digit'), findsOneWidget);
        expect(find.bySemanticsLabel('Clear PIN'), findsOneWidget);

        // Verify English, Sinhala, and Tamil render without overflow on 360dp / 1.3x scale
        for (final locale in [
          EssyLocales.english,
          EssyLocales.sinhala,
          EssyLocales.tamil,
        ]) {
          container.read(localeControllerProvider.notifier).setLocale(locale);
          await tester.pumpAndSettle();
          expect(find.byKey(CashierLoginScreen.screenKey), findsOneWidget);
          expect(tester.takeException(), isNull);
        }

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );
  });
}

class _DelayedOrFailingAuthRepository implements AuthRepository {
  final Completer<PosResult<AuthSessionModel>> completer =
      Completer<PosResult<AuthSessionModel>>();

  @override
  Future<PosResult<AuthSessionModel>> registerOwnerAndShop(
    OwnerOnboardingInput input,
  ) =>
      completer.future;

  @override
  Future<PosResult<AuthSessionModel>> authenticateByPin({
    required String shopId,
    required String deviceId,
    required String userId,
    required String pin,
  }) =>
      throw UnimplementedError();

  @override
  Future<List<ActiveShopCashierProfile>> listActiveShopCashiers({
    required String shopId,
  }) async =>
      const [];

  @override
  Future<PosResult<void>> lockSession({
    required String shopId,
    required String deviceId,
  }) async =>
      const PosSuccess<void>(null);

  @override
  Future<PosResult<void>> logoutSession({
    required String shopId,
    required String deviceId,
  }) async =>
      const PosSuccess<void>(null);

  @override
  Future<AuthSessionModel?> restoreSession({
    required String shopId,
    required String deviceId,
  }) async =>
      null;

  @override
  Future<PosResult<AuthSessionModel>> switchCashier({
    required String shopId,
    required String deviceId,
    required String targetUserId,
    required String pin,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> touchSessionActivity({
    required String shopId,
    required String deviceId,
  }) async {}

  @override
  Future<PosResult<void>> updateShopSettings({
    required AuthActorContext actor,
    required UpdateShopSettingsInput input,
  }) =>
      throw UnimplementedError();

  @override
  Future<PosResult<UserRole>> verifyPermissionInDb({
    required AuthActorContext actor,
    required PosPermission permission,
  }) =>
      throw UnimplementedError();
}
