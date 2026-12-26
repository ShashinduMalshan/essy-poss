import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/credential_hasher.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_models.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';
import 'package:essy_pos_flutter/features/categories/presentation/category_providers.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_providers.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Phase 3B-2A — Authentication Session Management & SEC-04 Enforcement',
      () {
    test(
      'initial unauthenticated startup, valid restoration, and rejection of invalid/logged-out/locked/inactive/wrong-device sessions',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 4, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        // Seed starter shop WITHOUT an initial auth_sessions row.
        final initializer = DatabaseInitializer(
          database: db,
          timeProvider: clock,
          seedAuthenticatedSession: false,
        );
        await initializer.ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
          ],
        );
        addTearDown(container.dispose);

        final controller =
            container.read(authSessionControllerProvider.notifier);

        // 1. Initial unauthenticated startup (no auth_sessions row in SQLite)
        await controller.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);
        expect(container.read(activeCartScopeProvider), isNull);
        expect(container.read(authenticatedCheckoutContextProvider), isNull);
        expect(container.read(authenticatedInventoryContextProvider), isNull);

        // Even if secure storage has a stale user ID marker, session MUST NOT restore!
        await store.writeSecret(
          key: PlatformSecureCredentialStore.activeCashierUserIdKey,
          value: snap.activeUserId,
        );
        await controller.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );

        // 2. Authenticate with valid PIN -> authenticated state with validated context
        final loginRes = await controller.authenticateWithPin(
          userId: snap.activeUserId,
          pin: '1234',
        );
        expect(loginRes, isA<PosSuccess<AuthenticatedSessionContext>>());
        final authState = container.read(authSessionControllerProvider);
        expect(authState.status, AuthSessionStatus.authenticated);
        expect(authState.session, isNotNull);
        expect(authState.session!.shopId, snap.shopId);
        expect(authState.session!.userId, snap.activeUserId);
        expect(authState.session!.deviceId, snap.deviceId);
        expect(authState.session!.role, UserRole.OWNER);
        expect(
          authState.session!.authenticatedAtEpochMs,
          clock.nowEpochMs(),
        );
        expect(authState.session!.lastActivityEpochMs, clock.nowEpochMs());

        // 3. Successful session restoration from persisted SQLite auth_sessions
        await controller.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.authenticated,
        );

        // 4. Locked session rejection on restoration
        await controller.lockSession();
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.locked,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);
        await controller.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.locked,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);

        // 5. Logged-out session rejection on restoration
        await controller.logout();
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );
        expect(
          await store.readSecret(
            key: PlatformSecureCredentialStore.activeCashierUserIdKey,
          ),
          isNull,
        );
        await controller.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );

        // Re-authenticate before testing user/membership/device invalidation
        expect(
          await controller.authenticateWithPin(
            userId: snap.activeUserId,
            pin: '1234',
          ),
          isA<PosSuccess<AuthenticatedSessionContext>>(),
        );

        // 6. Inactive membership rejection
        await (db.update(db.shopMembers)
              ..where(
                (t) =>
                    t.shopId.equals(snap.shopId) &
                    t.userId.equals(snap.activeUserId),
              ))
            .write(const ShopMembersCompanion(isActive: Value(false)));
        await controller.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );
        final inactiveMemberLogin = await controller.authenticateWithPin(
          userId: snap.activeUserId,
          pin: '1234',
        );
        expect(
          (inactiveMemberLogin as PosError<AuthenticatedSessionContext>).code,
          'membershipNotFound',
        );
        // Restore membership
        await (db.update(db.shopMembers)
              ..where(
                (t) =>
                    t.shopId.equals(snap.shopId) &
                    t.userId.equals(snap.activeUserId),
              ))
            .write(const ShopMembersCompanion(isActive: Value(true)));

        // 7. Inactive user rejection
        await (db.update(db.users)
              ..where((t) => t.id.equals(snap.activeUserId)))
            .write(const UsersCompanion(isActive: Value(false)));
        await controller.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );
        final inactiveUserLogin = await controller.authenticateWithPin(
          userId: snap.activeUserId,
          pin: '1234',
        );
        expect(
          (inactiveUserLogin as PosError<AuthenticatedSessionContext>).code,
          'userInactive',
        );
        // Restore user active
        await (db.update(db.users)
              ..where((t) => t.id.equals(snap.activeUserId)))
            .write(const UsersCompanion(isActive: Value(true)));

        // 8. Wrong-shop device rejection
        final now = clock.nowEpochMs();
        await db.into(db.shops).insert(
              ShopsCompanion.insert(
                id: 'other-shop-3b2a',
                name: 'Foreign Shop',
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );
        await db.into(db.devices).insert(
              DevicesCompanion.insert(
                id: 'foreign-device-3b2a',
                shopId: 'other-shop-3b2a',
                deviceName: 'Foreign Counter',
                deviceCode: 'F1',
                registeredAtEpochMs: now,
              ),
            );
        // Even if a rogue auth_sessions row points foreign-device-3b2a at snap.shopId:
        await db.into(db.authSessions).insert(
              AuthSessionsCompanion.insert(
                deviceId: 'foreign-device-3b2a',
                shopId: snap.shopId,
                userId: snap.activeUserId,
                sessionState: AuthSessionState.AUTHENTICATED,
                lastActivityEpochMs: now,
                authenticatedAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
              mode: InsertMode.insertOrReplace,
            );
        await controller.initializeSession(
          shopId: snap.shopId,
          deviceId: 'foreign-device-3b2a',
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.unauthenticated,
        );
        final wrongDeviceLogin = await controller.authenticateWithPin(
          userId: snap.activeUserId,
          pin: '1234',
        );
        expect(
          (wrongDeviceLogin as PosError<AuthenticatedSessionContext>).code,
          'deviceNotFound',
        );
      },
    );

    test(
      'persists session across real file-backed SQLite restart, executes PBKDF2 off-main-isolate without UI stall, and serializes concurrent auth attempts',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('essy_3b2a_');
        addTearDown(() => tempDir.delete(recursive: true));
        final dbFile = File(p.join(tempDir.path, 'session_restart.db'));
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 5, 0, 0).millisecondsSinceEpoch,
        );
        final store = InMemorySecureCredentialStore();

        late String shopId;
        late String deviceId;
        late String ownerId;

        // 1. Session 1: Authenticate on file-backed DB and close
        final db1 = EssyPosDatabase.openFileSync(dbFile);
        final c1 = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db1),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
          ],
        );
        try {
          final init = DatabaseInitializer(
            database: db1,
            timeProvider: clock,
            seedAuthenticatedSession: false,
          );
          await init.ensureInitialized();
          final snap = (await db1.loadFoundationSnapshot())!;
          shopId = snap.shopId;
          deviceId = snap.deviceId;
          ownerId = snap.activeUserId;

          // Verify off-main-isolate PBKDF2 does not block event loop microtasks/timers
          var mainIsolateTicks = 0;
          final tickTimer = Timer.periodic(
            const Duration(milliseconds: 2),
            (_) => mainIsolateTicks++,
          );
          try {
            final authFuture = c1
                .read(authSessionControllerProvider.notifier)
                .authenticateWithPin(userId: ownerId, pin: '1234');
            // Verify Kotlin-compatible PBKDF2 format via Isolate.run directly too
            final hash = await CredentialHasher.hashSecretAsync('5678');
            expect(hash.startsWith('32000:'), isTrue);
            expect(
                await CredentialHasher.verifySecretAsync('5678', hash), isTrue);
            expect(await CredentialHasher.verifySecretAsync('0000', hash),
                isFalse);

            final loginRes = await authFuture;
            expect(loginRes, isA<PosSuccess<AuthenticatedSessionContext>>());
          } finally {
            tickTimer.cancel();
          }
          expect(mainIsolateTicks, greaterThan(0));
        } finally {
          c1.dispose();
          await db1.close();
        }

        // 2. Session 2: Cold restart -> restores authenticated session cleanly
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
          final restored = c2.read(authSessionControllerProvider);
          expect(restored.status, AuthSessionStatus.authenticated);
          expect(restored.session!.userId, ownerId);
          expect(restored.session!.role, UserRole.OWNER);

          // Concurrent wrong-PIN attempts through controller cannot corrupt lockout counter
          await c2.read(authSessionControllerProvider.notifier).logout();
          final results = await Future.wait(
            List.generate(
              6,
              (_) => c2
                  .read(authSessionControllerProvider.notifier)
                  .authenticateWithPin(userId: ownerId, pin: '9999'),
            ),
          );
          expect(
            results.every((r) => r is PosError<AuthenticatedSessionContext>),
            isTrue,
          );
          expect(
            results
                .whereType<PosError<AuthenticatedSessionContext>>()
                .any((e) => e.code == 'pinLockedOut'),
            isTrue,
          );

          final userRow = await (db2.select(db2.users)
                ..where((t) => t.id.equals(ownerId)))
              .getSingle();
          expect(userRow.failedPinAttempts, 5);
          expect(userRow.pinLockedUntilEpochMs, isNotNull);
        } finally {
          c2.dispose();
          await db2.close();
        }
      },
    );

    test(
      'inactivity timeout locks session without deleting carts, throttles activity writes, and unlocks with valid PIN',
      () async {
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

        final snap =
            (await container.read(shopFoundationBootstrapProvider.future))!;
        final authController =
            container.read(authSessionControllerProvider.notifier);
        await authController.initializeSession(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.authenticated,
        );

        // Add item to Owner's cart
        final biscuit =
            (await container.read(productRepositoryProvider).findByExactBarcode(
                  shopId: snap.shopId,
                  barcode: '4791016001190',
                ))!;
        await container.read(cartControllerProvider).addProduct(
              biscuit.id,
              quantityMilli: 2000,
            );

        // Activity within 15s throttle does NOT trigger unnecessary DB writes
        clock.setEpochMs(clock.nowEpochMs() + 5000);
        final persistedEarly = await authController.recordUserActivity();
        expect(persistedEarly, isFalse);

        // Activity after 15s throttle DOES persist last_activity_epoch_ms
        clock.setEpochMs(clock.nowEpochMs() + 15000);
        final persistedAfterThrottle =
            await authController.recordUserActivity();
        expect(persistedAfterThrottle, isTrue);

        // Advance clock past default 300s inactivity_lock_seconds -> auto-locks!
        clock.setEpochMs(clock.nowEpochMs() + 301 * 1000);
        final lockedNow = await authController.checkInactivityNow();
        expect(lockedNow, isTrue);
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.locked,
        );
        expect(container.read(authenticatedSessionContextProvider), isNull);

        // Unfinished cart is preserved in SQLite while locked!
        final cartWhileLocked =
            await container.read(cartRepositoryProvider).getCart(
                  CartScope(
                    shopId: snap.shopId,
                    cashierId: snap.activeUserId,
                    deviceId: snap.deviceId,
                  ),
                );
        expect(cartWhileLocked.itemCount, 1);
        expect(cartWhileLocked.items.single.quantityMilli, 2000);

        // Wrong PIN keeps terminal locked
        final wrongUnlock = await authController.unlockWithPin(pin: '9999');
        expect(
          (wrongUnlock as PosError<AuthenticatedSessionContext>).code,
          'invalidPin',
        );
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.locked,
        );

        // Valid PIN unlocks session and restores cart access
        final okUnlock = await authController.unlockWithPin(pin: '1234');
        expect(okUnlock, isA<PosSuccess<AuthenticatedSessionContext>>());
        expect(
          container.read(authSessionControllerProvider).status,
          AuthSessionStatus.authenticated,
        );
        final restoredCart = await container.read(activeCartProvider.future);
        expect(restoredCart.itemCount, 1);
        expect(restoredCart.items.single.quantityMilli, 2000);
      },
    );

    test(
      'cashier switching preserves per-cashier carts, checkout recovery tokens, and cross-cashier sales isolation',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 7, 0, 0).millisecondsSinceEpoch,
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
        final prodRepo = container.read(productRepositoryProvider);
        final biscuit = (await prodRepo.findByExactBarcode(
          shopId: snap.shopId,
          barcode: '4791016001190', // Rs. 170.00
        ))!;
        final milk = (await prodRepo.findByExactBarcode(
          shopId: snap.shopId,
          barcode: '4791045001123', // Rs. 1,050.00
        ))!;

        // 1. Owner completes Sale A, then starts a new cart + unresolved checkout token
        await container.read(cartControllerProvider).addProduct(biscuit.id);
        final ownerSaleRes = await container
            .read(checkoutControllerProvider.notifier)
            .submitCashCheckout(cashReceivedCents: 20000);
        final ownerSaleId =
            (ownerSaleRes as PosSuccess<CheckoutResult>).data.receipt.saleId;

        await container.read(cartControllerProvider).addProduct(
              milk.id,
              quantityMilli: 2000,
            );
        final ownerPendingToken = (await container
            .read(checkoutControllerProvider.notifier)
            .ensureSessionToken())!;

        // 2. Reject switching with wrong PIN -> Owner session stays intact!
        final badSwitch = await authController.switchCashier(
          targetUserId: cashierUser.id,
          pin: '9999',
        );
        expect(
          (badSwitch as PosError<AuthenticatedSessionContext>).code,
          'invalidPin',
        );
        expect(
          container.read(authenticatedSessionContextProvider)!.userId,
          snap.activeUserId,
        );

        // 3. Switch to Cashier 1 with valid PIN ('0000')
        final switchToCashier = await authController.switchCashier(
          targetUserId: cashierUser.id,
          pin: '0000',
        );
        expect(switchToCashier, isA<PosSuccess<AuthenticatedSessionContext>>());
        expect(
          container.read(authenticatedSessionContextProvider)!.userId,
          cashierUser.id,
        );
        expect(
          container.read(authenticatedSessionContextProvider)!.role,
          UserRole.CASHIER,
        );

        // Cashier 1 sees empty cart (Owner's cart untouched!)
        final cashierInitialCart = await container
            .read(cartRepositoryProvider)
            .getCart(container.read(activeCartScopeProvider)!);
        expect(cashierInitialCart.isEmpty, isTrue);

        // Cashier 1 adds biscuit & completes Sale B
        await container.read(cartControllerProvider).addProduct(biscuit.id);
        final cashierSaleRes = await container
            .read(checkoutControllerProvider.notifier)
            .submitCashCheckout(cashReceivedCents: 20000);
        final cashierSaleId =
            (cashierSaleRes as PosSuccess<CheckoutResult>).data.receipt.saleId;

        // Cross-cashier sales isolation: Cashier 1 sees ONLY Sale B, CANNOT read Sale A!
        final cashierReceipts = await container
            .read(checkoutRepositoryProvider)
            .watchRecentReceipts(
              shopId: snap.shopId,
              requestingUserId: cashierUser.id,
            )
            .first;
        expect(cashierReceipts.map((r) => r.saleId), [cashierSaleId]);
        expect(
          await container.read(checkoutRepositoryProvider).getReceiptBySaleId(
                shopId: snap.shopId,
                saleId: ownerSaleId,
                requestingUserId: cashierUser.id,
              ),
          isNull,
        );

        // 4. Switch back to Owner ('1234') -> Owner's unfinished cart AND unresolved
        //    checkout recovery token are completely preserved!
        final switchBack = await authController.switchCashier(
          targetUserId: snap.activeUserId,
          pin: '1234',
        );
        expect(switchBack, isA<PosSuccess<AuthenticatedSessionContext>>());
        final ownerRestoredCart = await container
            .read(cartRepositoryProvider)
            .getCart(container.read(activeCartScopeProvider)!);
        expect(ownerRestoredCart.itemCount, 1);
        expect(ownerRestoredCart.items.single.productId, milk.id);
        expect(ownerRestoredCart.items.single.quantityMilli, 2000);

        final recoveredToken = (await container
            .read(checkoutControllerProvider.notifier)
            .ensureSessionToken())!;
        expect(recoveredToken, ownerPendingToken);

        // Owner sees BOTH Sale A and Sale B
        final ownerReceipts = await container
            .read(checkoutRepositoryProvider)
            .watchRecentReceipts(
              shopId: snap.shopId,
              requestingUserId: snap.activeUserId,
            )
            .first;
        expect(ownerReceipts.length, 2);
        expect(
          ownerReceipts.map((r) => r.saleId).toSet(),
          {ownerSaleId, cashierSaleId},
        );
      },
    );

    test(
      'SEC-04: rejects EVERY protected repository operation when auth_sessions is missing, locked, logged out, or expired',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 8, 0, 0).millisecondsSinceEpoch,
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

        final prodRepo = container.read(productRepositoryProvider);
        final catRepo = container.read(categoryRepositoryProvider);
        final invRepo = container.read(inventoryRepositoryProvider);
        final checkoutRepo = container.read(checkoutRepositoryProvider);
        final cashierRepo = container.read(cashierRepositoryProvider);
        final authRepo = container.read(authRepositoryProvider);

        final biscuit = (await prodRepo.findByExactBarcode(
          shopId: snap.shopId,
          barcode: '4791016001190',
        ))!;
        final cat = (await catRepo.listCategories(shopId: snap.shopId)).first;

        // Complete one sale while authenticated so we can test receipt read blocking
        await container.read(cartControllerProvider).addProduct(biscuit.id);
        final saleRes = await container
            .read(checkoutControllerProvider.notifier)
            .submitCashCheckout(cashReceivedCents: 20000);
        final receipt = (saleRes as PosSuccess<CheckoutResult>).data.receipt;

        // Re-add item to cart so checkout attempts would otherwise be valid
        await container.read(cartControllerProvider).addProduct(biscuit.id);

        final actor = AuthActorContext(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
          userId: snap.activeUserId,
        );
        final checkoutCtx = AuthenticatedCheckoutContext(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
          cashierId: snap.activeUserId,
        );
        final invCtx = InventoryOperationContext(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
          userId: snap.activeUserId,
        );

        Future<void> assertAllProtectedOpsRejected(String expectedCode) async {
          expect(
            (await prodRepo.createProduct(
              CreateProductInput(
                shopId: snap.shopId,
                deviceId: snap.deviceId,
                userId: snap.activeUserId,
                name: 'Blocked Product',
                sellingPriceCents: 10000,
                openingStockMilli: 1000,
                minStockMilli: 0,
                unitType: UnitType.PCS,
              ),
            ) as PosError<ProductModel>)
                .code,
            expectedCode,
          );
          expect(
            (await prodRepo.updateProduct(
              UpdateProductInput(
                shopId: snap.shopId,
                deviceId: snap.deviceId,
                userId: snap.activeUserId,
                productId: biscuit.id,
                name: 'Tampered',
                sellingPriceCents: 500,
                minStockMilli: 0,
                unitType: biscuit.unitType,
              ),
            ) as PosError<ProductModel>)
                .code,
            expectedCode,
          );
          expect(
            (await prodRepo.setProductActiveStatus(
              shopId: snap.shopId,
              deviceId: snap.deviceId,
              userId: snap.activeUserId,
              productId: biscuit.id,
              isActive: false,
            ) as PosError<ProductModel>)
                .code,
            expectedCode,
          );
          expect(
            (await catRepo.createCategory(
              shopId: snap.shopId,
              deviceId: snap.deviceId,
              userId: snap.activeUserId,
              name: 'Blocked Cat',
            ) as PosError<CategoryModel>)
                .code,
            expectedCode,
          );
          expect(
            (await catRepo.updateCategory(
              shopId: snap.shopId,
              deviceId: snap.deviceId,
              userId: snap.activeUserId,
              categoryId: cat.id,
              name: 'Tampered Cat',
            ) as PosError<CategoryModel>)
                .code,
            expectedCode,
          );
          expect(
            (await invRepo.recordStockAdjustment(
              context: invCtx,
              request: StockAdjustmentRequest(
                clientOperationId: 'op-blocked-$expectedCode',
                productId: biscuit.id,
                movementType: StockMovementType.PURCHASE_RECEIVED,
                quantityMilli: 1000,
              ),
            ) as PosError<StockAdjustmentResult>)
                .code,
            expectedCode,
          );
          expect(
            (await checkoutRepo.getOrCreateCheckoutSession(context: checkoutCtx)
                    as PosError<String>)
                .code,
            expectedCode,
          );
          expect(
            (await checkoutRepo.completeCashSale(
              context: checkoutCtx,
              request: CheckoutRequest(
                clientTransactionId: 'tx-blocked-$expectedCode',
                cashReceivedCents: 50000,
              ),
            ) as PosError<CheckoutResult>)
                .code,
            expectedCode,
          );
          expect(
            await checkoutRepo.getReceiptBySaleId(
              shopId: snap.shopId,
              saleId: receipt.saleId,
              requestingUserId: snap.activeUserId,
            ),
            isNull,
          );
          expect(
            await checkoutRepo.getReceiptByClientTransactionId(
              shopId: snap.shopId,
              clientTransactionId: receipt.clientTransactionId,
              requestingUserId: snap.activeUserId,
            ),
            isNull,
          );
          expect(
            await checkoutRepo
                .watchRecentReceipts(
                  shopId: snap.shopId,
                  requestingUserId: snap.activeUserId,
                )
                .first,
            isEmpty,
          );
          expect(
            (await cashierRepo.listShopCashiers(actor: actor)
                    as PosError<List<CashierAccountModel>>)
                .code,
            expectedCode,
          );
          expect(
            (await authRepo.updateShopSettings(
              actor: actor,
              input: const UpdateShopSettingsInput(inactivityLockSeconds: 60),
            ) as PosError<void>)
                .code,
            expectedCode,
          );
        }

        // Case A: LOCKED session
        await authController.lockSession();
        await assertAllProtectedOpsRejected('sessionNotAuthenticated');

        // Case B: LOGGED_OUT session
        await authController.logout();
        await assertAllProtectedOpsRejected('sessionNotAuthenticated');

        // Case C: Missing auth_sessions row
        await db.delete(db.authSessions).go();
        await assertAllProtectedOpsRejected('sessionNotAuthenticated');

        // Case D: Expired AUTHENTICATED session (past 300s inactivity_lock_seconds)
        expect(
          await authController.authenticateWithPin(
            userId: snap.activeUserId,
            pin: '1234',
          ),
          isA<PosSuccess<AuthenticatedSessionContext>>(),
        );
        clock.setEpochMs(clock.nowEpochMs() + 305 * 1000);
        await assertAllProtectedOpsRejected('sessionExpired');
      },
    );
  });
}
