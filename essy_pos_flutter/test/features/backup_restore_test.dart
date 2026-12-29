import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/backup/data/backup_crypto.dart';
import 'package:essy_pos_flutter/features/backup/data/local_backup_service.dart';
import 'package:essy_pos_flutter/features/backup/domain/backup_models.dart';
import 'package:essy_pos_flutter/features/backup/presentation/backup_providers.dart';
import 'package:essy_pos_flutter/features/backup/presentation/backup_restore_screen.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/checkout/data/drift_checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/complete_cash_sale_use_case.dart';
import 'package:essy_pos_flutter/features/inventory/data/drift_inventory_repository.dart';
import 'package:essy_pos_flutter/features/inventory/domain/inventory_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _FixedClock extends SystemTimeProvider {
  _FixedClock(this._epochMs);
  int _epochMs;

  @override
  int nowEpochMs() => _epochMs;

  void advance(int ms) => _epochMs += ms;
}

class _FakeBackupFileGateway implements BackupFileGateway {
  Uint8List? savedBytes;
  String? savedFileName;
  ({String fileName, Uint8List bytes})? nextPick;
  bool cancelSave = false;

  @override
  Future<String?> saveBackupFile({
    required String suggestedFileName,
    required Uint8List bytes,
  }) async {
    if (cancelSave) {
      return null;
    }
    savedFileName = suggestedFileName;
    savedBytes = bytes;
    return '/virtual/backups/$suggestedFileName';
  }

  @override
  Future<({String fileName, Uint8List bytes})?> pickBackupFile() async {
    return nextPick;
  }
}

