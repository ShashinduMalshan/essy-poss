import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/backup/data/backup_crypto.dart';
import 'package:essy_pos_flutter/features/backup/data/local_backup_service.dart';
import 'package:essy_pos_flutter/features/backup/domain/backup_models.dart';
import 'package:essy_pos_flutter/features/backup/presentation/backup_providers.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/checkout/data/drift_checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/complete_cash_sale_use_case.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _FixedClock extends TimeProvider {
  _FixedClock(this._nowMs);
  int _nowMs;
  void advance(int ms) => _nowMs += ms;
  @override
  int nowEpochMs() => _nowMs;
}

class _TestGateway implements BackupFileGateway {
  ({String fileName, Uint8List bytes})? nextPick;
  bool throwTooLarge = false;

  @override
  Future<String?> saveBackupFile({
    required String suggestedFileName,
    required Uint8List bytes,
  }) async =>
      '/virtual/$suggestedFileName';

  @override
  Future<({String fileName, Uint8List bytes})?> pickBackupFile() async {
    if (throwTooLarge) {
      throw const FormatException(
        'Selected file exceeds the 50 MB backup size limit.',
      );
    }
    return nextPick;
  }
}

Future<void> _assertDbInvariants(
  EssyPosDatabase db, {
  required String expectedShopName,
  required int expectedProducts,
  required int expectedSales,
  required int expectedSalesTotalCents,
}) async {
  final integrity = await db.customSelect('PRAGMA integrity_check').get();
  expect(integrity.single.data.values.first, 'ok');
  final fk = await db.customSelect('PRAGMA foreign_key_check').get();
  expect(fk, isEmpty);

  final shop = (await db.getPrimaryShop())!;
  expect(shop.name, expectedShopName);

  final products = await db.select(db.products).get();
  final sales = await db.select(db.sales).get();
  final payments = await db.select(db.payments).get();
  expect(products.length, expectedProducts);
  expect(sales.length, expectedSales);
  expect(
    sales.fold<int>(0, (s, r) => s + r.totalCents),
    expectedSalesTotalCents,
  );
  expect(
    payments.fold<int>(0, (s, r) => s + r.netAmountCents),
    expectedSalesTotalCents,
  );
  for (final prod in products) {
    expect(prod.currentStockMilli, greaterThanOrEqualTo(0));
    expect(
      await db.calculateLedgerBalanceMilli(prod.id),
      prod.currentStockMilli,
    );
  }
}

