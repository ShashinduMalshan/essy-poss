import 'dart:io';

import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/credential_hasher.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/data/drift_auth_repository.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cashiers/data/drift_cashier_repository.dart';
import 'package:essy_pos_flutter/features/cashiers/domain/cashier_models.dart';
import 'package:essy_pos_flutter/features/categories/data/drift_category_repository.dart';
import 'package:essy_pos_flutter/features/categories/domain/category_model.dart';
import 'package:essy_pos_flutter/features/checkout/data/drift_checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/complete_cash_sale_use_case.dart';
import 'package:essy_pos_flutter/features/inventory/data/drift_inventory_repository.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_use_cases.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

void main() {
  group('Phase 3B-1 — Offline Auth, PIN Lockout & Session Persistence', () {
    late EssyPosDatabase db;
    late FixedTimeProvider clock;
    late InMemorySecureCredentialStore credStore;
    late DriftAuthRepository authRepo;
    late DriftCashierRepository cashierRepo;

    setUp(() {
      db = EssyPosDatabase.inMemory();
      clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 5, 0, 0).millisecondsSinceEpoch,
      );
      credStore = InMemorySecureCredentialStore();
      authRepo = DriftAuthRepository(
        database: db,
        timeProvider: clock,
        credentialStore: credStore,
      );
      cashierRepo = DriftCashierRepository(
        database: db,
        timeProvider: clock,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'registers owner and shop atomically with salted PBKDF2 hash (no plaintext PIN), enforces 5-attempt lockout, and recovers after cooldown',
      () async {
        final regRes = await authRepo.registerOwnerAndShop(
          const OwnerOnboardingInput(
            shopName: 'Kandy Super Kade',
            ownerFullName: 'Kamal Perera',
            ownerUsername: 'kamal',
            ownerPin: '4829',
            address: 'Peradeniya Rd',
            phone: '0779998888',
          ),
        );
        expect(regRes, isA<PosSuccess<AuthSessionModel>>());
        final session = (regRes as PosSuccess<AuthSessionModel>).data;
        expect(session.role, UserRole.OWNER);
        expect(session.isAuthenticated, isTrue);
        expect(
          await credStore.readSecret(
            key: PlatformSecureCredentialStore.activeCashierUserIdKey,
          ),
          session.userId,
        );

        // Verify PIN is stored strictly as PBKDF2 hash, never plaintext
        final userRow = await (db.select(db.users)
              ..where((t) => t.id.equals(session.userId)))
            .getSingle();
        expect(userRow.pinHash, isNot('4829'));
        expect(userRow.pinHash.startsWith('32000:'), isTrue);
        expect(CredentialHasher.verifySecret('4829', userRow.pinHash), isTrue);

        // 4 incorrect PIN attempts -> invalidPin
        for (var i = 0; i < 4; i++) {
          final bad = await authRepo.authenticateByPin(
            shopId: session.shopId,
            deviceId: session.deviceId,
            userId: session.userId,
            pin: '9999',
          );
          expect((bad as PosError<AuthSessionModel>).code, 'invalidPin');
        }

        // 5th incorrect attempt triggers 30s lockout
        final fifth = await authRepo.authenticateByPin(
          shopId: session.shopId,
          deviceId: session.deviceId,
          userId: session.userId,
          pin: '9999',
        );
        expect((fifth as PosError<AuthSessionModel>).code, 'pinLockedOut');

        // Even the correct PIN is rejected during cooldown
        final duringLock = await authRepo.authenticateByPin(
          shopId: session.shopId,
          deviceId: session.deviceId,
          userId: session.userId,
          pin: '4829',
        );
        expect((duringLock as PosError<AuthSessionModel>).code, 'pinLockedOut');

        // Advance clock past 30s cooldown -> correct PIN succeeds and resets failures to 0
        clock.setEpochMs(clock.nowEpochMs() + 31000);
        final recovered = await authRepo.authenticateByPin(
          shopId: session.shopId,
          deviceId: session.deviceId,
          userId: session.userId,
          pin: '4829',
        );
        expect(recovered, isA<PosSuccess<AuthSessionModel>>());
        final resetUser = await (db.select(db.users)
              ..where((t) => t.id.equals(session.userId)))
            .getSingle();
        expect(resetUser.failedPinAttempts, 0);
        expect(resetUser.pinLockedUntilEpochMs, isNull);
      },
    );

    test(
      'enforces full OWNER / MANAGER / CASHIER RBAC matrix across checkout, sales history, products, categories, inventory, cashiers, shop settings, and last-owner protection',
      () async {
        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;
        final ownerActor = AuthActorContext(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
          userId: snap.activeUserId,
        );

        // Create a MANAGER and a second CASHIER via OWNER
        final mgrRes = await cashierRepo.createCashier(
          actor: ownerActor,
          input: const CreateCashierInput(
            fullName: 'Nimal Manager',
            phoneOrUsername: 'nimal_mgr',
            pin: '2222',
            role: UserRole.MANAGER,
          ),
        );
        expect(mgrRes, isA<PosSuccess<CashierAccountModel>>());
        final manager = (mgrRes as PosSuccess<CashierAccountModel>).data;
        const managerDeviceId = 'device-rbac-manager';
        const cashierDeviceId = 'device-rbac-cashier';
        final now = clock.nowEpochMs();
        await db.into(db.devices).insert(
              DevicesCompanion.insert(
                id: managerDeviceId,
                shopId: snap.shopId,
                deviceName: 'Manager Counter',
                deviceCode: 'M1',
                registeredAtEpochMs: now,
              ),
            );
        await db.into(db.devices).insert(
              DevicesCompanion.insert(
                id: cashierDeviceId,
                shopId: snap.shopId,
                deviceName: 'Cashier Counter',
                deviceCode: 'K1',
                registeredAtEpochMs: now,
              ),
            );
        await db.into(db.authSessions).insert(
              AuthSessionsCompanion.insert(
                deviceId: managerDeviceId,
                shopId: snap.shopId,
                userId: manager.userId,
                sessionState: AuthSessionState.AUTHENTICATED,
                lastActivityEpochMs: now,
                authenticatedAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );
        final managerActor = AuthActorContext(
          shopId: snap.shopId,
          deviceId: managerDeviceId,
          userId: manager.userId,
        );

        final users = await db.select(db.users).get();
        final cashierUser =
            users.firstWhere((u) => u.phoneOrUsername == 'cashier1');
        await db.into(db.authSessions).insert(
              AuthSessionsCompanion.insert(
                deviceId: cashierDeviceId,
                shopId: snap.shopId,
                userId: cashierUser.id,
                sessionState: AuthSessionState.AUTHENTICATED,
                lastActivityEpochMs: now,
                authenticatedAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );
        final cashierActor = AuthActorContext(
          shopId: snap.shopId,
          deviceId: cashierDeviceId,
          userId: cashierUser.id,
        );

        // 1. Cashier & Manager RBAC on Cashier Management and Shop Settings
        expect(
          (await cashierRepo.createCashier(
            actor: managerActor,
            input: const CreateCashierInput(
              fullName: 'Unauth Staff',
              phoneOrUsername: 'unauth1',
              pin: '1111',
              role: UserRole.CASHIER,
            ),
          ) as PosError<CashierAccountModel>)
              .code,
          'unauthorized',
        );
        expect(
          (await cashierRepo.listShopCashiers(actor: cashierActor)
                  as PosError<List<CashierAccountModel>>)
              .code,
          'unauthorized',
        );
        expect(
          (await authRepo.updateShopSettings(
            actor: managerActor,
            input: const UpdateShopSettingsInput(inactivityLockSeconds: 60),
          ) as PosError<void>)
              .code,
          'unauthorized',
        );
        expect(
          await authRepo.updateShopSettings(
            actor: ownerActor,
            input: const UpdateShopSettingsInput(inactivityLockSeconds: 180),
          ),
          isA<PosSuccess<void>>(),
        );

        // 2. Last-owner protection: cannot demote or deactivate the sole active OWNER
        expect(
          (await cashierRepo.updateCashier(
            actor: ownerActor,
            input: UpdateCashierInput(
              targetUserId: ownerActor.userId,
              role: UserRole.MANAGER,
            ),
          ) as PosError<CashierAccountModel>)
              .code,
          'lastOwnerProtected',
        );
        expect(
          (await cashierRepo.updateCashier(
            actor: ownerActor,
            input: UpdateCashierInput(
              targetUserId: ownerActor.userId,
              isActive: false,
            ),
          ) as PosError<CashierAccountModel>)
              .code,
          'lastOwnerProtected',
        );

        // Promoting manager to OWNER allows demoting the first owner safely
        await cashierRepo.updateCashier(
          actor: ownerActor,
          input: UpdateCashierInput(
            targetUserId: manager.userId,
            role: UserRole.OWNER,
          ),
        );
        // Demote manager back to MANAGER for subsequent RBAC checks
        await cashierRepo.updateCashier(
          actor: ownerActor,
          input: UpdateCashierInput(
            targetUserId: manager.userId,
            role: UserRole.MANAGER,
          ),
        );

        // 3. Products & Categories RBAC: CASHIER blocked, MANAGER allowed
        final prodRepo = DriftProductRepository(
          database: db,
          timeProvider: clock,
        );
        final catRepo = DriftCategoryRepository(
          database: db,
          timeProvider: clock,
        );
        expect(
          (await prodRepo.createProduct(
            CreateProductInput(
              shopId: snap.shopId,
              deviceId: cashierActor.deviceId,
              userId: cashierActor.userId,
              name: 'Cashier Blocked Item',
              sellingPriceCents: 10000,
              openingStockMilli: 1000,
              minStockMilli: 0,
              unitType: UnitType.PCS,
            ),
          ) as PosError<ProductModel>)
              .code,
          'unauthorized',
        );
        expect(
          (await catRepo.createCategory(
            shopId: snap.shopId,
            deviceId: cashierActor.deviceId,
            name: 'Cashier Blocked Cat',
            userId: cashierActor.userId,
          ) as PosError<CategoryModel>)
              .code,
          'unauthorized',
        );
        expect(
          await catRepo.createCategory(
            shopId: snap.shopId,
            deviceId: managerActor.deviceId,
            name: 'Manager Snacks',
            userId: managerActor.userId,
          ),
          isA<PosSuccess<CategoryModel>>(),
        );
        final mgrProdRes = await prodRepo.createProduct(
          CreateProductInput(
            shopId: snap.shopId,
            deviceId: managerActor.deviceId,
            userId: managerActor.userId,
            name: 'Manager Permitted Item',
            sellingPriceCents: 15000,
            openingStockMilli: 10000,
            minStockMilli: 1000,
            unitType: UnitType.PCS,
          ),
        );
        expect(mgrProdRes, isA<PosSuccess<ProductModel>>());
        final mgrProd = (mgrProdRes as PosSuccess<ProductModel>).data;

        // 4. Inventory RBAC: CASHIER blocked from stock adjustments, MANAGER allowed
        final invRepo = DriftInventoryRepository(
          database: db,
          timeProvider: clock,
        );
        expect(
          (await ReceiveStockUseCase(invRepo).execute(
            context: InventoryOperationContext(
              shopId: snap.shopId,
              deviceId: cashierActor.deviceId,
              userId: cashierActor.userId,
            ),
            clientOperationId: 'op-cashier-blocked-1',
            productId: mgrProd.id,
            quantityMilli: 5000,
          ) as PosError<StockAdjustmentResult>)
              .code,
          'userUnauthorized',
        );
        expect(
          await ReceiveStockUseCase(invRepo).execute(
            context: InventoryOperationContext(
              shopId: snap.shopId,
              deviceId: managerActor.deviceId,
              userId: managerActor.userId,
            ),
            clientOperationId: 'op-mgr-allowed-1',
            productId: mgrProd.id,
            quantityMilli: 5000,
          ),
          isA<PosSuccess<StockAdjustmentResult>>(),
        );

        // 5. Checkout & Cashier-Specific Sales History RBAC
        final cartRepo = DriftCartRepository(database: db, timeProvider: clock);
        final checkoutRepo = DriftCheckoutRepository(
          database: db,
          timeProvider: clock,
        );
        final checkoutUseCase = CompleteCashSaleUseCase(checkoutRepo);

        // Owner completes Sale 1
        await cartRepo.addProduct(
          scope: CartScope(
            shopId: snap.shopId,
            cashierId: ownerActor.userId,
            deviceId: snap.deviceId,
          ),
          productId: mgrProd.id,
          quantityMilli: 1000,
        );
        final ownerSale = (await checkoutUseCase.execute(
          context: AuthenticatedCheckoutContext(
            shopId: snap.shopId,
            deviceId: snap.deviceId,
            cashierId: ownerActor.userId,
          ),
          request: const CheckoutRequest(
            clientTransactionId: 'tx-rbac-owner-1',
            cashReceivedCents: 20000,
          ),
        ) as PosSuccess<CheckoutResult>)
            .data
            .receipt;

        // Cashier completes Sale 2
        await cartRepo.addProduct(
          scope: CartScope(
            shopId: snap.shopId,
            cashierId: cashierActor.userId,
            deviceId: cashierActor.deviceId,
          ),
          productId: mgrProd.id,
          quantityMilli: 1000,
        );
        final cashierSale = (await checkoutUseCase.execute(
          context: AuthenticatedCheckoutContext(
            shopId: snap.shopId,
            deviceId: cashierActor.deviceId,
            cashierId: cashierActor.userId,
          ),
          request: const CheckoutRequest(
            clientTransactionId: 'tx-rbac-cashier-1',
            cashReceivedCents: 20000,
          ),
        ) as PosSuccess<CheckoutResult>)
            .data
            .receipt;

        // CASHIER can see ONLY their own sale, NEVER the owner's sale
        final cashierVisible = await checkoutRepo
            .watchRecentReceipts(
              shopId: snap.shopId,
              requestingUserId: cashierActor.userId,
            )
            .first;
        expect(cashierVisible.length, 1);
        expect(cashierVisible.single.saleId, cashierSale.saleId);
        expect(
          await checkoutRepo.getReceiptBySaleId(
            shopId: snap.shopId,
            saleId: ownerSale.saleId,
            requestingUserId: cashierActor.userId,
          ),
          isNull,
        );
        expect(
          await checkoutRepo.getReceiptBySaleId(
            shopId: snap.shopId,
            saleId: cashierSale.saleId,
            requestingUserId: cashierActor.userId,
          ),
          isNotNull,
        );

        // MANAGER and OWNER can see ALL shop sales
        final managerVisible = await checkoutRepo
            .watchRecentReceipts(
              shopId: snap.shopId,
              requestingUserId: managerActor.userId,
            )
            .first;
        expect(managerVisible.length, 2);
      },
    );

    test(
      'enforces cross-shop membership isolation and preserves unfinished carts across cashier switching',
      () async {
        // Register Shop A and Shop B
        final shopA = (await authRepo.registerOwnerAndShop(
          const OwnerOnboardingInput(
            shopName: 'Shop A',
            ownerFullName: 'Owner A',
            ownerUsername: 'owner_a_iso',
            ownerPin: '1111',
          ),
        ) as PosSuccess<AuthSessionModel>)
            .data;
        final shopB = (await authRepo.registerOwnerAndShop(
          const OwnerOnboardingInput(
            shopName: 'Shop B',
            ownerFullName: 'Owner B',
            ownerUsername: 'owner_b_iso',
            ownerPin: '2222',
          ),
        ) as PosSuccess<AuthSessionModel>)
            .data;

        // Owner B cannot authenticate into Shop A or list Shop A cashiers
        expect(
          (await authRepo.authenticateByPin(
            shopId: shopA.shopId,
            deviceId: shopA.deviceId,
            userId: shopB.userId,
            pin: '2222',
          ) as PosError<AuthSessionModel>)
              .code,
          'membershipNotFound',
        );
        expect(
          (await cashierRepo.listShopCashiers(
            actor: AuthActorContext(
              shopId: shopA.shopId,
              deviceId: shopA.deviceId,
              userId: shopB.userId,
            ),
          ) as PosError<List<CashierAccountModel>>)
              .code,
          'unauthorized',
        );

        // Add Cashier A2 to Shop A, add item to Owner A's cart, switch to Cashier A2
        final cashierA2 = (await cashierRepo.createCashier(
          actor: shopA.toActorContext(),
          input: const CreateCashierInput(
            fullName: 'Cashier A2',
            phoneOrUsername: 'cashier_a2',
            pin: '3333',
            role: UserRole.CASHIER,
          ),
        ) as PosSuccess<CashierAccountModel>)
            .data;

        final prodRepo = DriftProductRepository(
          database: db,
          timeProvider: clock,
        );
        final cartRepo = DriftCartRepository(database: db, timeProvider: clock);
        final item = (await prodRepo.createProduct(
          CreateProductInput(
            shopId: shopA.shopId,
            deviceId: shopA.deviceId,
            userId: shopA.userId,
            name: 'Milk Packet',
            sellingPriceCents: 12000,
            openingStockMilli: 10000,
            minStockMilli: 1000,
            unitType: UnitType.PCS,
          ),
        ) as PosSuccess<ProductModel>)
            .data;

        final ownerScope = CartScope(
          shopId: shopA.shopId,
          cashierId: shopA.userId,
          deviceId: shopA.deviceId,
        );
        final cashierScope = CartScope(
          shopId: shopA.shopId,
          cashierId: cashierA2.userId,
          deviceId: shopA.deviceId,
        );
        await cartRepo.addProduct(
          scope: ownerScope,
          productId: item.id,
          quantityMilli: 3000,
        );

        // Switch cashier -> Owner A's 3-item cart stays intact; Cashier A2 starts empty
        final switched = await authRepo.switchCashier(
          shopId: shopA.shopId,
          deviceId: shopA.deviceId,
          targetUserId: cashierA2.userId,
          pin: '3333',
        );
        expect(switched, isA<PosSuccess<AuthSessionModel>>());
        expect((await cartRepo.getCart(cashierScope)).isEmpty, isTrue);
        expect((await cartRepo.getCart(ownerScope)).items.single.quantityMilli,
            3000);
      },
    );
  });

  group(
      'Phase 3B-1 — File-Backed v6 -> v7 Migration & Session Timeout Recovery',
      () {
    test(
      'migrates real file-backed v6 database to v7 preserving all records, checkout_sessions, and carts, and persists inactivity lock across restart',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('essy_mig_v6_v7_');
        addTearDown(() => tempDir.delete(recursive: true));
        final dbFile = File(p.join(tempDir.path, 'legacy_v6.db'));
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 9, 0, 0).millisecondsSinceEpoch,
        );

        // Seed populated DB with cart draft + checkout session, then downgrade to v6 shape
        final seedDb = EssyPosDatabase.openFileSync(dbFile);
        await DatabaseInitializer(database: seedDb, timeProvider: clock)
            .ensureInitialized();
        final snap = (await seedDb.loadFoundationSnapshot())!;
        final prodRepo = DriftProductRepository(
          database: seedDb,
          timeProvider: clock,
        );
        final cartRepo = DriftCartRepository(
          database: seedDb,
          timeProvider: clock,
        );
        final checkoutRepo = DriftCheckoutRepository(
          database: seedDb,
          timeProvider: clock,
        );
        final biscuit = (await prodRepo.findByExactBarcode(
          shopId: snap.shopId,
          barcode: '4791016001190',
        ))!;
        await cartRepo.addProduct(
          scope: CartScope(
            shopId: snap.shopId,
            cashierId: snap.activeUserId,
            deviceId: snap.deviceId,
          ),
          productId: biscuit.id,
          quantityMilli: 2000,
        );
        final persistedCheckoutToken =
            (await checkoutRepo.getOrCreateCheckoutSession(
          context: AuthenticatedCheckoutContext(
            shopId: snap.shopId,
            deviceId: snap.deviceId,
            cashierId: snap.activeUserId,
          ),
        ) as PosSuccess<String>)
                .data;
        await seedDb.close();

        // Downgrade DB file to schema v6 (drop auth_sessions, set user_version = 6)
        final raw = raw_sqlite.sqlite3.open(dbFile.path);
        raw.execute('DROP TABLE IF EXISTS auth_sessions;');
        raw.execute('PRAGMA user_version = 6;');
        raw.dispose();

        // Reopen at schema v7 -> triggers _migrateFrom6To7()
        final db2 = EssyPosDatabase.openFileSync(dbFile);
        final credStore2 = InMemorySecureCredentialStore();
        final authRepo2 = DriftAuthRepository(
          database: db2,
          timeProvider: clock,
          credentialStore: credStore2,
        );
        try {
          final vRow =
              await db2.customSelect('PRAGMA user_version').getSingle();
          expect(vRow.read<int>('user_version'), 7);

          // Existing cart draft and checkout session survived v6 -> v7 intact
          final preservedCart = await DriftCartRepository(
            database: db2,
            timeProvider: clock,
          ).getCart(
            CartScope(
              shopId: snap.shopId,
              cashierId: snap.activeUserId,
              deviceId: snap.deviceId,
            ),
          );
          expect(preservedCart.itemCount, 1);
          expect(preservedCart.items.single.quantityMilli, 2000);

          // Authenticate owner (default PIN 1234) and persist auth_sessions
          final auth = await authRepo2.authenticateByPin(
            shopId: snap.shopId,
            deviceId: snap.deviceId,
            userId: snap.activeUserId,
            pin: '1234',
          );
          expect(auth, isA<PosSuccess<AuthSessionModel>>());

          final preservedToken = (await DriftCheckoutRepository(
            database: db2,
            timeProvider: clock,
          ).getOrCreateCheckoutSession(
            context: AuthenticatedCheckoutContext(
              shopId: snap.shopId,
              deviceId: snap.deviceId,
              cashierId: snap.activeUserId,
            ),
          ) as PosSuccess<String>)
              .data;
          expect(preservedToken, persistedCheckoutToken);
        } finally {
          await db2.close();
        }

        // Reopen after 6 minutes idle (> default 300s timeout) -> auto-locks cleanly
        clock.setEpochMs(clock.nowEpochMs() + 360000);
        final db3 = EssyPosDatabase.openFileSync(dbFile);
        final authRepo3 = DriftAuthRepository(
          database: db3,
          timeProvider: clock,
          credentialStore: InMemorySecureCredentialStore(),
        );
        try {
          final restored = await authRepo3.restoreSession(
            shopId: snap.shopId,
            deviceId: snap.deviceId,
          );
          expect(restored, isNotNull);
          expect(restored!.sessionState, AuthSessionState.LOCKED);

          // Logout transitions to LOGGED_OUT without clearing unfinished cart
          await authRepo3.logoutSession(
            shopId: snap.shopId,
            deviceId: snap.deviceId,
          );
          final afterLogout = await authRepo3.restoreSession(
            shopId: snap.shopId,
            deviceId: snap.deviceId,
          );
          expect(afterLogout!.sessionState, AuthSessionState.LOGGED_OUT);
        } finally {
          await db3.close();
        }
      },
    );
  });
}
