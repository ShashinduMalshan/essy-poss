import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/checkout/data/drift_checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/complete_cash_sale_use_case.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/checkout_providers.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Atomic Offline Cash Checkout — Core Validation, Ledger & Payments',
      () {
    late EssyPosDatabase db;
    late FixedTimeProvider clock;
    late DriftProductRepository productRepo;
    late DriftCartRepository cartRepo;
    late DriftCheckoutRepository checkoutRepo;
    late CompleteCashSaleUseCase checkoutUseCase;
    late ShopFoundationSnapshot shopCtx;
    late CartScope cartScope;
    late AuthenticatedCheckoutContext authCtx;

    setUp(() async {
      db = EssyPosDatabase.inMemory();
      // 2026-12-26 09:30:00 Asia/Colombo
      clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 4, 0, 0).millisecondsSinceEpoch,
      );
      final initializer =
          DatabaseInitializer(database: db, timeProvider: clock);
      productRepo = DriftProductRepository(database: db, timeProvider: clock);
      cartRepo = DriftCartRepository(database: db, timeProvider: clock);
      checkoutRepo = DriftCheckoutRepository(database: db, timeProvider: clock);
      checkoutUseCase = CompleteCashSaleUseCase(checkoutRepo);

      await initializer.ensureInitialized();
      shopCtx = (await db.loadFoundationSnapshot())!;
      cartScope = CartScope(
        shopId: shopCtx.shopId,
        cashierId: shopCtx.activeUserId,
        deviceId: shopCtx.deviceId,
      );
      authCtx = AuthenticatedCheckoutContext(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        cashierId: shopCtx.activeUserId,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
        'completes exact cash payment and overpayment (Rs. 850 total, Rs. 1,000 paid -> Rs. 150 change) with ledger, payment & outbox',
        () async {
      // 5 * Rs. 170.00 = Rs. 850.00
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;
      final initialStock = biscuit.currentStockMilli;

      await cartRepo.addProduct(
        scope: cartScope,
        productId: biscuit.id,
        quantityMilli: 5000,
      );

      // Overpayment: Rs. 1,000.00 -> Rs. 150.00 change
      final res = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-overpay-1',
          cashReceivedCents: 100000,
        ),
      );
      expect(res, isA<PosSuccess<CheckoutResult>>());
      final receipt = (res as PosSuccess<CheckoutResult>).data.receipt;

      expect(receipt.saleNumber, 'C1-20261226-0001');
      expect(receipt.subtotalCents, 85000);
      expect(receipt.totalCents, 85000);
      expect(receipt.cashReceivedCents, 100000);
      expect(receipt.changeGivenCents, 15000);
      expect(receipt.items.length, 1);

      // Cart cleared after commit
      expect((await cartRepo.getCart(cartScope)).isEmpty, isTrue);

      // Stock ledger & product balance match exactly
      final updatedBiscuit = (await productRepo.getProductById(
        shopId: shopCtx.shopId,
        productId: biscuit.id,
      ))!;
      expect(updatedBiscuit.currentStockMilli, initialStock - 5000);
      expect(
        await db.calculateLedgerBalanceMilli(biscuit.id),
        updatedBiscuit.currentStockMilli,
      );

      final saleMovements = await (db.select(db.stockMovements)
            ..where(
              (t) =>
                  t.referenceId.equals(receipt.saleId) &
                  t.movementType.equals(StockMovementType.SALE.name),
            ))
          .get();
      expect(saleMovements.length, 1);
      expect(saleMovements.single.quantityDeltaMilli, -5000);
      expect(saleMovements.single.balanceAfterMilli, initialStock - 5000);

      // Payment record saved accurately
      final payments = await (db.select(db.payments)
            ..where((t) => t.saleId.equals(receipt.saleId)))
          .get();
      expect(payments.length, 1);
      expect(payments.single.method, PaymentMethod.CASH);
      expect(payments.single.amountTenderedCents, 100000);
      expect(payments.single.changeGivenCents, 15000);
      expect(payments.single.netAmountCents, 85000);

      // Sync outbox event saved as PENDING with valid JSON payload
      final outbox = await (db.select(db.syncEvents)
            ..where(
              (t) =>
                  t.entityType.equals(SyncEntityType.SALE.name) &
                  t.entityId.equals(receipt.saleId),
            ))
          .get();
      expect(outbox.length, 1);
      expect(outbox.single.syncStatus, SyncStatus.PENDING);
      expect(outbox.single.operation, SyncOperation.CREATE);
      final payload =
          jsonDecode(outbox.single.payloadJson) as Map<String, dynamic>;
      expect(payload['saleNumber'], 'C1-20261226-0001');
      expect(payload['totalCents'], 85000);

      // Second checkout: Exact payment with multiple items including fractional weight
      final dhal = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '8901001000028', // Rs. 310.00 / kg
      ))!;
      await cartRepo.addProduct(
        scope: cartScope,
        productId: biscuit.id,
        quantityMilli: 1000, // Rs. 170.00
      );
      await cartRepo.addProduct(
        scope: cartScope,
        productId: dhal.id,
        quantityMilli: 750, // 0.75 kg * 310.00 = Rs. 232.50
      );

      final exactRes = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-exact-2',
          cashReceivedCents: 40250, // Exact Rs. 402.50
        ),
      );
      final receipt2 = (exactRes as PosSuccess<CheckoutResult>).data.receipt;
      expect(receipt2.saleNumber, 'C1-20261226-0002');
      expect(receipt2.items.length, 2);
      expect(receipt2.totalCents, 40250);
      expect(receipt2.changeGivenCents, 0);
    });

    test(
        'rejects empty cart, zero/negative cash, insufficient cash, inactive product, missing product, price change, and insufficient stock while preserving cart',
        () async {
      // 1. Empty cart
      final emptyRes = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-empty',
          cashReceivedCents: 10000,
        ),
      );
      expect((emptyRes as PosError<CheckoutResult>).code, 'emptyCart');

      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;
      await cartRepo.addProduct(
        scope: cartScope,
        productId: biscuit.id,
        quantityMilli: 2000, // Rs. 340.00
      );

      // 2. Zero / negative cash
      expect(
        (await checkoutUseCase.execute(
          context: authCtx,
          request: const CheckoutRequest(
            clientTransactionId: 'tx-zero-cash',
            cashReceivedCents: 0,
          ),
        ) as PosError<CheckoutResult>)
            .code,
        'cashReceivedMustBePositive',
      );
      expect(
        (await checkoutUseCase.execute(
          context: authCtx,
          request: const CheckoutRequest(
            clientTransactionId: 'tx-neg-cash',
            cashReceivedCents: -500,
          ),
        ) as PosError<CheckoutResult>)
            .code,
        'cashReceivedMustBePositive',
      );

      // 3. Insufficient cash preserves cart
      final shortRes = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-short',
          cashReceivedCents: 30000,
        ),
      );
      expect((shortRes as PosError<CheckoutResult>).code, 'insufficientCash');
      expect((await cartRepo.getCart(cartScope)).itemCount, 1);

      // 4. Insufficient stock preserves cart & prevents negative stock
      await cartRepo.setExactQuantity(
        scope: cartScope,
        productId: biscuit.id,
        quantityMilli: biscuit.currentStockMilli + 5000,
      );
      final stockRes = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-stock',
          cashReceivedCents: 99999900,
        ),
      );
      expect((stockRes as PosError<CheckoutResult>).code, 'insufficientStock');
      expect((await cartRepo.getCart(cartScope)).itemCount, 1);

      // Restore valid qty = 2
      await cartRepo.setExactQuantity(
        scope: cartScope,
        productId: biscuit.id,
        quantityMilli: 2000,
      );

      // 5. Catalog price change without cashier confirmation blocks checkout
      await productRepo.updateProduct(
        UpdateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          productId: biscuit.id,
          name: biscuit.name,
          barcode: biscuit.barcode,
          categoryId: biscuit.categoryId,
          sellingPriceCents: 19500,
          costPriceCents: biscuit.costPriceCents,
          minStockMilli: biscuit.minStockMilli,
          unitType: biscuit.unitType,
        ),
      );
      final priceChangeRes = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-price-changed',
          cashReceivedCents: 50000,
        ),
      );
      expect((priceChangeRes as PosError<CheckoutResult>).code, 'priceChanged');
      expect((await cartRepo.getCart(cartScope)).itemCount, 1);

      // Confirm price change, then deactivate product -> inactiveProduct blocks checkout
      await cartRepo.confirmPriceChange(
          scope: cartScope, productId: biscuit.id);
      await productRepo.setProductActiveStatus(
        shopId: shopCtx.shopId,
        deviceId: shopCtx.deviceId,
        userId: shopCtx.activeUserId,
        productId: biscuit.id,
        isActive: false,
      );
      final inactiveRes = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-inactive',
          cashReceivedCents: 50000,
        ),
      );
      expect((inactiveRes as PosError<CheckoutResult>).code, 'inactiveProduct');
      expect((await cartRepo.getCart(cartScope)).itemCount, 1);

      // 6. Missing product row detected safely (simulated by inserting draft for unlinked ID with FK temporarily off)
      await db.customStatement('PRAGMA foreign_keys = OFF');
      await db.into(db.cartDraftItems).insert(
            CartDraftItemsCompanion.insert(
              shopId: shopCtx.shopId,
              cashierId: Value(shopCtx.activeUserId),
              deviceId: Value(shopCtx.deviceId),
              productId: 'missing-product-uuid',
              quantityMilli: 1000,
              unitPriceCentsSnapshot: const Value(10000),
              addedOrder: 0,
              updatedAtEpochMs: clock.nowEpochMs(),
            ),
          );
      await db.customStatement('PRAGMA foreign_keys = ON');

      final missingRes = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-missing',
          cashReceivedCents: 9999900,
        ),
      );
      expect((missingRes as PosError<CheckoutResult>).code, 'missingProduct');
    });

    test(
        'rolls back entire SQLite transaction and preserves cart if failure occurs right before commit',
        () async {
      final failingRepo = DriftCheckoutRepository(
        database: db,
        timeProvider: clock,
        beforeCommitHook: () async {
          throw StateError('Simulated disk/power failure before commit');
        },
      );
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;
      final initialStock = biscuit.currentStockMilli;

      await cartRepo.addProduct(
        scope: cartScope,
        productId: biscuit.id,
        quantityMilli: 3000,
      );

      final res = await failingRepo.completeCashSale(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-rollback-test',
          cashReceivedCents: 60000,
        ),
      );
      expect(res, isA<PosError<CheckoutResult>>());
      expect((res as PosError<CheckoutResult>).code, 'storageError');

      // Zero sales, zero sale_items, zero payments, zero SALE stock_movements, stock unchanged, cart preserved!
      expect(await db.select(db.sales).get(), isEmpty);
      expect(await db.select(db.saleItems).get(), isEmpty);
      expect(await db.select(db.payments).get(), isEmpty);
      expect(
        await (db.select(db.stockMovements)
              ..where(
                  (t) => t.movementType.equals(StockMovementType.SALE.name)))
            .get(),
        isEmpty,
      );
      expect(
        (await productRepo.getProductById(
          shopId: shopCtx.shopId,
          productId: biscuit.id,
        ))!
            .currentStockMilli,
        initialStock,
      );
      expect((await db.getPrimaryShop())!.nextSaleSequence, 1);

      final preservedCart = await cartRepo.getCart(cartScope);
      expect(preservedCart.itemCount, 1);
      expect(preservedCart.items.single.quantityMilli, 3000);
    });

    test(
        'handles 6-way concurrent checkout requests, duplicate taps, and idempotent retries without duplicate sales',
        () async {
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;
      final initialStock = biscuit.currentStockMilli;

      await cartRepo.addProduct(
        scope: cartScope,
        productId: biscuit.id,
        quantityMilli: 2000, // Rs. 340.00
      );

      const sharedToken = 'tx-concurrent-idempotent-1';
      final results = await Future.wait(
        List<Future<PosResult<CheckoutResult>>>.generate(
          6,
          (_) => checkoutUseCase.execute(
            context: authCtx,
            request: const CheckoutRequest(
              clientTransactionId: sharedToken,
              cashReceivedCents: 50000,
            ),
          ),
        ),
      );

      final saleIds = <String>{};
      var replayCount = 0;
      for (final r in results) {
        expect(r, isA<PosSuccess<CheckoutResult>>());
        final data = (r as PosSuccess<CheckoutResult>).data;
        saleIds.add(data.receipt.saleId);
        if (data.wasIdempotentReplay) {
          replayCount++;
        }
      }
      expect(saleIds.length, 1);
      expect(replayCount, 5);

      // Exactly 1 sale in DB & stock deducted exactly once
      expect((await db.select(db.sales).get()).length, 1);
      expect(
        (await productRepo.getProductById(
          shopId: shopCtx.shopId,
          productId: biscuit.id,
        ))!
            .currentStockMilli,
        initialStock - 2000,
      );

      // Idempotent retry later returns exact same receipt
      final retryRes = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: sharedToken,
          cashReceivedCents: 50000,
        ),
      );
      expect((retryRes as PosSuccess<CheckoutResult>).data.wasIdempotentReplay,
          isTrue);
      expect(retryRes.data.receipt.saleId, saleIds.single);

      // Layer-1 CheckoutController synchronous duplicate-tap guard
      final container = ProviderContainer(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(db),
          timeProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(container.dispose);
      await container.read(shopFoundationBootstrapProvider.future);
      await container
          .read(authSessionControllerProvider.notifier)
          .initializeSession();
      await cartRepo.addProduct(scope: cartScope, productId: biscuit.id);

      final controller = container.read(checkoutControllerProvider.notifier);
      final tap1 = controller.submitCashCheckout(cashReceivedCents: 20000);
      final tap2 = controller.submitCashCheckout(cashReceivedCents: 20000);
      final tapResults = await Future.wait([tap1, tap2]);
      expect(tapResults[0], isA<PosSuccess<CheckoutResult>>());
      expect(tapResults[1],
          isNull); // Blocked synchronously by Layer-1 in-flight guard
      expect((await db.select(db.sales).get()).length, 2);
    });

    test(
        'preserves immutable receipt snapshots after product rename and price change',
        () async {
      final biscuit = (await productRepo.findByExactBarcode(
        shopId: shopCtx.shopId,
        barcode: '4791016001190',
      ))!;
      await cartRepo.addProduct(
        scope: cartScope,
        productId: biscuit.id,
        quantityMilli: 2000, // 2 * Rs. 170.00 = Rs. 340.00
      );

      final completed = (await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-snapshot-1',
          cashReceivedCents: 40000,
        ),
      ) as PosSuccess<CheckoutResult>)
          .data
          .receipt;

      // Rename product & raise price to Rs. 250.00 after sale committed
      await productRepo.updateProduct(
        UpdateProductInput(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          userId: shopCtx.activeUserId,
          productId: biscuit.id,
          name: 'Munchee Super Cracker Renamed',
          barcode: biscuit.barcode,
          categoryId: biscuit.categoryId,
          sellingPriceCents: 25000,
          costPriceCents: biscuit.costPriceCents,
          minStockMilli: biscuit.minStockMilli,
          unitType: biscuit.unitType,
        ),
      );

      final reopened = await checkoutRepo.getReceiptBySaleId(
        shopId: shopCtx.shopId,
        saleId: completed.saleId,
        requestingUserId: shopCtx.activeUserId,
      );
      expect(reopened, isNotNull);
      expect(reopened!.items.single.productNameSnapshot,
          'Munchee Cream Cracker 190g');
      expect(reopened.items.single.unitPriceCentsSnapshot, 17000);
      expect(reopened.totalCents, 34000);
    });

    test(
        'enforces shop isolation, cashier authorization, and 64-bit integer overflow safety',
        () async {
      final now = clock.nowEpochMs();
      const shopBId = 'shop-b-checkout-iso';
      await db.into(db.shops).insert(
            ShopsCompanion.insert(
              id: shopBId,
              name: 'Shop B',
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.devices).insert(
            DevicesCompanion.insert(
              id: 'dev-b-1',
              shopId: shopBId,
              deviceName: 'Counter B',
              deviceCode: 'B1',
              registeredAtEpochMs: now,
            ),
          );

      // Shop A's owner is NOT a member of Shop B -> cashierUnauthorized
      final crossShopRes = await checkoutUseCase.execute(
        context: AuthenticatedCheckoutContext(
          shopId: shopBId,
          deviceId: 'dev-b-1',
          cashierId: shopCtx.activeUserId,
        ),
        request: const CheckoutRequest(
          clientTransactionId: 'tx-cross-shop',
          cashReceivedCents: 50000,
        ),
      );
      expect((crossShopRes as PosError<CheckoutResult>).code,
          'cashierUnauthorized');

      // Inactive cashier rejected
      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: 'inactive-cashier',
              fullName: 'Suspended Cashier',
              phoneOrUsername: 'suspended1',
              pinHash: '32000:AAEC:U4nz',
              isActive: const Value(false),
              createdAtEpochMs: now,
            ),
          );
      final inactiveCashierRes = await checkoutUseCase.execute(
        context: AuthenticatedCheckoutContext(
          shopId: shopCtx.shopId,
          deviceId: shopCtx.deviceId,
          cashierId: 'inactive-cashier',
        ),
        request: const CheckoutRequest(
          clientTransactionId: 'tx-inactive-cashier',
          cashReceivedCents: 50000,
        ),
      );
      expect(
        (inactiveCashierRes as PosError<CheckoutResult>).code,
        'cashierNotAuthenticated',
      );

      // Integer overflow during checkout (simulated extreme cart total)
      const hugePrice = 5500000000000000000; // 60% of maxInt64
      await db.into(db.products).insert(
            ProductsCompanion.insert(
              id: 'overflow-p1',
              shopId: shopCtx.shopId,
              name: 'Huge 1',
              nameSearchKey: 'huge 1',
              sellingPriceCents: hugePrice,
              currentStockMilli: 5000,
              minStockMilli: 0,
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.products).insert(
            ProductsCompanion.insert(
              id: 'overflow-p2',
              shopId: shopCtx.shopId,
              name: 'Huge 2',
              nameSearchKey: 'huge 2',
              sellingPriceCents: hugePrice,
              currentStockMilli: 5000,
              minStockMilli: 0,
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.cartDraftItems).insert(
            CartDraftItemsCompanion.insert(
              shopId: shopCtx.shopId,
              cashierId: Value(shopCtx.activeUserId),
              deviceId: Value(shopCtx.deviceId),
              productId: 'overflow-p1',
              quantityMilli: 1000,
              unitPriceCentsSnapshot: const Value(hugePrice),
              addedOrder: 1,
              updatedAtEpochMs: now,
            ),
          );
      await db.into(db.cartDraftItems).insert(
            CartDraftItemsCompanion.insert(
              shopId: shopCtx.shopId,
              cashierId: Value(shopCtx.activeUserId),
              deviceId: Value(shopCtx.deviceId),
              productId: 'overflow-p2',
              quantityMilli: 1000,
              unitPriceCentsSnapshot: const Value(hugePrice),
              addedOrder: 2,
              updatedAtEpochMs: now,
            ),
          );

      final overflowRes = await checkoutUseCase.execute(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-overflow',
          cashReceivedCents: 9223372036854775807,
        ),
      );
      expect((overflowRes as PosError<CheckoutResult>).code, 'numericOverflow');
    });
  });

  group('Crash Recovery After Committed Cash Checkout', () {
    test(
        'completed sale appears exactly once and cart stays empty after immediate app restart',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('essy_crash_rec_');
      addTearDown(() => tempDir.delete(recursive: true));
      final dbFile = File(p.join(tempDir.path, 'crash_recovery.db'));
      final clock = FixedTimeProvider(
        DateTime.utc(2026, 12, 26, 5, 0, 0).millisecondsSinceEpoch,
      );

      // Session 1: Add item, commit cash sale, then close DB immediately (simulated crash/restart)
      final db1 = EssyPosDatabase.openFileSync(dbFile);
      final init1 = DatabaseInitializer(database: db1, timeProvider: clock);
      await init1.ensureInitialized();
      final snap1 = (await db1.loadFoundationSnapshot())!;
      final prodRepo1 =
          DriftProductRepository(database: db1, timeProvider: clock);
      final cartRepo1 = DriftCartRepository(database: db1, timeProvider: clock);
      final checkoutRepo1 =
          DriftCheckoutRepository(database: db1, timeProvider: clock);

      final scope = CartScope(
        shopId: snap1.shopId,
        cashierId: snap1.activeUserId,
        deviceId: snap1.deviceId,
      );
      final authCtx = AuthenticatedCheckoutContext(
        shopId: snap1.shopId,
        deviceId: snap1.deviceId,
        cashierId: snap1.activeUserId,
      );
      final milk = (await prodRepo1.findByExactBarcode(
        shopId: snap1.shopId,
        barcode: '4791045001123',
      ))!;
      await cartRepo1.addProduct(scope: scope, productId: milk.id);

      final committed = (await checkoutRepo1.completeCashSale(
        context: authCtx,
        request: const CheckoutRequest(
          clientTransactionId: 'tx-crash-commit-1',
          cashReceivedCents: 150000,
        ),
      ) as PosSuccess<CheckoutResult>)
          .data
          .receipt;
      await db1.close();

      // Session 2: Restart with brand-new EssyPosDatabase + ProviderContainer
      final db2 = EssyPosDatabase.openFileSync(dbFile);
      final container2 = ProviderContainer(
        overrides: [
          essyPosDatabaseProvider.overrideWithValue(db2),
          timeProvider.overrideWithValue(clock),
        ],
      );
      try {
        await container2.read(shopFoundationBootstrapProvider.future);
        await container2
            .read(authSessionControllerProvider.notifier)
            .initializeSession();
        final receipts = await container2.read(recentReceiptsProvider.future);
        expect(receipts.length, 1);
        expect(receipts.single.saleId, committed.saleId);
        expect(receipts.single.saleNumber, committed.saleNumber);
        expect(receipts.single.changeGivenCents, 45000);

        final cartAfterRestart =
            await DriftCartRepository(database: db2, timeProvider: clock)
                .getCart(scope);
        expect(cartAfterRestart.isEmpty, isTrue);
      } finally {
        container2.dispose();
        await db2.close();
      }
    });
  });
}
