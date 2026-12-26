import 'dart:io';

import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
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
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Phase 3B-1.1 Security Hardening Regression Suite', () {
    late EssyPosDatabase db;
    late FixedTimeProvider clock;
    late DriftProductRepository productRepo;
    late DriftCategoryRepository categoryRepo;
    late DriftCheckoutRepository checkoutRepo;
    late DriftCartRepository cartRepo;
    late DriftAuthRepository authRepo;
    late DriftCashierRepository cashierRepo;
    late ShopFoundationSnapshot shopA;
    late String cashierAId;

    setUp(() async {
      db = EssyPosDatabase.inMemory();
      clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 10, 0, 0).millisecondsSinceEpoch,
      );
      await DatabaseInitializer(database: db, timeProvider: clock)
          .ensureInitialized();
      shopA = (await db.loadFoundationSnapshot())!;
      productRepo = DriftProductRepository(database: db, timeProvider: clock);
      categoryRepo = DriftCategoryRepository(database: db, timeProvider: clock);
      checkoutRepo = DriftCheckoutRepository(database: db, timeProvider: clock);
      cartRepo = DriftCartRepository(database: db, timeProvider: clock);
      authRepo = DriftAuthRepository(
        database: db,
        timeProvider: clock,
        credentialStore: InMemorySecureCredentialStore(),
      );
      cashierRepo = DriftCashierRepository(database: db, timeProvider: clock);

      final users = await db.select(db.users).get();
      cashierAId = users.firstWhere((u) => u.phoneOrUsername == 'cashier1').id;
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'SEC-01, SEC-02, SEC-05: rejects missing/blank actor, unauthorized CASHIER, missing device, and wrong-shop device on all product and category writes with zero DB mutations',
      () async {
        final biscuit = (await productRepo.findByExactBarcode(
          shopId: shopA.shopId,
          barcode: '4791016001190',
        ))!;
        final initialPrice = biscuit.sellingPriceCents;
        final categoriesBefore =
            await categoryRepo.listCategories(shopId: shopA.shopId);
        final firstCat = categoriesBefore.first;

        // Seed Shop B + Device B so we can test wrong-shop device rejection
        final shopB = (await authRepo.registerOwnerAndShop(
          const OwnerOnboardingInput(
            shopName: 'Foreign Shop B',
            ownerFullName: 'Owner B',
            ownerUsername: 'owner_b_sec',
            ownerPin: '5555',
            deviceName: 'Counter B1',
            deviceCode: 'B1',
          ),
        ) as PosSuccess<AuthSessionModel>)
            .data;

        // 1. Product update with missing/blank actor -> rejected, price unchanged
        expect(
          (await productRepo.updateProduct(
            UpdateProductInput(
              shopId: shopA.shopId,
              deviceId: shopA.deviceId,
              userId: '   ',
              productId: biscuit.id,
              name: 'Hacked Name',
              sellingPriceCents: 100,
              minStockMilli: 0,
              unitType: biscuit.unitType,
            ),
          ) as PosError<ProductModel>)
              .code,
          'userNotAuthenticated',
        );

        // 2. Product status change with missing/blank actor -> rejected, remains active
        expect(
          (await productRepo.setProductActiveStatus(
            shopId: shopA.shopId,
            deviceId: shopA.deviceId,
            userId: '',
            productId: biscuit.id,
            isActive: false,
          ) as PosError<ProductModel>)
              .code,
          'userNotAuthenticated',
        );

        // 3. Unauthorized CASHIER (with a valid authenticated session) cannot update or deactivate products
        const cashierDeviceId = 'device-sec01-cashier';
        await db.into(db.devices).insert(
              DevicesCompanion.insert(
                id: cashierDeviceId,
                shopId: shopA.shopId,
                deviceName: 'Cashier Terminal',
                deviceCode: 'C2',
                registeredAtEpochMs: clock.nowEpochMs(),
              ),
            );
        await db.into(db.authSessions).insert(
              AuthSessionsCompanion.insert(
                deviceId: cashierDeviceId,
                shopId: shopA.shopId,
                userId: cashierAId,
                sessionState: AuthSessionState.AUTHENTICATED,
                lastActivityEpochMs: clock.nowEpochMs(),
                authenticatedAtEpochMs: clock.nowEpochMs(),
                updatedAtEpochMs: clock.nowEpochMs(),
              ),
            );
        expect(
          (await productRepo.updateProduct(
            UpdateProductInput(
              shopId: shopA.shopId,
              deviceId: cashierDeviceId,
              userId: cashierAId,
              productId: biscuit.id,
              name: 'Cashier Tamper',
              sellingPriceCents: 500,
              minStockMilli: 0,
              unitType: biscuit.unitType,
            ),
          ) as PosError<ProductModel>)
              .code,
          'unauthorized',
        );
        expect(
          (await productRepo.setProductActiveStatus(
            shopId: shopA.shopId,
            deviceId: cashierDeviceId,
            userId: cashierAId,
            productId: biscuit.id,
            isActive: false,
          ) as PosError<ProductModel>)
              .code,
          'unauthorized',
        );

        // 4. Missing device and wrong-shop device rejected on product writes
        expect(
          (await productRepo.updateProduct(
            UpdateProductInput(
              shopId: shopA.shopId,
              deviceId: '',
              userId: shopA.activeUserId,
              productId: biscuit.id,
              name: 'No Device Edit',
              sellingPriceCents: 99900,
              minStockMilli: 0,
              unitType: biscuit.unitType,
            ),
          ) as PosError<ProductModel>)
              .code,
          'deviceNotFound',
        );
        expect(
          (await productRepo.setProductActiveStatus(
            shopId: shopA.shopId,
            deviceId: shopB.deviceId, // Foreign shop device!
            userId: shopA.activeUserId,
            productId: biscuit.id,
            isActive: false,
          ) as PosError<ProductModel>)
              .code,
          'deviceNotFound',
        );

        // Verify product was completely untouched
        final biscuitAfter = (await productRepo.getProductById(
          shopId: shopA.shopId,
          productId: biscuit.id,
        ))!;
        expect(biscuitAfter.name, biscuit.name);
        expect(biscuitAfter.sellingPriceCents, initialPrice);
        expect(biscuitAfter.isActive, isTrue);

        // 5. All 4 category writes reject missing actor, CASHIER, missing device, and foreign device
        final emptyCat = (await categoryRepo.createCategory(
          shopId: shopA.shopId,
          deviceId: shopA.deviceId,
          userId: shopA.activeUserId,
          name: 'Empty Test Cat',
        ) as PosSuccess<CategoryModel>)
            .data;

        for (final badUser in ['', cashierAId]) {
          final expectedCode =
              badUser.isEmpty ? 'userNotAuthenticated' : 'unauthorized';
          final deviceForActor =
              badUser.isEmpty ? shopA.deviceId : cashierDeviceId;
          expect(
            (await categoryRepo.createCategory(
              shopId: shopA.shopId,
              deviceId: deviceForActor,
              userId: badUser,
              name: 'Blocked Cat $badUser',
            ) as PosError<CategoryModel>)
                .code,
            expectedCode,
          );
          expect(
            (await categoryRepo.updateCategory(
              shopId: shopA.shopId,
              deviceId: deviceForActor,
              userId: badUser,
              categoryId: firstCat.id,
              name: 'Tampered Cat',
            ) as PosError<CategoryModel>)
                .code,
            expectedCode,
          );
          expect(
            (await categoryRepo.setCategoryActiveStatus(
              shopId: shopA.shopId,
              deviceId: deviceForActor,
              userId: badUser,
              categoryId: firstCat.id,
              isActive: false,
            ) as PosError<CategoryModel>)
                .code,
            expectedCode,
          );
          expect(
            (await categoryRepo.deleteCategoryIfEmpty(
              shopId: shopA.shopId,
              deviceId: deviceForActor,
              userId: badUser,
              categoryId: emptyCat.id,
            ) as PosError<void>)
                .code,
            expectedCode,
          );
        }

        // Foreign device & missing device rejected on category writes
        expect(
          (await categoryRepo.createCategory(
            shopId: shopA.shopId,
            deviceId: shopB.deviceId,
            userId: shopA.activeUserId,
            name: 'Foreign Device Cat',
          ) as PosError<CategoryModel>)
              .code,
          'deviceNotFound',
        );
        expect(
          (await categoryRepo.deleteCategoryIfEmpty(
            shopId: shopA.shopId,
            deviceId: '',
            userId: shopA.activeUserId,
            categoryId: emptyCat.id,
          ) as PosError<void>)
              .code,
          'deviceNotFound',
        );

        // Verify emptyCat was NOT deleted and firstCat was NOT renamed/deactivated
        expect(
          await categoryRepo.getCategoryById(
            shopId: shopA.shopId,
            categoryId: emptyCat.id,
          ),
          isNotNull,
        );
        final firstCatAfter = (await categoryRepo.getCategoryById(
          shopId: shopA.shopId,
          categoryId: firstCat.id,
        ))!;
        expect(firstCatAfter.name, firstCat.name);
        expect(firstCatAfter.isActive, isTrue);
      },
    );

    test(
      'SEC-03: enforces SQL-level cashier sales filtering before pagination, blocks cross-cashier receipt lookup by saleId or clientTransactionId, and rejects missing actor',
      () async {
        final biscuit = (await productRepo.findByExactBarcode(
          shopId: shopA.shopId,
          barcode: '4791016001190',
        ))!;
        final checkoutUseCase = CompleteCashSaleUseCase(checkoutRepo);

        // 1. Cashier completes 1 older sale on their authenticated terminal
        const cashierDeviceId = 'device-sec03-cashier';
        await db.into(db.devices).insert(
              DevicesCompanion.insert(
                id: cashierDeviceId,
                shopId: shopA.shopId,
                deviceName: 'Cashier Counter 2',
                deviceCode: 'C2',
                registeredAtEpochMs: clock.nowEpochMs(),
              ),
            );
        await db.into(db.authSessions).insert(
              AuthSessionsCompanion.insert(
                deviceId: cashierDeviceId,
                shopId: shopA.shopId,
                userId: cashierAId,
                sessionState: AuthSessionState.AUTHENTICATED,
                lastActivityEpochMs: clock.nowEpochMs(),
                authenticatedAtEpochMs: clock.nowEpochMs(),
                updatedAtEpochMs: clock.nowEpochMs(),
              ),
            );
        await cartRepo.addProduct(
          scope: CartScope(
            shopId: shopA.shopId,
            cashierId: cashierAId,
            deviceId: cashierDeviceId,
          ),
          productId: biscuit.id,
          quantityMilli: 1000,
        );
        final cashierReceipt = (await checkoutUseCase.execute(
          context: AuthenticatedCheckoutContext(
            shopId: shopA.shopId,
            deviceId: cashierDeviceId,
            cashierId: cashierAId,
          ),
          request: const CheckoutRequest(
            clientTransactionId: 'tx-sec03-cashier-old',
            cashReceivedCents: 20000,
          ),
        ) as PosSuccess<CheckoutResult>)
            .data
            .receipt;

        // 2. Owner completes 4 newer sales (pushing cashier's sale past LIMIT 2 shop-wide!)
        late SaleReceipt latestOwnerReceipt;
        for (var i = 1; i <= 4; i++) {
          clock.setEpochMs(clock.nowEpochMs() + 10000);
          await cartRepo.addProduct(
            scope: CartScope(
              shopId: shopA.shopId,
              cashierId: shopA.activeUserId,
              deviceId: shopA.deviceId,
            ),
            productId: biscuit.id,
            quantityMilli: 1000,
          );
          latestOwnerReceipt = (await checkoutUseCase.execute(
            context: AuthenticatedCheckoutContext(
              shopId: shopA.shopId,
              deviceId: shopA.deviceId,
              cashierId: shopA.activeUserId,
            ),
            request: CheckoutRequest(
              clientTransactionId: 'tx-sec03-owner-$i',
              cashReceivedCents: 20000,
            ),
          ) as PosSuccess<CheckoutResult>)
              .data
              .receipt;
        }

        // Cashier requests watchRecentReceipts with limit: 2 -> MUST still receive
        // their own older sale because SQL filters by cashier_id BEFORE LIMIT 2!
        final cashierPage = await checkoutRepo
            .watchRecentReceipts(
              shopId: shopA.shopId,
              requestingUserId: cashierAId,
              limit: 2,
            )
            .first;
        expect(cashierPage.length, 1);
        expect(cashierPage.single.saleId, cashierReceipt.saleId);

        // Cashier CANNOT read owner's receipt by saleId OR by clientTransactionId
        expect(
          await checkoutRepo.getReceiptBySaleId(
            shopId: shopA.shopId,
            saleId: latestOwnerReceipt.saleId,
            requestingUserId: cashierAId,
          ),
          isNull,
        );
        expect(
          await checkoutRepo.getReceiptByClientTransactionId(
            shopId: shopA.shopId,
            clientTransactionId: latestOwnerReceipt.clientTransactionId,
            requestingUserId: cashierAId,
          ),
          isNull,
        );

        // Cashier CAN read their own receipt by clientTransactionId
        final ownByTx = await checkoutRepo.getReceiptByClientTransactionId(
          shopId: shopA.shopId,
          clientTransactionId: cashierReceipt.clientTransactionId,
          requestingUserId: cashierAId,
        );
        expect(ownByTx, isNotNull);
        expect(ownByTx!.saleId, cashierReceipt.saleId);

        // Missing/blank actor CANNOT retrieve unrestricted sales or receipts
        expect(
          await checkoutRepo
              .watchRecentReceipts(
                shopId: shopA.shopId,
                requestingUserId: '',
              )
              .first,
          isEmpty,
        );
        expect(
          await checkoutRepo.getReceiptBySaleId(
            shopId: shopA.shopId,
            saleId: latestOwnerReceipt.saleId,
            requestingUserId: '  ',
          ),
          isNull,
        );
        expect(
          await checkoutRepo.getReceiptByClientTransactionId(
            shopId: shopA.shopId,
            clientTransactionId: latestOwnerReceipt.clientTransactionId,
            requestingUserId: '',
          ),
          isNull,
        );
      },
    );

    test(
      'SEC-06B: deactivating a cashier in Shop A disables their Shop A membership without disabling their active Shop B membership',
      () async {
        // Seed Shop B
        final shopB = (await authRepo.registerOwnerAndShop(
          const OwnerOnboardingInput(
            shopName: 'Second Kade',
            ownerFullName: 'Owner B',
            ownerUsername: 'owner_b_multi',
            ownerPin: '7777',
            deviceName: 'Counter B1',
            deviceCode: 'B1',
          ),
        ) as PosSuccess<AuthSessionModel>)
            .data;

        // Grant existing Shop A cashier (`cashier1`, PIN `0000`) active membership in Shop B too
        await db.into(db.shopMembers).insert(
              ShopMembersCompanion.insert(
                id: 'mem-shared-cashier-shop-b',
                shopId: shopB.shopId,
                userId: cashierAId,
                role: UserRole.CASHIER,
                createdAtEpochMs: clock.nowEpochMs(),
              ),
            );

        // Owner A deactivates cashier1 in Shop A
        final deactRes = await cashierRepo.updateCashier(
          actor: AuthActorContext(
            shopId: shopA.shopId,
            deviceId: shopA.deviceId,
            userId: shopA.activeUserId,
          ),
          input: UpdateCashierInput(
            targetUserId: cashierAId,
            isActive: false,
          ),
        );
        expect(deactRes, isA<PosSuccess<CashierAccountModel>>());

        // Cashier is now BLOCKED from authenticating in Shop A
        final shopALogin = await authRepo.authenticateByPin(
          shopId: shopA.shopId,
          deviceId: shopA.deviceId,
          userId: cashierAId,
          pin: '0000',
        );
        expect(
          (shopALogin as PosError<AuthSessionModel>).code,
          'membershipNotFound',
        );

        // Cashier STILL succeeds authenticating in Shop B!
        final shopBLogin = await authRepo.authenticateByPin(
          shopId: shopB.shopId,
          deviceId: shopB.deviceId,
          userId: cashierAId,
          pin: '0000',
        );
        expect(shopBLogin, isA<PosSuccess<AuthSessionModel>>());
        expect(
          (shopBLogin as PosSuccess<AuthSessionModel>).data.shopId,
          shopB.shopId,
        );
      },
    );

    test(
      'SEC-06A: concurrent wrong-PIN authentication attempts on file-backed SQLite cannot corrupt lockout state and persist across restart',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('essy_pin_conc_');
        addTearDown(() => tempDir.delete(recursive: true));
        final dbFile = File(p.join(tempDir.path, 'pin_lockout_conc.db'));
        final fileClock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 11, 0, 0).millisecondsSinceEpoch,
        );

        final db1 = EssyPosDatabase.openFileSync(dbFile);
        final fileAuth = DriftAuthRepository(
          database: db1,
          timeProvider: fileClock,
          credentialStore: InMemorySecureCredentialStore(),
        );
        late final String shopId;
        late final String deviceId;
        late final String userId;
        try {
          await DatabaseInitializer(database: db1, timeProvider: fileClock)
              .ensureInitialized();
          final snap = (await db1.loadFoundationSnapshot())!;
          shopId = snap.shopId;
          deviceId = snap.deviceId;
          userId = snap.activeUserId;

          // Fire 6 concurrent wrong-PIN attempts simultaneously
          final results = await Future.wait<PosResult<AuthSessionModel>>(
            List.generate(
              6,
              (_) => fileAuth.authenticateByPin(
                shopId: shopId,
                deviceId: deviceId,
                userId: userId,
                pin: '9999',
              ),
            ),
          );

          final invalidCount = results
              .whereType<PosError<AuthSessionModel>>()
              .where((e) => e.code == 'invalidPin')
              .length;
          final lockedCount = results
              .whereType<PosError<AuthSessionModel>>()
              .where((e) => e.code == 'pinLockedOut')
              .length;

          // First 4 fail with invalidPin, 5th triggers pinLockedOut, 6th blocked by pinLockedOut
          expect(invalidCount, 4);
          expect(lockedCount, 2);

          final userRow = await (db1.select(db1.users)
                ..where((t) => t.id.equals(userId)))
              .getSingle();
          expect(userRow.failedPinAttempts, 5);
          expect(userRow.pinLockedUntilEpochMs, isNotNull);
        } finally {
          await db1.close();
        }

        // Reopen file-backed DB -> lockout state is strictly persisted across restart
        final db2 = EssyPosDatabase.openFileSync(dbFile);
        final fileAuth2 = DriftAuthRepository(
          database: db2,
          timeProvider: fileClock,
          credentialStore: InMemorySecureCredentialStore(),
        );
        try {
          final stillLocked = await fileAuth2.authenticateByPin(
            shopId: shopId,
            deviceId: deviceId,
            userId: userId,
            pin: '1234', // Correct PIN still blocked during persisted lockout!
          );
          expect(
            (stillLocked as PosError<AuthSessionModel>).code,
            'pinLockedOut',
          );
        } finally {
          await db2.close();
        }
      },
    );
  });
}
