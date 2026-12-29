import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_panel.dart';
import 'package:essy_pos_flutter/features/cart/presentation/cart_providers.dart';
import 'package:essy_pos_flutter/features/cart/presentation/sell_cart_workspace_screen.dart';
import 'package:essy_pos_flutter/features/checkout/data/drift_checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/complete_cash_sale_use_case.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/cash_checkout_dialog.dart';
import 'package:essy_pos_flutter/features/checkout/presentation/receipt_detail_screen.dart';
import 'package:essy_pos_flutter/features/inventory/data/drift_inventory_repository.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/products/presentation/product_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedClock extends SystemTimeProvider {
  _FixedClock(this._epochMs);
  int _epochMs;

  @override
  int nowEpochMs() => _epochMs;

  void advance(int ms) => _epochMs += ms;
}

void main() {
  group('OBS-PILOT-03 Cart Stock Availability Warning (Repository & Domain)',
      () {
    late EssyPosDatabase db;
    late _FixedClock clock;
    late ShopFoundationSnapshot shop;
    late CartScope scope;
    late DriftCartRepository cartRepo;
    late DriftInventoryRepository inventoryRepo;
    late CompleteCashSaleUseCase checkoutUseCase;
    late AuthenticatedCheckoutContext checkoutContext;

    Future<String> insertProduct({
      required String id,
      required String name,
      required int stockMilli,
      int priceCents = 13000,
      UnitType unitType = UnitType.PCS,
      bool isActive = true,
    }) async {
      final now = clock.nowEpochMs();
      await db.into(db.products).insert(
            ProductsCompanion.insert(
              id: id,
              shopId: shop.shopId,
              name: name,
              nameSearchKey: name.trim().toLowerCase(),
              unitType: Value(unitType),
              sellingPriceCents: priceCents,
              currentStockMilli: stockMilli,
              minStockMilli: 0,
              isActive: Value(isActive),
              createdAtEpochMs: now,
              updatedAtEpochMs: now,
            ),
          );
      return id;
    }

    setUp(() async {
      db = EssyPosDatabase.inMemory();
      clock = _FixedClock(1766800000000);
      await DatabaseInitializer(database: db, timeProvider: clock)
          .ensureInitialized();
      shop = (await db.loadFoundationSnapshot())!;
      scope = CartScope(
        shopId: shop.shopId,
        cashierId: shop.activeUserId,
        deviceId: shop.deviceId,
      );
      cartRepo = DriftCartRepository(database: db, timeProvider: clock);
      inventoryRepo = DriftInventoryRepository(
        database: db,
        timeProvider: clock,
      );
      checkoutUseCase = CompleteCashSaleUseCase(
        DriftCheckoutRepository(database: db, timeProvider: clock),
      );
      checkoutContext = AuthenticatedCheckoutContext(
        shopId: shop.shopId,
        deviceId: shop.deviceId,
        cashierId: shop.activeUserId,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('quantity below stock and equal to stock are ready for checkout',
        () async {
      final pId = await insertProduct(
        id: 'prod-milk-16',
        name: 'Anchor Flavoured Milk',
        stockMilli: 16000, // 16 pcs
      );

      // Quantity below stock (10 < 16)
      await cartRepo.addProduct(
        scope: scope,
        productId: pId,
        quantityMilli: 10000,
      );
      final belowCart = await cartRepo.getCart(scope);
      expect(belowCart.items.single.hasInsufficientStock, isFalse);
      expect(belowCart.items.single.stockShortfallMilli, 0);
      expect(belowCart.hasInsufficientStockItems, isFalse);
      expect(belowCart.isReadyForCheckout, isTrue);

      // Quantity equal to stock (16 == 16)
      await cartRepo.setExactQuantity(
        scope: scope,
        productId: pId,
        quantityMilli: 16000,
      );
      final equalCart = await cartRepo.getCart(scope);
      expect(equalCart.items.single.quantityMilli, 16000);
      expect(equalCart.items.single.hasInsufficientStock, isFalse);
      expect(equalCart.items.single.stockShortfallMilli, 0);
      expect(equalCart.hasInsufficientStockItems, isFalse);
      expect(equalCart.isReadyForCheckout, isTrue);
    });

    test(
      'quantity above stock flags warning, preserves requested qty, and blocks authoritative checkout',
      () async {
        final pId = await insertProduct(
          id: 'prod-milk-16',
          name: 'Anchor Flavoured Milk',
          stockMilli: 16000, // 16 pcs
        );

        await cartRepo.addProduct(
          scope: scope,
          productId: pId,
          quantityMilli: 29000, // 29 pcs (> 16)
        );
        final cart = await cartRepo.getCart(scope);
        final item = cart.items.single;

        // Requested quantity is NOT silently reduced
        expect(item.quantityMilli, 29000);
        expect(item.availableStockMilli, 16000);
        expect(item.hasInsufficientStock, isTrue);
        expect(item.stockShortfallMilli, 13000);
        expect(cart.insufficientStockCount, 1);
        expect(cart.hasInsufficientStockItems, isTrue);
        expect(cart.isReadyForCheckout, isFalse);

        // Authoritative checkout-time database validation still rejects
        final checkoutRes = await checkoutUseCase.execute(
          context: checkoutContext,
          request: const CheckoutRequest(
            clientTransactionId: 'tx-insufficient-stock-1',
            cashReceivedCents: 500000,
          ),
        );
        expect(checkoutRes, isA<PosError<CheckoutResult>>());
        expect(
          (checkoutRes as PosError<CheckoutResult>).code,
          'insufficientStock',
        );

        // Cart contents and product stock remain untouched after rejected checkout
        final afterCart = await cartRepo.getCart(scope);
        expect(afterCart.items.single.quantityMilli, 29000);
        final prodRow = await (db.select(db.products)
              ..where((t) => t.id.equals(pId)))
            .getSingle();
        expect(prodRow.currentStockMilli, 16000);
      },
    );

    test(
      'live cart stream refreshes immediately when inventory stock is reduced after adding to cart',
      () async {
        final pId = await insertProduct(
          id: 'prod-rice-10',
          name: 'Araliya Basmati Rice 1kg',
          stockMilli: 10000,
          unitType: UnitType.KG,
          priceCents: 46000,
        );

        await cartRepo.addProduct(
          scope: scope,
          productId: pId,
          quantityMilli: 5000, // 5 kg <= 10 kg
        );

        final emissions = <CartSummary>[];
        final sub = cartRepo.watchCart(scope).listen(emissions.add);
        addTearDown(sub.cancel);

        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(emissions, isNotEmpty);
        expect(emissions.last.isReadyForCheckout, isTrue);
        expect(emissions.last.hasInsufficientStockItems, isFalse);

        // Reduce stock via inventory repository by 7 kg (leaving 3 kg < 5 kg in cart)
        clock.advance(1000);
        final adjRes = await inventoryRepo.recordStockAdjustment(
          context: InventoryOperationContext(
            shopId: shop.shopId,
            userId: shop.activeUserId,
            deviceId: shop.deviceId,
          ),
          request: StockAdjustmentRequest(
            clientOperationId: 'op-reduce-rice-7kg',
            productId: pId,
            movementType: StockMovementType.MANUAL_ADJUSTMENT_OUT,
            quantityMilli: 7000,
            reason: 'Damaged bag removed',
          ),
        );
        expect(adjRes, isA<PosSuccess<StockAdjustmentResult>>());

        await Future<void>.delayed(const Duration(milliseconds: 80));
        final latest = emissions.last;
        expect(latest.items.single.quantityMilli, 5000);
        expect(latest.items.single.availableStockMilli, 3000);
        expect(latest.items.single.hasInsufficientStock, isTrue);
        expect(latest.isReadyForCheckout, isFalse);
      },
    );

    test(
      'deactivated and missing products are marked unavailable without misreporting stock warning',
      () async {
        final inactiveId = await insertProduct(
          id: 'prod-inactive-1',
          name: 'Discontinued Tea',
          stockMilli: 0,
        );
        await cartRepo.addProduct(
          scope: scope,
          productId: inactiveId,
          quantityMilli: 3000,
        );

        // Deactivate product while in cart
        await (db.update(db.products)..where((t) => t.id.equals(inactiveId)))
            .write(const ProductsCompanion(isActive: Value(false)));

        // Simulate a genuinely missing product record in cart_draft_items
        await db.customStatement('PRAGMA foreign_keys = OFF');
        try {
          await db.into(db.cartDraftItems).insert(
                CartDraftItemsCompanion.insert(
                  shopId: shop.shopId,
                  cashierId: Value(shop.activeUserId),
                  deviceId: Value(shop.deviceId),
                  productId: 'prod-deleted-missing',
                  quantityMilli: 2000,
                  unitPriceCentsSnapshot: const Value(25000),
                  addedOrder: 2,
                  updatedAtEpochMs: clock.nowEpochMs(),
                ),
              );
        } finally {
          await db.customStatement('PRAGMA foreign_keys = ON');
        }

        final cart = await cartRepo.getCart(scope);
        expect(cart.items.length, 2);
        expect(cart.unavailableCount, 2);
        expect(cart.insufficientStockCount, 0);
        expect(cart.isReadyForCheckout, isFalse);

        final inactiveItem =
            cart.items.firstWhere((i) => i.productId == inactiveId);
        expect(inactiveItem.availability, CartItemAvailability.productInactive);
        expect(inactiveItem.isUnavailable, isTrue);
        expect(inactiveItem.hasInsufficientStock, isFalse);

        final missingItem =
            cart.items.firstWhere((i) => i.productId == 'prod-deleted-missing');
        expect(missingItem.availability, CartItemAvailability.productMissing);
        expect(missingItem.isUnavailable, isTrue);
        expect(missingItem.hasInsufficientStock, isFalse);
      },
    );

    test(
      'multiple cart products with different stock availability isolate warning to affected item and succeed once fixed',
      () async {
        final okId = await insertProduct(
          id: 'prod-ok-sugar',
          name: 'White Sugar 1kg',
          stockMilli: 20000,
          priceCents: 26000,
        );
        final shortId = await insertProduct(
          id: 'prod-short-milk',
          name: 'Anchor Milk 180ml',
          stockMilli: 4000,
          priceCents: 13000,
        );

        await cartRepo.addProduct(
          scope: scope,
          productId: okId,
          quantityMilli: 2000,
        );
        await cartRepo.addProduct(
          scope: scope,
          productId: shortId,
          quantityMilli: 6000,
        );

        final blockedCart = await cartRepo.getCart(scope);
        expect(blockedCart.items.length, 2);
        expect(blockedCart.insufficientStockCount, 1);
        expect(blockedCart.isReadyForCheckout, isFalse);
        expect(
          blockedCart.items
              .firstWhere((i) => i.productId == okId)
              .hasInsufficientStock,
          isFalse,
        );
        expect(
          blockedCart.items
              .firstWhere((i) => i.productId == shortId)
              .hasInsufficientStock,
          isTrue,
        );

        // Reduce only the short product to available stock (4 pcs)
        await cartRepo.setExactQuantity(
          scope: scope,
          productId: shortId,
          quantityMilli: 4000,
        );

        final readyCart = await cartRepo.getCart(scope);
        expect(readyCart.insufficientStockCount, 0);
        expect(readyCart.isReadyForCheckout, isTrue);

        // Authoritative checkout now succeeds cleanly
        final checkoutRes = await checkoutUseCase.execute(
          context: checkoutContext,
          request: CheckoutRequest(
            clientTransactionId: 'tx-sufficient-stock-ok',
            cashReceivedCents: readyCart.subtotalCents,
          ),
        );
        expect(checkoutRes, isA<PosSuccess<CheckoutResult>>());
      },
    );
  });

  group('OBS-PILOT-03 Cart Stock Availability Warning (Widget UI)', () {
    testWidgets(
      'CartPanel displays product name, available qty, and requested qty, blocks checkout, and allows checkout after adjusting quantity',
      (tester) async {
        tester.view.physicalSize = const Size(411, 914);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = EssyPosDatabase.inMemory();
        final clock = _FixedClock(1766800000000);
        final store = InMemorySecureCredentialStore();
        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final shop = (await db.loadFoundationSnapshot())!;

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
        final first = products.first;
        final second = products[1];

        // Set deterministic stock: first = 16 units, second = 25 units
        await (db.update(db.products)..where((t) => t.id.equals(first.id)))
            .write(const ProductsCompanion(currentStockMilli: Value(16000)));
        await (db.update(db.products)..where((t) => t.id.equals(second.id)))
            .write(const ProductsCompanion(currentStockMilli: Value(25000)));

        // Add first with 29 units (> 16 stock) and second with 2 units (<= 25 stock)
        await container.read(cartControllerProvider).addProduct(
              first.id,
              quantityMilli: 29000,
            );
        await container.read(cartControllerProvider).addProduct(
              second.id,
              quantityMilli: 2000,
            );
        await tester.pumpAndSettle();

        // Open mobile Cart overlay
        await tester.tap(
          find.byKey(SellCartWorkspaceScreen.openCartDockButtonKey),
        );
        await tester.pumpAndSettle();

        // 1. Warning banner shown ONLY for the insufficient-stock item
        final stockBannerFinder =
            find.byKey(Key('cart_insufficient_stock_banner_${first.id}'));
        expect(stockBannerFinder, findsOneWidget);
        expect(
          find.byKey(Key('cart_insufficient_stock_banner_${second.id}')),
          findsNothing,
        );

        // 2. Banner text includes product name, available qty (16), and requested qty (29)
        final bannerText = tester
            .widgetList<Text>(
              find.descendant(
                of: stockBannerFinder,
                matching: find.byType(Text),
              ),
            )
            .map((t) => t.data ?? '')
            .join(' ');
        expect(bannerText, contains(first.name));
        expect(bannerText, contains('16'));
        expect(bannerText, contains('29'));

        // 3. Requested quantity is preserved (not silently reduced)
        expect(
          find.descendant(
            of: find.byKey(Key('cart_qty_${first.id}')),
            matching: find.text('29'),
          ),
          findsOneWidget,
        );

        // 4. Checkout CTA is blocked and readiness banner explains stock issue
        expect(find.byKey(CartPanel.checkoutButtonKey), findsNothing);
        expect(find.byKey(const Key('cart_readiness_banner')), findsOneWidget);

        // 5. Cashier taps "Use 16 ..." CTA -> quantity updates to 16, warning clears, checkout unblocks
        await tester.tap(
          find.byKey(Key('cart_use_available_stock_${first.id}')),
        );
        await tester.pumpAndSettle();

        expect(stockBannerFinder, findsNothing);
        expect(find.byKey(CartPanel.checkoutButtonKey), findsOneWidget);

        // 6. Complete cash checkout cleanly
        await tester.tap(find.byKey(CartPanel.checkoutButtonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(CashCheckoutDialog.dialogKey), findsOneWidget);

        await tester.tap(find.byKey(CashCheckoutDialog.exactCashButtonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(CashCheckoutDialog.completeSaleButtonKey));
        await tester.pumpAndSettle();

        expect(find.byKey(ReceiptDetailScreen.screenKey), findsOneWidget);

        // Verify stock in DB was actually decremented to 0 for first and 23 for second
        final updatedFirst = await (db.select(db.products)
              ..where(
                (t) => t.id.equals(first.id) & t.shopId.equals(shop.shopId),
              ))
            .getSingle();
        expect(updatedFirst.currentStockMilli, 0);
      },
    );
  });
}
