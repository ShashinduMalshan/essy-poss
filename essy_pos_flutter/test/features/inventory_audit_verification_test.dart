import 'dart:io';

import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/inventory/data/drift_inventory_repository.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:essy_pos_flutter/features/inventory/presentation/inventory_providers.dart';
import 'package:essy_pos_flutter/features/products/data/drift_product_repository.dart';
import 'package:essy_pos_flutter/features/products/domain/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Phase 3A Final Verification — Finding 1 & Finding 2', () {
    test(
      'Finding 1: InventoryActionController operation ID lifecycle (stable start, preserved on error, idempotent retry, rotated on success, distinct sequential IDs, duplicate-tap guard)',
      () async {
        final db = EssyPosDatabase.inMemory();
        addTearDown(db.close);
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 8, 0, 0).millisecondsSinceEpoch,
        );
        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            timeProvider.overrideWithValue(clock),
          ],
        );
        addTearDown(container.dispose);

        final snap =
            (await container.read(shopFoundationBootstrapProvider.future))!;
        await container
            .read(authSessionControllerProvider.notifier)
            .initializeSession(shopId: snap.shopId, deviceId: snap.deviceId);
        final prodRepo = DriftProductRepository(
          database: db,
          timeProvider: clock,
        );
        final biscuit = (await prodRepo.findByExactBarcode(
          shopId: snap.shopId,
          barcode: '4791016001190',
        ))!;
        final initialStock = biscuit.currentStockMilli;

        final controller =
            container.read(inventoryActionControllerProvider.notifier);

        // 1. A new operation starts with a stable operation ID
        final opId1 = controller.ensureOperationId();
        expect(opId1, isNotEmpty);
        expect(controller.ensureOperationId(), opId1);
        expect(
          container.read(inventoryActionControllerProvider).pendingOperationId,
          opId1,
        );

        // 2. A failed operation preserves the original ID for a safe retry
        final failRes = await controller.submitAdjustment(
          productId: biscuit.id,
          movementType: StockMovementType.MANUAL_ADJUSTMENT_OUT,
          quantityMilli: initialStock + 50000, // exceeds available stock
          reason: 'Over-reduction test',
        );
        expect(failRes, isA<PosError<StockAdjustmentResult>>());
        expect(
          (failRes as PosError<StockAdjustmentResult>).code,
          'insufficientStock',
        );
        final stateAfterFail =
            container.read(inventoryActionControllerProvider);
        expect(stateAfterFail.isSubmitting, isFalse);
        expect(stateAfterFail.pendingOperationId, opId1);

        // 3. Valid retry uses the exact preserved opId1 and rotates ID after success
        final okRes1 = await controller.submitReceiveStock(
          productId: biscuit.id,
          quantityMilli: 5000,
          referenceId: 'PO-LIFE-1',
        );
        expect(okRes1, isA<PosSuccess<StockAdjustmentResult>>());
        final mv1 = (okRes1 as PosSuccess<StockAdjustmentResult>).data.movement;
        expect(mv1.clientOperationId, opId1);
        expect(mv1.balanceAfterMilli, initialStock + 5000);
        expect(
          container.read(inventoryActionControllerProvider).pendingOperationId,
          isNull,
        );

        // 4. Retrying with the same opId1 does not apply the stock movement twice
        final invRepo = container.read(inventoryRepositoryProvider);
        final authCtx = container.read(authenticatedInventoryContextProvider)!;
        final replayRes = await invRepo.recordStockAdjustment(
          context: authCtx,
          request: StockAdjustmentRequest(
            clientOperationId: opId1,
            productId: biscuit.id,
            movementType: StockMovementType.PURCHASE_RECEIVED,
            quantityMilli: 5000,
            referenceId: 'PO-LIFE-1',
          ),
        );
        expect(replayRes, isA<PosSuccess<StockAdjustmentResult>>());
        final replayData =
            (replayRes as PosSuccess<StockAdjustmentResult>).data;
        expect(replayData.wasIdempotentReplay, isTrue);
        expect(replayData.movement.id, mv1.id);
        expect(
          (await invRepo.getProductStock(
            shopId: snap.shopId,
            productId: biscuit.id,
          ))!
              .currentStockMilli,
          initialStock + 5000,
        );

        // 5. Sequential independent operation receives a distinct operation ID
        final opId2 = controller.ensureOperationId();
        expect(opId2, isNotEmpty);
        expect(opId2, isNot(opId1));

        final okRes2 = await controller.submitAdjustment(
          productId: biscuit.id,
          movementType: StockMovementType.DAMAGED,
          quantityMilli: 2000,
          reason: 'Crushed packets',
        );
        expect(okRes2, isA<PosSuccess<StockAdjustmentResult>>());
        final mv2 = (okRes2 as PosSuccess<StockAdjustmentResult>).data.movement;
        expect(mv2.clientOperationId, opId2);
        expect(mv2.balanceAfterMilli, initialStock + 3000);
        expect(
          container.read(inventoryActionControllerProvider).pendingOperationId,
          isNull,
        );

        final opId3 = controller.ensureOperationId();
        expect(opId3, isNot(opId1));
        expect(opId3, isNot(opId2));

        // 6. Layer-1 synchronous duplicate-tap guard blocks re-entrant submission
        final tap1 = controller.submitReceiveStock(
          productId: biscuit.id,
          quantityMilli: 1000,
        );
        final tap2 = controller.submitReceiveStock(
          productId: biscuit.id,
          quantityMilli: 1000,
        );
        final tapResults = await Future.wait([tap1, tap2]);
        expect(tapResults[0], isA<PosSuccess<StockAdjustmentResult>>());
        expect(tapResults[1], isNull);
        expect(
          await db.calculateLedgerBalanceMilli(biscuit.id),
          initialStock + 4000,
        );
      },
    );

    test(
      'Finding 2: concurrent stock receive and stock reduction on file-backed SQLite both succeed without overwriting each other and preserve ledger parity',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('essy_mixed_conc_');
        addTearDown(() => tempDir.delete(recursive: true));
        final dbFile = File(p.join(tempDir.path, 'mixed_concurrency.db'));
        final clock = FixedTimeProvider(
          DateTime.utc(2026, 12, 26, 8, 30, 0).millisecondsSinceEpoch,
        );

        final db = EssyPosDatabase.openFileSync(dbFile);
        addTearDown(db.close);

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;
        final prodRepo = DriftProductRepository(
          database: db,
          timeProvider: clock,
        );

        // Create a dedicated product with exactly 10.000 kg opening stock
        final product = (await prodRepo.createProduct(
          CreateProductInput(
            shopId: snap.shopId,
            deviceId: snap.deviceId,
            userId: snap.activeUserId,
            name: 'Mixed Concurrency Rice',
            sellingPriceCents: 24000,
            openingStockMilli: 10000, // 10.000 kg
            minStockMilli: 2000,
            unitType: UnitType.KG,
          ),
        ) as PosSuccess<ProductModel>)
            .data;

        final opCtx = InventoryOperationContext(
          shopId: snap.shopId,
          deviceId: snap.deviceId,
          userId: snap.activeUserId,
        );

        // Two independent DriftInventoryRepository instances executing concurrently
        final repoReceive = DriftInventoryRepository(
          database: db,
          timeProvider: clock,
        );
        final repoReduce = DriftInventoryRepository(
          database: db,
          timeProvider: clock,
        );

        final results = await Future.wait<PosResult<StockAdjustmentResult>>([
          repoReceive.recordStockAdjustment(
            context: opCtx,
            request: StockAdjustmentRequest(
              clientOperationId: 'op-mixed-recv-1',
              productId: product.id,
              movementType: StockMovementType.PURCHASE_RECEIVED,
              quantityMilli: 6000, // +6.000 kg
              referenceId: 'PO-MIX-1',
            ),
          ),
          repoReduce.recordStockAdjustment(
            context: opCtx,
            request: StockAdjustmentRequest(
              clientOperationId: 'op-mixed-dmg-1',
              productId: product.id,
              movementType: StockMovementType.DAMAGED,
              quantityMilli: 3000, // -3.000 kg
              reason: 'Torn sack',
            ),
          ),
        ]);

        // Both operations must succeed without overwriting each other
        expect(results[0], isA<PosSuccess<StockAdjustmentResult>>());
        expect(results[1], isA<PosSuccess<StockAdjustmentResult>>());

        final recvResult =
            (results[0] as PosSuccess<StockAdjustmentResult>).data;
        final reduceResult =
            (results[1] as PosSuccess<StockAdjustmentResult>).data;
        expect(recvResult.wasIdempotentReplay, isFalse);
        expect(reduceResult.wasIdempotentReplay, isFalse);

        // Final stock = 10,000 + 6,000 - 3,000 = 13,000 milli-units
        const expectedFinalStock = 13000;
        final finalStock = (await repoReceive.getProductStock(
          shopId: snap.shopId,
          productId: product.id,
        ))!
            .currentStockMilli;
        expect(finalStock, expectedFinalStock);

        // Exactly 2 new movements (PURCHASE_RECEIVED + DAMAGED) + 1 OPENING_STOCK = 3 total
        final history = await repoReceive.getMovementHistory(
          shopId: snap.shopId,
          filter: StockMovementFilter(productId: product.id),
        );
        expect(history.length, 3);
        final newMovements = history
            .where((m) => m.movementType != StockMovementType.OPENING_STOCK)
            .toList();
        expect(newMovements.length, 2);

        // Each movement must have the exact sequential balance_after for whichever committed first
        final recvBal = recvResult.movement.balanceAfterMilli;
        final reduceBal = reduceResult.movement.balanceAfterMilli;
        final receiveCommittedFirst =
            recvBal == 16000 && reduceBal == expectedFinalStock;
        final reduceCommittedFirst =
            reduceBal == 7000 && recvBal == expectedFinalStock;
        expect(
          receiveCommittedFirst || reduceCommittedFirst,
          isTrue,
          reason:
              'Expected valid sequential balances (16000->13000 or 7000->13000), '
              'got recv=$recvBal, reduce=$reduceBal',
        );

        // Ledger SUM strictly matches final product stock
        expect(
          await db.calculateLedgerBalanceMilli(product.id),
          expectedFinalStock,
        );
      },
    );
  });
}