void main() {
  group('Phase 4.3 Backup & Restore Security and Reliability Audit', () {
    test(
      'Cryptographic, metadata, staging, and legacy v1 attacks all reject cleanly while preserving live DB invariants',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('essy_p43_attacks_');
        final db = EssyPosDatabase.inMemory();
        final clock = _FixedClock(1766985600000);
        addTearDown(() async {
          await db.close();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;
        await (db.update(db.shops)..where((t) => t.id.equals(snap.shopId)))
            .write(const ShopsCompanion(name: Value('Galle Fort Grocer')));

        final cartRepo = DriftCartRepository(database: db, timeProvider: clock);
        final checkoutUseCase = CompleteCashSaleUseCase(
          DriftCheckoutRepository(database: db, timeProvider: clock),
        );
        final prods = await db.select(db.products).get();
        await cartRepo.addProduct(
          scope: CartScope(
            shopId: snap.shopId,
            cashierId: snap.activeUserId,
            deviceId: snap.deviceId,
          ),
          productId: prods.first.id,
          quantityMilli: 1000,
        );
        final saleRes = await checkoutUseCase.execute(
          context: AuthenticatedCheckoutContext(
            shopId: snap.shopId,
            deviceId: snap.deviceId,
            cashierId: snap.activeUserId,
          ),
          request: CheckoutRequest(
            clientTransactionId: 'tx-p43-01',
            cashReceivedCents: prods.first.sellingPriceCents + 5000,
          ),
        );
        expect(saleRes, isA<PosSuccess<CheckoutResult>>());
        final origTotal = (await db.select(db.sales).get())
            .fold<int>(0, (s, r) => s + r.totalCents);

        final service = LocalBackupService(
          database: db,
          timeProvider: clock,
          safetyBackupDirectoryResolver: () async => tempDir,
          kdfIterationsOverride: 5000,
        );
        final actor = BackupActorContext(
          shopId: snap.shopId,
          userId: snap.activeUserId,
          deviceId: snap.deviceId,
        );

        // Concurrent backup creation requests serialize cleanly
        final concurrent = await Future.wait([
          service.createBackup(actor: actor, passphrase: 'VaultPass#43'),
          service.createBackup(actor: actor),
        ]);
        expect(concurrent[0], isA<PosSuccess<BackupArtifact>>());
        expect(concurrent[1], isA<PosSuccess<BackupArtifact>>());
        final encArt = (concurrent[0] as PosSuccess<BackupArtifact>).data;
        final plainArt = (concurrent[1] as PosSuccess<BackupArtifact>).data;

        // 1. Atomic write failure on unwritable target cleans up .tmp without leaking raw paths
        final badTarget = File(p.join(tempDir.path, 'as_dir'));
        await Directory(badTarget.path).create();
        final writeErr = await service.writeBackupAtomically(
          artifact: plainArt,
          targetFile: badTarget,
        );
        expect(writeErr, isA<PosError<BackupArtifact>>());
        expect(
          (writeErr as PosError<BackupArtifact>).code,
          BackupErrorCode.storageError.name,
        );
        expect(await File('${badTarget.path}.tmp').exists(), isFalse);

        // 2. Tampered AES-256-GCM tag -> rejected
        final badTagMap =
            jsonDecode(utf8.decode(encArt.bytes)) as Map<String, dynamic>;
        final encObj = Map<String, dynamic>.from(
          badTagMap['encryption'] as Map<String, dynamic>,
        );
        final tagBytes = base64Url.decode(encObj['tag'] as String);
        tagBytes[0] ^= 0xff;
        encObj['tag'] = base64Url.encode(tagBytes);
        badTagMap['encryption'] = encObj;
        final badTagBytes =
            Uint8List.fromList(utf8.encode(jsonEncode(badTagMap)));
        final tagRes = await service.restoreBackup(
          actor: actor,
          bytes: badTagBytes,
          expectedFingerprint: BackupCrypto.sha256Hex(badTagBytes),
          passphrase: 'VaultPass#43',
        );
        expect(tagRes, isA<PosError<RestoreResult>>());
        expect(
          (tagRes as PosError<RestoreResult>).code,
          BackupErrorCode.invalidPassword.name,
        );

        // 3. Tampered AAD metadata (shopName altered) -> rejected
        final badAadMap =
            jsonDecode(utf8.decode(encArt.bytes)) as Map<String, dynamic>;
        badAadMap['shopName'] = 'Tampered Shop';
        final badAadBytes =
            Uint8List.fromList(utf8.encode(jsonEncode(badAadMap)));
        final aadRes = await service.restoreBackup(
          actor: actor,
          bytes: badAadBytes,
          expectedFingerprint: BackupCrypto.sha256Hex(badAadBytes),
          passphrase: 'VaultPass#43',
        );
        expect(aadRes, isA<PosError<RestoreResult>>());
        expect(
          (aadRes as PosError<RestoreResult>).code,
          BackupErrorCode.invalidPassword.name,
        );

        // 4. SEC-43-03: Malformed legacy v1 (short salt / bad MAC hex) rejected immediately
        final badLegacyV1 = Uint8List.fromList(
          utf8.encode(
            jsonEncode({
              'format': LocalBackupService.formatName,
              'backupVersion': 1,
              'schemaVersion': 8,
              'appVersion': '1.0.0+1',
              'createdAtEpochMs': clock.nowEpochMs(),
              'createdAtColombo': clock.formatDateTime(clock.nowEpochMs()),
              'encrypted': true,
              'sha256': '0' * 64,
              'encryption': {
                'cipher': 'SHA256-CTR-HMAC-SHA256',
                'kdf': 'PBKDF2-HMAC-SHA256',
                'iterations': 500000,
                'salt': base64Url.encode([1, 2, 3]),
                'iv': base64Url.encode([1, 2, 3]),
                'mac': 'not-64-hex',
                'ciphertext': base64.encode([1, 2, 3]),
              },
            }),
          ),
        );
        final legSw = Stopwatch()..start();
        final legRes = await service.inspectBackup(
          actor: actor,
          bytes: badLegacyV1,
          passphrase: 'any',
        );
        legSw.stop();
        expect(legRes, isA<PosError<BackupPreview>>());
        expect(
          (legRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidFormat.name,
        );
        expect(legSw.elapsedMilliseconds, lessThan(200));

        // Helper to craft valid-checksum tampered plain backups
        Uint8List resignPlain(
          void Function(List<dynamic> tables) mutateTables,
        ) {
          final map =
              jsonDecode(utf8.decode(plainArt.bytes)) as Map<String, dynamic>;
          final payload = map['payload'] as Map<String, dynamic>;
          final tables = payload['tables'] as List<dynamic>;
          mutateTables(tables);
          final pBytes = Uint8List.fromList(utf8.encode(jsonEncode(payload)));
          map['sha256'] = BackupCrypto.sha256Hex(pBytes);
          return Uint8List.fromList(utf8.encode(jsonEncode(map)));
        }

        // 5. REL-43-01: Negative stock balance rejected in staging
        final negStockBytes = resignPlain((tables) {
          final prodTable = tables.firstWhere((t) => t['name'] == 'products')
              as Map<String, dynamic>;
          final cols = (prodTable['columns'] as List).cast<String>();
          final idx = cols.indexOf('current_stock_milli');
          final row = (prodTable['rows'] as List).first as List;
          row[idx] = {'t': 'i', 'v': -5000};
        });
        final negStockRes = await service.restoreBackup(
          actor: actor,
          bytes: negStockBytes,
          expectedFingerprint: BackupCrypto.sha256Hex(negStockBytes),
        );
        expect(negStockRes, isA<PosError<RestoreResult>>());
        expect(
          (negStockRes as PosError<RestoreResult>).code,
          BackupErrorCode.databaseCorrupted.name,
        );

        // 6. REL-43-01: Missing device record for primary shop rejected in staging
        final noDeviceBytes = resignPlain((tables) {
          final devTable = tables.firstWhere((t) => t['name'] == 'devices')
              as Map<String, dynamic>;
          devTable['rows'] = <dynamic>[];
          // Clear child tables referencing devices so FK passes and device-check triggers
          for (final child in [
            'sales',
            'sale_items',
            'payments',
            'stock_movements',
            'sync_events',
            'device_sync_cursors',
            'checkout_sessions',
          ]) {
            final match = tables.where((t) => t['name'] == child);
            for (final m in match) {
              (m as Map<String, dynamic>)['rows'] = <dynamic>[];
            }
          }
        });
        final noDevRes = await service.restoreBackup(
          actor: actor,
          bytes: noDeviceBytes,
          expectedFingerprint: BackupCrypto.sha256Hex(noDeviceBytes),
        );
        expect(noDevRes, isA<PosError<RestoreResult>>());
        expect(
          (noDevRes as PosError<RestoreResult>).code,
          BackupErrorCode.missingRequiredData.name,
        );

        // Verify live DB invariants remain 100% untouched after all attacks
        await _assertDbInvariants(
          db,
          expectedShopName: 'Galle Fort Grocer',
          expectedProducts: prods.length,
          expectedSales: 1,
          expectedSalesTotalCents: origTotal,
        );
      },
    );

    test(
      'REL-43-02 & REL-43-05: File-backed WAL restore notifies reactive Drift streams, checkpoints WAL, survives reopen, and prunes old safety backups',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('essy_p43_wal_restore_');
        final dbFile = File(p.join(tempDir.path, 'essy_pos_wal.db'));
        final clock = _FixedClock(1766985600000);
        EssyPosDatabase? db = EssyPosDatabase.openFileSync(dbFile);
        addTearDown(() async {
          await db?.close();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;
        await (db.update(db.shops)..where((t) => t.id.equals(snap.shopId)))
            .write(const ShopsCompanion(name: Value('Matara Traders')));

        final service = LocalBackupService(
          database: db,
          timeProvider: clock,
          safetyBackupDirectoryResolver: () async => tempDir,
          kdfIterationsOverride: 5000,
        );
        final actor = BackupActorContext(
          shopId: snap.shopId,
          userId: snap.activeUserId,
          deviceId: snap.deviceId,
        );
        final backupArt = (await service.createBackup(
                actor: actor,
                passphrase: 'WalKey#43') as PosSuccess<BackupArtifact>)
            .data;

        // Mutate shop name, then subscribe to reactive Drift stream BEFORE restore
        await (db.update(db.shops)..where((t) => t.id.equals(snap.shopId)))
            .write(const ShopsCompanion(name: Value('Mutated Temp Shop')));

        final observedNames = <String>[];
        final sub = db.select(db.shops).watch().listen((rows) {
          if (rows.isNotEmpty) {
            observedNames.add(rows.first.name);
          }
        });
        addTearDown(sub.cancel);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        // Perform 4 restores to also verify safety-backup pruning (keepCount = 3)
        for (var i = 0; i < 4; i++) {
          clock.advance(1000);
          final res = await service.restoreBackup(
            actor: actor,
            bytes: backupArt.bytes,
            expectedFingerprint: backupArt.preview.sha256Fingerprint,
            passphrase: 'WalKey#43',
          );
          expect(res, isA<PosSuccess<RestoreResult>>());
        }
        await Future<void>.delayed(const Duration(milliseconds: 50));

        // REL-43-02: Reactive Drift stream emitted restored shop name without app restart
        expect(observedNames, contains('Matara Traders'));

        // REL-43-05: Safety backups directory pruned to 3 newest files
        final safetyDir = Directory(p.join(tempDir.path, 'backups'));
        final safetyFiles = await safetyDir
            .list()
            .where((e) => e is File && p.basename(e.path).startsWith('safety_'))
            .toList();
        expect(safetyFiles.length, 3);

        // Close and reopen file-backed SQLite DB to verify WAL checkpoint durability
        final origProductsCount = (await db.select(db.products).get()).length;
        await sub.cancel();
        await db.close();
        db = EssyPosDatabase.openFileSync(dbFile);
        await _assertDbInvariants(
          db,
          expectedShopName: 'Matara Traders',
          expectedProducts: origProductsCount,
          expectedSales: 0,
          expectedSalesTotalCents: 0,
        );
      },
    );

    test(
      'SEC-43-01 & SEC-43-02: Oversized file rejected cleanly and switching to encrypted file clears stale preview',
      () async {
        final db = EssyPosDatabase.inMemory();
        final clock = _FixedClock(1766985600000);
        final store = InMemorySecureCredentialStore();
        final gateway = _TestGateway();
        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;

        final service = LocalBackupService(
          database: db,
          timeProvider: clock,
          kdfIterationsOverride: 5000,
        );
        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            backupFileGatewayProvider.overrideWithValue(gateway),
            localBackupServiceProvider.overrideWithValue(service),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });

        await container.read(shopFoundationBootstrapProvider.future);
        await container
            .read(authSessionControllerProvider.notifier)
            .initializeSession();
        final controller =
            container.read(backupRestoreControllerProvider.notifier);

        final actor = BackupActorContext(
          shopId: snap.shopId,
          userId: snap.activeUserId,
          deviceId: snap.deviceId,
        );
        final plainArt = (await service.createBackup(actor: actor)
                as PosSuccess<BackupArtifact>)
            .data;
        final encArt = (await service.createBackup(
          actor: actor,
          passphrase: 'Secret#43',
        ) as PosSuccess<BackupArtifact>)
            .data;

        // 1. Inspect plain backup -> inspectedPreview is populated
        gateway.nextPick =
            (fileName: 'plain.essybackup', bytes: plainArt.bytes);
        await controller.pickAndInspectBackup();
        expect(
          container.read(backupRestoreControllerProvider).inspectedPreview,
          isNotNull,
        );

        // 2. SEC-43-02: Pick encrypted backup -> stale inspectedPreview MUST be cleared
        gateway.nextPick = (fileName: 'enc.essybackup', bytes: encArt.bytes);
        await controller.pickAndInspectBackup();
        final afterEncPick = container.read(backupRestoreControllerProvider);
        expect(afterEncPick.requiresPassphrase, isTrue);
        expect(afterEncPick.inspectedPreview, isNull);

        // 3. SEC-43-01: Oversized file rejected cleanly with fileTooLarge
        gateway.throwTooLarge = true;
        await controller.pickAndInspectBackup();
        final afterLarge = container.read(backupRestoreControllerProvider);
        expect(afterLarge.errorCode, BackupErrorCode.fileTooLarge.name);
        expect(afterLarge.inspectedPreview, isNull);
        expect(afterLarge.isWorking, isFalse);
      },
    );

    test(
      'Stage 7 Synthetic Large-Dataset Benchmark (500 products, 100 sales, ~1,600+ records) with production 600,000 PBKDF2 iterations',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('essy_p43_perf_');
        final dbFile = File(p.join(tempDir.path, 'perf_source.db'));
        final isoFile = File(p.join(tempDir.path, 'perf_restored.db'));
        final clock = _FixedClock(1766985600000);
        final db = EssyPosDatabase.openFileSync(dbFile);
        final isoDb = EssyPosDatabase.openFileSync(isoFile);
        addTearDown(() async {
          await db.close();
          await isoDb.close();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        await isoDb.getPrimaryShop();
        final snap = (await db.loadFoundationSnapshot())!;
        final catId = (await db.select(db.categories).get()).first.id;

        // Seed 500 synthetic products + opening stock movements
        await db.batch((batch) {
          for (var i = 0; i < 500; i++) {
            final pid = 'perf-prod-$i';
            batch.insert(
              db.products,
              ProductsCompanion.insert(
                id: pid,
                shopId: snap.shopId,
                categoryId: Value(catId),
                name: 'Synthetic Item $i',
                nameSearchKey: 'synthetic item $i',
                sku: Value('SKU-${i.toString().padLeft(4, '0')}'),
                barcode: Value('890000${i.toString().padLeft(6, '0')}'),
                sellingPriceCents: 15000 + (i * 100),
                costPriceCents: Value(10000 + (i * 50)),
                unitType: const Value(UnitType.PCS),
                currentStockMilli: 50000,
                minStockMilli: 5000,
                isActive: const Value(true),
                createdAtEpochMs: clock.nowEpochMs(),
                updatedAtEpochMs: clock.nowEpochMs(),
              ),
            );
            batch.insert(
              db.stockMovements,
              StockMovementsCompanion.insert(
                id: 'perf-open-$i',
                shopId: snap.shopId,
                productId: pid,
                movementType: StockMovementType.OPENING_STOCK,
                quantityDeltaMilli: 50000,
                balanceAfterMilli: 50000,
                userId: snap.activeUserId,
                deviceId: snap.deviceId,
                businessTimestampEpochMs: Value(clock.nowEpochMs()),
                createdAtEpochMs: clock.nowEpochMs(),
              ),
            );
          }
        });

        // Execute 100 real offline cash sales (2 items each -> 200 sale_items, 100 payments, 200 stock_movements)
        final cartRepo = DriftCartRepository(database: db, timeProvider: clock);
        final checkout = CompleteCashSaleUseCase(
          DriftCheckoutRepository(database: db, timeProvider: clock),
        );
        final scope = CartScope(
          shopId: snap.shopId,
          cashierId: snap.activeUserId,
          deviceId: snap.deviceId,
        );
        for (var s = 0; s < 100; s++) {
          clock.advance(1000);
          await cartRepo.addProduct(
            scope: scope,
            productId: 'perf-prod-${s % 500}',
            quantityMilli: 1000,
          );
          await cartRepo.addProduct(
            scope: scope,
            productId: 'perf-prod-${(s + 1) % 500}',
            quantityMilli: 1000,
          );
          final res = await checkout.execute(
            context: AuthenticatedCheckoutContext(
              shopId: snap.shopId,
              deviceId: snap.deviceId,
              cashierId: snap.activeUserId,
            ),
            request: CheckoutRequest(
              clientTransactionId: 'perf-tx-$s',
              cashReceivedCents: 500000,
            ),
          );
          expect(res, isA<PosSuccess<CheckoutResult>>());
        }

        // Production 600,000 PBKDF2 iterations service
        final prodService = LocalBackupService(
          database: db,
          timeProvider: clock,
          safetyBackupDirectoryResolver: () async => tempDir,
        );
        final actor = BackupActorContext(
          shopId: snap.shopId,
          userId: snap.activeUserId,
          deviceId: snap.deviceId,
        );

        final plainSw = Stopwatch()..start();
        final plainRes = await prodService.createBackup(actor: actor);
        plainSw.stop();
        expect(plainRes, isA<PosSuccess<BackupArtifact>>());
        final plainArt = (plainRes as PosSuccess<BackupArtifact>).data;

        final encSw = Stopwatch()..start();
        final encRes = await prodService.createBackup(
          actor: actor,
          passphrase: 'PerfBench#2026',
        );
        encSw.stop();
        expect(encRes, isA<PosSuccess<BackupArtifact>>());
        final encArt = (encRes as PosSuccess<BackupArtifact>).data;

        final previewSw = Stopwatch()..start();
        final prevRes = await prodService.inspectBackup(
          actor: actor,
          bytes: encArt.bytes,
          passphrase: 'PerfBench#2026',
        );
        previewSw.stop();
        expect(prevRes, isA<PosSuccess<BackupPreview>>());

        final restoreSw = Stopwatch()..start();
        final restRes = await prodService.restoreIntoIsolatedDatabase(
          targetDatabase: isoDb,
          bytes: encArt.bytes,
          passphrase: 'PerfBench#2026',
        );
        restoreSw.stop();
        expect(restRes, isA<PosSuccess<RestoreResult>>());

        // ignore: avoid_print
        print(
          'PERF_43: records=${encArt.preview.recordCount} '
          'plainBytes=${plainArt.bytes.length} plainMs=${plainSw.elapsedMilliseconds} '
          'encBytes=${encArt.bytes.length} enc600kMs=${encSw.elapsedMilliseconds} '
          'preview600kMs=${previewSw.elapsedMilliseconds} '
          'isolatedRestore600kMs=${restoreSw.elapsedMilliseconds}',
        );
        expect(encArt.preview.recordCount, greaterThan(1500));
        final isoSales = await isoDb.select(isoDb.sales).get();
        expect(isoSales.length, 100);
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  });
}
