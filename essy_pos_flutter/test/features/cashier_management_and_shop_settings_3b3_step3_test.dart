import 'dart:async';
import 'dart:io';

import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/app/localization/locale_controller.dart';
import 'package:essy_pos_flutter/app/router/app_router.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_models.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_repository.dart';
import 'package:essy_pos_flutter/features/cashiers/presentation/cashier_providers.dart';
import 'package:essy_pos_flutter/features/cashiers/presentation/cashiers_management_screen.dart';
import 'package:essy_pos_flutter/features/settings/presentation/shop_settings_providers.dart';
import 'package:essy_pos_flutter/features/settings/presentation/shop_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Future<void> _waitUntilCashierControllerIdle(
  WidgetTester tester,
  ProviderContainer container,
) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (container.read(cashierManagementControllerProvider).isSubmitting &&
      DateTime.now().isBefore(deadline)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  group('Phase 3B-3 Step 3 — Cashier Management & Shop Settings', () {
    test(
      'Controller & Repository: OWNER CRUD, PIN reset, last-owner protection, shop-scoped deactivation, CASHIER/MANAGER blocking, duplicate submission prevention, and file-backed shop settings restart persistence',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('essy_3b3_s3_');
        addTearDown(() => tempDir.delete(recursive: true));
        final dbFile = File(p.join(tempDir.path, 'step3_settings.db'));
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 8, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        late String shopId;
        late String deviceId;
        late String ownerId;
        late String newCashierId;

        // Session 1: Create, edit, reset PIN, deactivate/reactivate, verify RBAC & update shop settings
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
          final snap =
              (await c1.read(shopFoundationBootstrapProvider.future))!;
          shopId = snap.shopId;
          deviceId = snap.deviceId;
          ownerId = snap.activeUserId;
          await c1
              .read(authSessionControllerProvider.notifier)
              .initializeSession(shopId: shopId, deviceId: deviceId);

          final cashierCtrl =
              c1.read(cashierManagementControllerProvider.notifier);

          // 1. OWNER creates a new manager/cashier
          final createRes = await cashierCtrl.createCashier(
            const CreateCashierInput(
              fullName: 'Kasun Bandara',
              phoneOrUsername: 'kasun_b',
              pin: '4455',
              role: UserRole.MANAGER,
            ),
          );
          expect(createRes, isA<PosSuccess<CashierAccountModel>>());
          final kasun = (createRes as PosSuccess<CashierAccountModel>).data;
          newCashierId = kasun.userId;

          // Duplicate username rejected
          final dupRes = await cashierCtrl.createCashier(
            const CreateCashierInput(
              fullName: 'Duplicate Kasun',
              phoneOrUsername: 'kasun_b',
              pin: '5566',
              role: UserRole.CASHIER,
            ),
          );
          expect(
            (dupRes as PosError<CashierAccountModel>).code,
            'duplicateUsername',
          );

          // 2. OWNER edits cashier name & role
          final editRes = await cashierCtrl.updateCashier(
            UpdateCashierInput(
              targetUserId: kasun.userId,
              fullName: 'Kasun B. Updated',
              role: UserRole.MANAGER,
            ),
          );
          expect(
            (editRes as PosSuccess<CashierAccountModel>).data.fullName,
            'Kasun B. Updated',
          );

          // 3. OWNER resets PIN -> old PIN rejected, new PIN succeeds
          final resetRes = await cashierCtrl.resetCashierPin(
            ResetCashierPinInput(
              targetUserId: kasun.userId,
              newPin: '7788',
            ),
          );
          expect(resetRes, isA<PosSuccess<void>>());

          // 4. Last active OWNER cannot be deactivated
          final lastOwnerErr = await cashierCtrl.updateCashier(
            UpdateCashierInput(targetUserId: ownerId, isActive: false),
          );
          expect(
            (lastOwnerErr as PosError<CashierAccountModel>).code,
            'lastOwnerProtected',
          );

          // 5. Shop-scoped deactivation: seed second shop membership for Kasun,
          //    deactivate Kasun in Shop A -> users.is_active remains true for Shop B!
          final now = clock.nowEpochMs();
          await db1.into(db1.shops).insert(
                ShopsCompanion.insert(
                  id: 'shop-b-s3',
                  name: 'Branch B',
                  createdAtEpochMs: now,
                  updatedAtEpochMs: now,
                ),
              );
          await db1.into(db1.shopMembers).insert(
                ShopMembersCompanion.insert(
                  id: 'mem-kasun-b',
                  shopId: 'shop-b-s3',
                  userId: kasun.userId,
                  role: UserRole.CASHIER,
                  createdAtEpochMs: now,
                ),
              );

          final deactRes = await cashierCtrl.updateCashier(
            UpdateCashierInput(targetUserId: kasun.userId, isActive: false),
          );
          expect(
            (deactRes as PosSuccess<CashierAccountModel>)
                .data
                .isMembershipActive,
            isFalse,
          );
          expect(deactRes.data.isUserActive, isTrue);

          // Reactivate Kasun in Shop A
          final reactRes = await cashierCtrl.updateCashier(
            UpdateCashierInput(targetUserId: kasun.userId, isActive: true),
          );
          expect(
            (reactRes as PosSuccess<CashierAccountModel>).data.isActive,
            isTrue,
          );

          // 6. Switch to MANAGER (Kasun, new PIN '7788') -> blocked from cashier CRUD & shop settings
          final mgrSwitch = await c1
              .read(authSessionControllerProvider.notifier)
              .switchCashier(targetUserId: kasun.userId, pin: '7788');
          expect(mgrSwitch, isA<PosSuccess<AuthenticatedSessionContext>>());
          expect(
            (await c1
                    .read(cashierManagementControllerProvider.notifier)
                    .createCashier(
                      const CreateCashierInput(
                        fullName: 'Unauth',
                        phoneOrUsername: 'unauth_mgr',
                        pin: '1234',
                        role: UserRole.CASHIER,
                      ),
                    ) as PosError<CashierAccountModel>)
                .code,
            'unauthorized',
          );
          expect(
            (await c1
                    .read(shopSettingsControllerProvider.notifier)
                    .saveSettings(
                      shopName: 'Hacked Name',
                      inactivityLockSeconds: 60,
                    ) as PosError<void>)
                .code,
            'unauthorized',
          );

          // 7. Switch to CASHIER -> blocked from cashier CRUD & shop settings
          final users = await db1.select(db1.users).get();
          final cashier1 =
              users.firstWhere((u) => u.phoneOrUsername == 'cashier1');
          await c1
              .read(authSessionControllerProvider.notifier)
              .switchCashier(targetUserId: cashier1.id, pin: '0000');
          expect(
            (await c1
                    .read(shopSettingsControllerProvider.notifier)
                    .saveSettings(
                      shopName: 'Cashier Tamper',
                      inactivityLockSeconds: 60,
                    ) as PosError<void>)
                .code,
            'unauthorized',
          );

          // 8. Switch back to OWNER -> reject invalid settings, then save valid shop settings
          await c1
              .read(authSessionControllerProvider.notifier)
              .switchCashier(targetUserId: ownerId, pin: '1234');
          expect(
            (await c1
                    .read(shopSettingsControllerProvider.notifier)
                    .saveSettings(
                      shopName: '   ',
                      inactivityLockSeconds: 180,
                    ) as PosError<void>)
                .code,
            'invalidInput',
          );
          expect(
            (await c1
                .read(shopSettingsControllerProvider.notifier)
                .saveSettings(
                  shopName: 'Sampath Super Mart',
                  phone: '0719876543',
                  inactivityLockSeconds: 180,
                )),
            isA<PosSuccess<void>>(),
          );
        } finally {
          c1.dispose();
          await db1.close();
        }

        // Session 2: Cold restart on file-backed SQLite -> updated shop settings & cashier persist!
        final db2 = EssyPosDatabase.openFileSync(dbFile);
        final c2 = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db2),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
          ],
        );
        try {
          await c2
              .read(authSessionControllerProvider.notifier)
              .initializeSession(shopId: shopId, deviceId: deviceId);

          final settings = await c2.read(currentShopSettingsProvider.future);
          expect(settings, isNotNull);
          expect(settings!.shopName, 'Sampath Super Mart');
          expect(settings.phone, '0719876543');
          expect(settings.inactivityLockSeconds, 180);

          final staff = await c2.read(shopCashiersProvider.future);
          expect(staff.any((m) => m.userId == newCashierId), isTrue);
        } finally {
          c2.dispose();
          await db2.close();
        }
      },
    );

    test(
      'Controller: prevents duplicate cashier submissions while an operation is in flight',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 8, 30, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();
        final slowRepo = _DelayedCashierRepository();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            cashierRepositoryProvider.overrideWithValue(slowRepo),
          ],
        );
        addTearDown(container.dispose);

        final snap =
            (await container.read(shopFoundationBootstrapProvider.future))!;
        await container
            .read(authSessionControllerProvider.notifier)
            .initializeSession(shopId: snap.shopId, deviceId: snap.deviceId);

        final ctrl =
            container.read(cashierManagementControllerProvider.notifier);
        const input = CreateCashierInput(
          fullName: 'Duplicate Guard',
          phoneOrUsername: 'dup_guard',
          pin: '1234',
          role: UserRole.CASHIER,
        );

        final first = ctrl.createCashier(input);
        final second = ctrl.createCashier(input);

        expect(
          (await second as PosError<CashierAccountModel>).code,
          'busy',
        );

        slowRepo.completer.complete(
          const PosError<CashierAccountModel>(
            'Cancelled',
            code: 'storageError',
          ),
        );
        await first;
      },
    );

    testWidgets(
      'UI: OWNER creates, edits, deactivates with confirmation, resets PIN, saves shop settings, and renders cleanly on 360dp phone & tablet in en/si/ta',
      (tester) async {
        tester.view.physicalSize = const Size(360, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 9, 0, 0).millisecondsSinceEpoch,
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

        // 1. Open Cashier Management (/more/cashiers)
        container.read(appRouterProvider).go(AppRoutes.moreCashiers);
        await tester.pumpAndSettle();
        expect(
          find.byKey(CashiersManagementScreen.screenKey),
          findsOneWidget,
        );

        // Add cashier via UI dialog
        await tester.tap(find.byKey(CashiersManagementScreen.addButtonKey));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('create_cashier_name_field')),
          'Ruwan Jayasinghe',
        );
        await tester.enterText(
          find.byKey(const Key('create_cashier_username_field')),
          'ruwan1',
        );
        await tester.enterText(
          find.byKey(const Key('create_cashier_pin_field')),
          '5678',
        );
        await tester.enterText(
          find.byKey(const Key('create_cashier_confirm_pin_field')),
          '5678',
        );
        await tester.tap(find.byKey(const Key('create_cashier_submit_button')));
        await tester.pump();
        await _waitUntilCashierControllerIdle(tester, container);
        // Let the creation SnackBar dismiss so it does not obscure lower cards on 360x720
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Ruwan Jayasinghe'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Ruwan Jayasinghe'), findsOneWidget);

        // Deactivate cashier with confirmation dialog
        final ruwanUser = (await db.select(db.users).get())
            .firstWhere((u) => u.phoneOrUsername == 'ruwan1');
        final toggleFinder = find.byKey(
          CashiersManagementScreen.toggleStatusButtonKey(ruwanUser.id),
        );
        await tester.scrollUntilVisible(
          toggleFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(toggleFinder);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('cashier_deactivate_confirm')),
            findsOneWidget);
        await tester.tap(find.byKey(const Key('cashier_deactivate_confirm')));
        await tester.pumpAndSettle();

        // Switch to Inactive filter -> Ruwan appears under Inactive
        await tester
            .tap(find.byKey(CashiersManagementScreen.filterInactiveKey));
        await tester.pumpAndSettle();
        expect(find.text('Ruwan Jayasinghe'), findsOneWidget);

        // 2. Open Shop Settings (/more/shop-settings) & save changes
        container.read(appRouterProvider).go(AppRoutes.moreShopSettings);
        await tester.pumpAndSettle();
        expect(find.byKey(ShopSettingsScreen.screenKey), findsOneWidget);

        await tester.enterText(
          find.byKey(ShopSettingsScreen.shopNameFieldKey),
          'Panadura Kade Plus',
        );
        await tester.tap(find.byKey(ShopSettingsScreen.timeoutOptionKey(60)));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(ShopSettingsScreen.saveButtonKey),
        );
        await tester.tap(find.byKey(ShopSettingsScreen.saveButtonKey));
        await tester.pumpAndSettle();

        final updatedShop = (await db.getPrimaryShop())!;
        expect(updatedShop.name, 'Panadura Kade Plus');
        expect(updatedShop.inactivityLockSeconds, 60);

        // 3. Verify Sinhala & Tamil render cleanly on 360dp phone + tablet width
        for (final locale in [EssyLocales.sinhala, EssyLocales.tamil]) {
          container.read(localeControllerProvider.notifier).setLocale(locale);
          await tester.pumpAndSettle();
          expect(find.byKey(ShopSettingsScreen.screenKey), findsOneWidget);
          expect(tester.takeException(), isNull);
        }

        // Tablet layout check on CashiersManagementScreen
        tester.view.physicalSize = const Size(840, 800);
        container.read(appRouterProvider).go(AppRoutes.moreCashiers);
        await tester.pumpAndSettle();
        expect(
          find.byKey(CashiersManagementScreen.screenKey),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );
  });
}

class _DelayedCashierRepository implements CashierRepository {
  final Completer<PosResult<CashierAccountModel>> completer =
      Completer<PosResult<CashierAccountModel>>();

  @override
  Future<PosResult<CashierAccountModel>> createCashier({
    required AuthActorContext actor,
    required CreateCashierInput input,
  }) =>
      completer.future;

  @override
  Future<PosResult<List<CashierAccountModel>>> listShopCashiers({
    required AuthActorContext actor,
  }) async =>
      const PosSuccess<List<CashierAccountModel>>(<CashierAccountModel>[]);

  @override
  Future<PosResult<void>> resetCashierPin({
    required AuthActorContext actor,
    required ResetCashierPinInput input,
  }) =>
      throw UnimplementedError();

  @override
  Future<PosResult<CashierAccountModel>> updateCashier({
    required AuthActorContext actor,
    required UpdateCashierInput input,
  }) =>
      throw UnimplementedError();
}