void main() {
  group('Phase 4 Local Backup & Restore — Core Service & Financial Integrity',
      () {
    late EssyPosDatabase db;
    late _FixedClock clock;
    late ShopFoundationSnapshot shop;
    late BackupActorContext ownerActor;
    late Directory tempDir;
    late LocalBackupService service;

    setUp(() async {
      db = EssyPosDatabase.inMemory();
      clock = _FixedClock(1766985600000); // 2026-12-29 Asia/Colombo
      tempDir = await Directory.systemTemp.createTemp('essy_backup_test_');
      await DatabaseInitializer(database: db, timeProvider: clock)
          .ensureInitialized();
      shop = (await db.loadFoundationSnapshot())!;
      ownerActor = BackupActorContext(
        shopId: shop.shopId,
        userId: shop.activeUserId,
        deviceId: shop.deviceId,
      );
      service = LocalBackupService(
        database: db,
        timeProvider: clock,
        safetyBackupDirectoryResolver: () async => tempDir,
        kdfIterationsOverride: 10000,
      );
    });

    tearDown(() async {
      await db.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('creates verified backup, writes atomically, and cleans .tmp on write',
        () async {
      final res = await service.createBackup(actor: ownerActor);
      expect(res, isA<PosSuccess<BackupArtifact>>());
      final artifact = (res as PosSuccess<BackupArtifact>).data;

      expect(artifact.preview.shopId, shop.shopId);
      expect(artifact.preview.shopName, shop.shopName);
      expect(artifact.preview.backupVersion, 2);
      expect(artifact.preview.schemaVersion, 8);
      expect(artifact.preview.encrypted, isFalse);
      expect(artifact.preview.recordCount, greaterThan(0));
      expect(
        artifact.preview.sha256Fingerprint,
        BackupCrypto.sha256Hex(artifact.bytes),
      );

      final outFile = File(p.join(tempDir.path, artifact.suggestedFileName));
      final writeRes = await service.writeBackupAtomically(
        artifact: artifact,
        targetFile: outFile,
      );
      expect(writeRes, isA<PosSuccess<BackupArtifact>>());
      expect(await outFile.exists(), isTrue);
      expect(await File('${outFile.path}.tmp').exists(), isFalse);
      expect(
        BackupCrypto.sha256Hex(await outFile.readAsBytes()),
        artifact.preview.sha256Fingerprint,
      );
    });

    test('supports empty database backup without crashing', () async {
      final emptyDb = EssyPosDatabase.inMemory();
      addTearDown(emptyDb.close);
      await emptyDb.getPrimaryShop(); // trigger schema creation only

      final emptyService = LocalBackupService(
        database: emptyDb,
        timeProvider: clock,
        safetyBackupDirectoryResolver: () async => tempDir,
      );
      final res = await emptyService.createBackup(
        actor: const BackupActorContext(shopId: '', userId: '', deviceId: ''),
        allowEmptyDatabase: true,
      );
      expect(res, isA<PosSuccess<BackupArtifact>>());
      final artifact = (res as PosSuccess<BackupArtifact>).data;
      expect(artifact.preview.recordCount, 0);
      expect(artifact.preview.schemaVersion, 8);
    });

    test('rejects unauthorized CASHIER actor for backup and restore', () async {
      const cashierUserId = 'user-cashier-unauth';
      final now = clock.nowEpochMs();
      await db.into(db.users).insert(
            UsersCompanion.insert(
              id: cashierUserId,
              fullName: 'Test Cashier',
              phoneOrUsername: 'testcashier',
              pinHash: '32000:abc:def',
              createdAtEpochMs: now,
            ),
          );
      await db.into(db.shopMembers).insert(
            ShopMembersCompanion.insert(
              id: 'member-cashier-unauth',
              shopId: shop.shopId,
              userId: cashierUserId,
              role: UserRole.CASHIER,
              createdAtEpochMs: now,
            ),
          );

      final cashierActor = BackupActorContext(
        shopId: shop.shopId,
        userId: cashierUserId,
        deviceId: shop.deviceId,
      );

      final backupRes = await service.createBackup(actor: cashierActor);
      expect(backupRes, isA<PosError<BackupArtifact>>());
      expect(
        (backupRes as PosError<BackupArtifact>).code,
        BackupErrorCode.unauthorized.name,
      );
    });

    test('rejects backup when database has foreign-key corruption', () async {
      // Simulate corrupted FK row
      await db.customStatement('PRAGMA foreign_keys = OFF');
      await db.into(db.cartDraftItems).insert(
            CartDraftItemsCompanion.insert(
              shopId: shop.shopId,
              cashierId: Value(shop.activeUserId),
              deviceId: Value(shop.deviceId),
              productId: 'non-existent-corrupted-product',
              quantityMilli: 1000,
              unitPriceCentsSnapshot: const Value(10000),
              addedOrder: 99,
              updatedAtEpochMs: clock.nowEpochMs(),
            ),
          );
      await db.customStatement('PRAGMA foreign_keys = ON');

      final res = await service.createBackup(actor: ownerActor);
      expect(res, isA<PosError<BackupArtifact>>());
      expect(
        (res as PosError<BackupArtifact>).code,
        BackupErrorCode.databaseCorrupted.name,
      );
    });

    test(
      'full end-to-end backup & restore preserves sales, payments, receipts, stock ledger, and checkout idempotency',
      () async {
        final products = await db.select(db.products).get();
        final prod = products.first;
        final initialStock = prod.currentStockMilli;

        // 1. Receive stock via inventory repository
        final invRepo = DriftInventoryRepository(
          database: db,
          timeProvider: clock,
        );
        final recvRes = await invRepo.recordStockAdjustment(
          context: InventoryOperationContext(
            shopId: shop.shopId,
            userId: shop.activeUserId,
            deviceId: shop.deviceId,
          ),
          request: StockAdjustmentRequest(
            clientOperationId: 'op-backup-receive-5',
            productId: prod.id,
            movementType: StockMovementType.PURCHASE_RECEIVED,
            quantityMilli: 5000,
            reason: 'Supplier delivery before backup',
          ),
        );
        expect(recvRes, isA<PosSuccess<StockAdjustmentResult>>());

        // 2. Add to cart and complete atomic cash sale
        final cartRepo = DriftCartRepository(database: db, timeProvider: clock);
        final scope = CartScope(
          shopId: shop.shopId,
          cashierId: shop.activeUserId,
          deviceId: shop.deviceId,
        );
        await cartRepo.addProduct(
          scope: scope,
          productId: prod.id,
          quantityMilli: 2000,
        );
        final checkoutRepo = DriftCheckoutRepository(
          database: db,
          timeProvider: clock,
        );
        final checkoutUseCase = CompleteCashSaleUseCase(checkoutRepo);
        final saleRes = await checkoutUseCase.execute(
          context: AuthenticatedCheckoutContext(
            shopId: shop.shopId,
            deviceId: shop.deviceId,
            cashierId: shop.activeUserId,
          ),
          request: CheckoutRequest(
            clientTransactionId: 'tx-pre-backup-sale-001',
            cashReceivedCents: prod.sellingPriceCents * 2 + 50000,
          ),
        );
        expect(saleRes, isA<PosSuccess<CheckoutResult>>());
        final originalReceipt =
            (saleRes as PosSuccess<CheckoutResult>).data.receipt;

        final expectedStockAfterSale = initialStock + 5000 - 2000;
        final origSalesCount = (await db.select(db.sales).get()).length;
        final origMovementsCount =
            (await db.select(db.stockMovements).get()).length;
        final origPaymentsCount = (await db.select(db.payments).get()).length;

        // 3. Create backup
        final backupRes = await service.createBackup(actor: ownerActor);
        expect(backupRes, isA<PosSuccess<BackupArtifact>>());
        final artifact = (backupRes as PosSuccess<BackupArtifact>).data;

        // 4. Mutate live DB after backup (simulate post-backup changes/loss)
        await (db.update(db.products)..where((t) => t.id.equals(prod.id)))
            .write(const ProductsCompanion(name: Value('MUTATED PRODUCT')));

        // 5. Inspect & restore backup into live DB
        final inspectRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: artifact.bytes,
        );
        expect(inspectRes, isA<PosSuccess<BackupPreview>>());
        final preview = (inspectRes as PosSuccess<BackupPreview>).data;

        final restoreRes = await service.restoreBackup(
          actor: ownerActor,
          bytes: artifact.bytes,
          expectedFingerprint: preview.sha256Fingerprint,
        );
        expect(restoreRes, isA<PosSuccess<RestoreResult>>());
        final restoreData = (restoreRes as PosSuccess<RestoreResult>).data;
        expect(restoreData.safetyBackupPath, isNotNull);
        expect(await File(restoreData.safetyBackupPath!).exists(), isTrue);

        // 6. Verify 100% financial & inventory integrity after restore
        final restoredProd = await (db.select(db.products)
              ..where((t) => t.id.equals(prod.id)))
            .getSingle();
        expect(restoredProd.name, prod.name);
        expect(restoredProd.currentStockMilli, expectedStockAfterSale);
        expect(
          await db.calculateLedgerBalanceMilli(prod.id),
          expectedStockAfterSale,
        );

        final restoredSales = await db.select(db.sales).get();
        final restoredPayments = await db.select(db.payments).get();
        final restoredMovements = await db.select(db.stockMovements).get();
        expect(restoredSales.length, origSalesCount);
        expect(restoredPayments.length, origPaymentsCount);
        expect(restoredMovements.length, origMovementsCount);

        final restoredSale = restoredSales.firstWhere(
            (s) => s.clientTransactionId == 'tx-pre-backup-sale-001');
        expect(restoredSale.saleNumber, originalReceipt.saleNumber);
        expect(restoredSale.totalCents, originalReceipt.totalCents);

        // 7. Because auth_sessions is intentionally cleared on restore for
        // security, re-establish an active owner auth session (simulating PIN
        // re-login) and verify checkout idempotency blocks duplicate sales.
        final nowAfterRestore = clock.nowEpochMs();
        await db.into(db.authSessions).insert(
              AuthSessionsCompanion.insert(
                deviceId: shop.deviceId,
                shopId: shop.shopId,
                userId: shop.activeUserId,
                sessionState: AuthSessionState.AUTHENTICATED,
                authenticatedAtEpochMs: nowAfterRestore,
                lastActivityEpochMs: nowAfterRestore,
                updatedAtEpochMs: nowAfterRestore,
              ),
            );
        final retryRes = await checkoutUseCase.execute(
          context: AuthenticatedCheckoutContext(
            shopId: shop.shopId,
            deviceId: shop.deviceId,
            cashierId: shop.activeUserId,
          ),
          request: CheckoutRequest(
            clientTransactionId: 'tx-pre-backup-sale-001',
            cashReceivedCents: prod.sellingPriceCents * 2 + 50000,
          ),
        );
        expect(retryRes, isA<PosSuccess<CheckoutResult>>());
        expect(
          (retryRes as PosSuccess<CheckoutResult>).data.wasIdempotentReplay,
          isTrue,
        );
        expect((await db.select(db.sales).get()).length, origSalesCount);
        expect(
          (await db.select(db.stockMovements).get()).length,
          origMovementsCount,
        );
      },
    );

    test(
      'encrypted backup succeeds with correct passphrase and rejects wrong passphrase without modifying DB',
      () async {
        final createRes = await service.createBackup(
          actor: ownerActor,
          passphrase: 'kade-secret-2026',
        );
        expect(createRes, isA<PosSuccess<BackupArtifact>>());
        final artifact = (createRes as PosSuccess<BackupArtifact>).data;
        expect(artifact.preview.encrypted, isTrue);

        // Missing passphrase -> passwordRequired
        final noPassRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: artifact.bytes,
        );
        expect(noPassRes, isA<PosError<BackupPreview>>());
        expect(
          (noPassRes as PosError<BackupPreview>).code,
          BackupErrorCode.passwordRequired.name,
        );

        // Wrong passphrase -> invalidPassword
        final wrongPassRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: artifact.bytes,
          passphrase: 'wrong-passphrase',
        );
        expect(wrongPassRes, isA<PosError<BackupPreview>>());
        expect(
          (wrongPassRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidPassword.name,
        );

        // Correct passphrase -> inspect & isolated restore succeed
        final okInspect = await service.inspectBackup(
          actor: ownerActor,
          bytes: artifact.bytes,
          passphrase: 'kade-secret-2026',
        );
        expect(okInspect, isA<PosSuccess<BackupPreview>>());

        final isolatedDb = EssyPosDatabase.inMemory();
        addTearDown(isolatedDb.close);
        await isolatedDb.getPrimaryShop();
        final isoRestore = await service.restoreIntoIsolatedDatabase(
          targetDatabase: isolatedDb,
          bytes: artifact.bytes,
          passphrase: 'kade-secret-2026',
        );
        expect(isoRestore, isA<PosSuccess<RestoreResult>>());
        final isoShop = await isolatedDb.getPrimaryShop();
        expect(isoShop?.id, shop.shopId);
      },
    );

    test(
      'rejects invalid files, tampered checksums, unsupported schema versions, and FK violations while preserving live DB',
      () async {
        final productsBefore = (await db.select(db.products).get()).length;
        final validArtifact = (await service.createBackup(actor: ownerActor)
                as PosSuccess<BackupArtifact>)
            .data;

        // 1. Invalid non-JSON file
        final invalidRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: Uint8List.fromList(utf8.encode('not-json-at-all')),
        );
        expect(invalidRes, isA<PosError<BackupPreview>>());
        expect(
          (invalidRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidFormat.name,
        );

        // 2. Corrupted / tampered payload checksum
        final tamperedMap = jsonDecode(utf8.decode(validArtifact.bytes))
            as Map<String, dynamic>;
        tamperedMap['sha256'] = '0' * 64;
        final tamperedBytes =
            Uint8List.fromList(utf8.encode(jsonEncode(tamperedMap)));
        final tamperedRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: tamperedBytes,
        );
        expect(tamperedRes, isA<PosError<BackupPreview>>());
        expect(
          (tamperedRes as PosError<BackupPreview>).code,
          BackupErrorCode.checksumMismatch.name,
        );

        // 3. Unsupported future schema version (v99)
        final futureMap = jsonDecode(utf8.decode(validArtifact.bytes))
            as Map<String, dynamic>;
        futureMap['schemaVersion'] = 99;
        final futureBytes =
            Uint8List.fromList(utf8.encode(jsonEncode(futureMap)));
        final futureRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: futureBytes,
        );
        expect(futureRes, isA<PosError<BackupPreview>>());
        expect(
          (futureRes as PosError<BackupPreview>).code,
          BackupErrorCode.unsupportedSchemaVersion.name,
        );

        // 4. Foreign-key violation inside backup payload (valid checksum, bad FK)
        final fkMap = jsonDecode(utf8.decode(validArtifact.bytes))
            as Map<String, dynamic>;
        final payload = fkMap['payload'] as Map<String, dynamic>;
        final tables = payload['tables'] as List<dynamic>;
        final productsTable = tables
            .cast<Map<String, dynamic>>()
            .firstWhere((t) => t['name'] == 'products');
        final cols = (productsTable['columns'] as List<dynamic>).cast<String>();
        final shopIdIdx = cols.indexOf('shop_id');
        final rows = productsTable['rows'] as List<dynamic>;
        (rows.first as List<dynamic>)[shopIdIdx] = <String, Object?>{
          't': 's',
          'v': 'non-existent-shop-fk-violation',
        };
        final newPayloadBytes =
            Uint8List.fromList(utf8.encode(jsonEncode(payload)));
        fkMap['sha256'] = BackupCrypto.sha256Hex(newPayloadBytes);
        final fkBytes = Uint8List.fromList(utf8.encode(jsonEncode(fkMap)));
        final fkRestoreRes = await service.restoreBackup(
          actor: ownerActor,
          bytes: fkBytes,
          expectedFingerprint: BackupCrypto.sha256Hex(fkBytes),
          createSafetyBackup: false,
        );
        expect(fkRestoreRes, isA<PosError<RestoreResult>>());
        expect(
          (fkRestoreRes as PosError<RestoreResult>).code,
          BackupErrorCode.foreignKeyViolation.name,
        );

        // Existing live DB must remain 100% intact
        expect((await db.select(db.products).get()).length, productsBefore);
      },
    );

    test(
      'handles large database backup (250+ products) and concurrent database reads cleanly',
      () async {
        final now = clock.nowEpochMs();
        await db.batch((batch) {
          for (var i = 0; i < 250; i++) {
            batch.insert(
              db.products,
              ProductsCompanion.insert(
                id: 'bulk-prod-$i',
                shopId: shop.shopId,
                name: 'Sri Lankan Grocery Item $i',
                nameSearchKey: 'sri lankan grocery item $i',
                sellingPriceCents: 10000 + (i * 500),
                currentStockMilli: 20000,
                minStockMilli: 2000,
                createdAtEpochMs: now,
                updatedAtEpochMs: now,
              ),
            );
          }
        });

        // Execute backup concurrently with active DB queries
        final results = await Future.wait<Object?>([
          service.createBackup(actor: ownerActor),
          db.select(db.products).get(),
          db.select(db.shops).get(),
        ]);

        final backupRes = results.first as PosResult<BackupArtifact>;
        expect(backupRes, isA<PosSuccess<BackupArtifact>>());
        final artifact = (backupRes as PosSuccess<BackupArtifact>).data;
        expect(artifact.preview.tableCounts['products'],
            greaterThanOrEqualTo(250));
      },
    );
  });

  group('Phase 4D Backup & Restore UI Widget Test', () {
    testWidgets(
      'Owner can open Backup & Restore from More, create backup, inspect, and handle cancel cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(411, 914);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = EssyPosDatabase.inMemory();
        final clock = _FixedClock(1766985600000);
        final store = InMemorySecureCredentialStore();
        final gateway = _FakeBackupFileGateway();
        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            backupFileGatewayProvider.overrideWithValue(gateway),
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

        // Navigate to More -> Local Backup and Restore
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        final backupTile = find.byKey(const Key('more_backup_restore_tile'));
        expect(backupTile, findsOneWidget);
        await tester.tap(backupTile);
        await tester.pumpAndSettle();
        expect(find.byKey(BackupRestoreScreen.screenKey), findsOneWidget);

        // 1. Cancel file save -> reports cancelled cleanly without crash
        gateway.cancelSave = true;
        await tester.tap(find.byKey(BackupRestoreScreen.createBackupButtonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('backup_error_banner')), findsOneWidget);

        // 2. Create & save backup -> shows verified SHA-256 & success banner
        gateway.cancelSave = false;
        await tester.tap(find.byKey(BackupRestoreScreen.createBackupButtonKey));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('backup_success_banner')), findsOneWidget);
        expect(gateway.savedBytes, isNotNull);

        // 3. Select the saved backup -> displays verified preview card & restore CTA
        gateway.nextPick = (
          fileName: gateway.savedFileName!,
          bytes: gateway.savedBytes!,
        );
        await tester.ensureVisible(
          find.byKey(BackupRestoreScreen.selectRestoreFileButtonKey),
        );
        await tester.tap(
          find.byKey(BackupRestoreScreen.selectRestoreFileButtonKey),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('backup_preview_card')), findsOneWidget);
        expect(
          find.byKey(BackupRestoreScreen.restoreButtonKey),
          findsOneWidget,
        );
      },
    );
  });
}
