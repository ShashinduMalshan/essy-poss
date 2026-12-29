import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:essy_pos_flutter/app/app.dart';
import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/database_providers.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/core/security/secure_credential_store.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/authentication/presentation/auth_providers.dart';
import 'package:essy_pos_flutter/features/backup/data/local_backup_service.dart';
import 'package:essy_pos_flutter/features/backup/domain/backup_models.dart';
import 'package:essy_pos_flutter/features/backup/presentation/backup_providers.dart';
import 'package:essy_pos_flutter/features/backup/presentation/backup_restore_screen.dart';
import 'package:essy_pos_flutter/features/cart/data/drift_cart_repository.dart';
import 'package:essy_pos_flutter/features/cart/domain/cart_model.dart';
import 'package:essy_pos_flutter/features/checkout/data/drift_checkout_repository.dart';
import 'package:essy_pos_flutter/features/checkout/domain/checkout_models.dart';
import 'package:essy_pos_flutter/features/checkout/domain/complete_cash_sale_use_case.dart';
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

class _ConfigurableBackupFileGateway implements BackupFileGateway {
  Uint8List? savedBytes;
  String? savedFileName;
  ({String fileName, Uint8List bytes})? nextPick;
  bool cancelPick = false;
  bool throwPermissionError = false;

  @override
  Future<String?> saveBackupFile({
    required String suggestedFileName,
    required Uint8List bytes,
  }) async {
    savedFileName = suggestedFileName;
    savedBytes = bytes;
    return '/virtual/saf/$suggestedFileName';
  }

  @override
  Future<({String fileName, Uint8List bytes})?> pickBackupFile() async {
    if (throwPermissionError) {
      throw const FileSystemException('SAF permission denied by OS');
    }
    if (cancelPick) {
      return null;
    }
    return nextPick;
  }
}

Future<void> _waitForBackupIdle(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pump();
  final sw = Stopwatch()..start();
  while (container.read(backupRestoreControllerProvider).isWorking &&
      sw.elapsed < const Duration(seconds: 15)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 30));
  }
  await tester.pumpAndSettle();
}

void main() {
  group('Phase 4.2 Full Backup & Restore UI Workflow and Failure Recovery', () {
    testWidgets(
      'End-to-end encrypted v2 UI backup, post-backup mutation, full UI restore, and financial/ledger/auth recovery on isolated DB',
      (tester) async {
        tester.view.physicalSize = const Size(411, 914);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final tempDir =
            Directory.systemTemp.createTempSync('essy_p42_ui_restore_');
        final db = EssyPosDatabase.inMemory();
        final clock = _FixedClock(1766985600000);
        final store = InMemorySecureCredentialStore();
        final gateway = _ConfigurableBackupFileGateway();

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;

        // Customize isolated test shop with multiple sales & payments
        await (db.update(db.shops)..where((t) => t.id.equals(snap.shopId)))
            .write(const ShopsCompanion(name: Value('Kandy Spice Mart')));

        final cartRepo = DriftCartRepository(database: db, timeProvider: clock);
        final checkoutUseCase = CompleteCashSaleUseCase(
          DriftCheckoutRepository(database: db, timeProvider: clock),
        );
        final scope = CartScope(
          shopId: snap.shopId,
          cashierId: snap.activeUserId,
          deviceId: snap.deviceId,
        );
        final prods = await db.select(db.products).get();
        for (var i = 0; i < 3; i++) {
          clock.advance(5000);
          final prod = prods[i];
          await cartRepo.addProduct(
            scope: scope,
            productId: prod.id,
            quantityMilli: 2000,
          );
          final res = await checkoutUseCase.execute(
            context: AuthenticatedCheckoutContext(
              shopId: snap.shopId,
              deviceId: snap.deviceId,
              cashierId: snap.activeUserId,
            ),
            request: CheckoutRequest(
              clientTransactionId: 'tx-p42-sale-$i',
              cashReceivedCents: prod.sellingPriceCents * 2 + 10000,
            ),
          );
          expect(res, isA<PosSuccess<CheckoutResult>>());
        }

        final origSales = await db.select(db.sales).get();
        final origPayments = await db.select(db.payments).get();
        final origMovements = await db.select(db.stockMovements).get();
        final origProducts = await db.select(db.products).get();
        final origSalesTotal =
            origSales.fold<int>(0, (s, r) => s + r.totalCents);
        final origPayTotal =
            origPayments.fold<int>(0, (s, r) => s + r.netAmountCents);
        expect(origSales.length, 3);
        expect(origSalesTotal, origPayTotal);

        final fastBackupService = LocalBackupService(
          database: db,
          timeProvider: clock,
          safetyBackupDirectoryResolver: () async => tempDir,
          kdfIterationsOverride: 10000,
        );

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            backupFileGatewayProvider.overrideWithValue(gateway),
            localBackupServiceProvider.overrideWithValue(fastBackupService),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const EssyPosApp(),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Open More -> Local Backup and Restore
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('more_backup_restore_tile')));
        await tester.pumpAndSettle();
        expect(find.byKey(BackupRestoreScreen.screenKey), findsOneWidget);

        // 2. Enable encryption, enter passphrase, create v2 encrypted backup
        const testPass = 'KandySpice#2026';
        await tester.tap(find.byKey(BackupRestoreScreen.encryptSwitchKey));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(BackupRestoreScreen.backupPassphraseFieldKey),
          testPass,
        );
        await tester.tap(find.byKey(BackupRestoreScreen.createBackupButtonKey));
        await _waitForBackupIdle(tester, container);
        expect(find.byKey(const Key('backup_success_banner')), findsOneWidget);
        expect(gateway.savedBytes, isNotNull);

        // 3. Mutate isolated DB after backup
        await (db.update(db.shops)..where((t) => t.id.equals(snap.shopId)))
            .write(const ShopsCompanion(name: Value('MUTATED POST-BACKUP')));
        await (db.update(db.products)
              ..where((t) => t.id.equals(prods.first.id)))
            .write(const ProductsCompanion(currentStockMilli: Value(999000)));

        // 4. Select encrypted backup via SAF -> requires passphrase -> verify -> confirm -> restore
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
        expect(
          find.byKey(BackupRestoreScreen.restorePassphraseFieldKey),
          findsOneWidget,
        );

        // First try wrong password -> error banner, cannot restore
        await tester.enterText(
          find.byKey(BackupRestoreScreen.restorePassphraseFieldKey),
          'WrongPassword!',
        );
        await tester.ensureVisible(
          find.byKey(BackupRestoreScreen.unlockBackupButtonKey),
        );
        await tester.tap(find.byKey(BackupRestoreScreen.unlockBackupButtonKey));
        await _waitForBackupIdle(tester, container);
        expect(find.byKey(const Key('backup_error_banner')), findsOneWidget);
        expect(find.byKey(BackupRestoreScreen.restoreButtonKey), findsNothing);

        // Enter correct password -> verified preview appears
        await tester.enterText(
          find.byKey(BackupRestoreScreen.restorePassphraseFieldKey),
          testPass,
        );
        await tester.tap(find.byKey(BackupRestoreScreen.unlockBackupButtonKey));
        await _waitForBackupIdle(tester, container);
        expect(find.byKey(const Key('backup_preview_card')), findsOneWidget);

        // Tap Restore -> first cancel confirmation dialog -> verify no change
        await tester.ensureVisible(
          find.byKey(BackupRestoreScreen.restoreButtonKey),
        );
        await tester.tap(find.byKey(BackupRestoreScreen.restoreButtonKey));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect((await db.getPrimaryShop())!.name, 'MUTATED POST-BACKUP');

        // Tap Restore -> Confirm -> full atomic restore runs
        await tester.tap(find.byKey(BackupRestoreScreen.restoreButtonKey));
        await tester.pumpAndSettle();
        await tester
            .tap(find.byKey(BackupRestoreScreen.restoreConfirmButtonKey));
        await _waitForBackupIdle(tester, container);

        // 5. Verify auth cleanly logged out & re-bound to restored shop (REC-02)
        final authState = container.read(authSessionControllerProvider);
        expect(authState.status, AuthSessionStatus.unauthenticated);
        expect(authState.shopId, snap.shopId);

        // 6. Verify restored DB matches pre-mutation state & financial/ledger parity
        final restoredShop = (await db.getPrimaryShop())!;
        expect(restoredShop.name, 'Kandy Spice Mart');

        final restoredSales = await db.select(db.sales).get();
        final restoredPayments = await db.select(db.payments).get();
        final restoredMovements = await db.select(db.stockMovements).get();
        final restoredProducts = await db.select(db.products).get();
        expect(restoredSales.length, origSales.length);
        expect(restoredPayments.length, origPayments.length);
        expect(restoredMovements.length, origMovements.length);
        expect(restoredProducts.length, origProducts.length);
        expect(
          restoredSales.fold<int>(0, (s, r) => s + r.totalCents),
          origSalesTotal,
        );
        expect(
          restoredPayments.fold<int>(0, (s, r) => s + r.netAmountCents),
          origPayTotal,
        );

        final integrity = await db.customSelect('PRAGMA integrity_check').get();
        expect(integrity.single.data.values.first, 'ok');
        final fk = await db.customSelect('PRAGMA foreign_key_check').get();
        expect(fk, isEmpty);
        for (final prod in restoredProducts) {
          expect(
            await db.calculateLedgerBalanceMilli(prod.id),
            prod.currentStockMilli,
          );
        }
      },
    );

    test(
      'Failure recovery matrix: SAF permission error, user cancel, insufficient storage (REC-01), and TOCTOU mismatch preserve live DB',
      () async {
        final tempDir =
            await Directory.systemTemp.createTemp('essy_p42_failures_');
        final db = EssyPosDatabase.inMemory();
        final clock = _FixedClock(1766985600000);
        final store = InMemorySecureCredentialStore();
        final gateway = _ConfigurableBackupFileGateway();

        await DatabaseInitializer(database: db, timeProvider: clock)
            .ensureInitialized();
        final snap = (await db.loadFoundationSnapshot())!;

        // Service whose safety-backup directory simulates insufficient storage
        final fullDiskService = LocalBackupService(
          database: db,
          timeProvider: clock,
          safetyBackupDirectoryResolver: () async =>
              throw const FileSystemException('No space left on device'),
          kdfIterationsOverride: 10000,
        );

        final container = ProviderContainer(
          overrides: [
            essyPosDatabaseProvider.overrideWithValue(db),
            timeProvider.overrideWithValue(clock),
            secureCredentialStoreProvider.overrideWithValue(store),
            seedDemoShopOnEmptyDatabaseProvider.overrideWithValue(true),
            backupFileGatewayProvider.overrideWithValue(gateway),
            localBackupServiceProvider.overrideWithValue(fullDiskService),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });

        await container.read(shopFoundationBootstrapProvider.future);
        await container
            .read(authSessionControllerProvider.notifier)
            .initializeSession();

        final controller =
            container.read(backupRestoreControllerProvider.notifier);

        // 1. User cancels SAF picker -> clean no-op, isWorking == false
        gateway.cancelPick = true;
        await controller.pickAndInspectBackup();
        expect(
          container.read(backupRestoreControllerProvider).isWorking,
          isFalse,
        );
        expect(
          container.read(backupRestoreControllerProvider).errorMessage,
          isNull,
        );

        // 2. SAF permission error -> clean error message, isWorking == false
        gateway.cancelPick = false;
        gateway.throwPermissionError = true;
        await controller.pickAndInspectBackup();
        final permState = container.read(backupRestoreControllerProvider);
        expect(permState.isWorking, isFalse);
        expect(permState.errorCode, BackupErrorCode.storageError.name);
        gateway.throwPermissionError = false;

        // 3. REC-01: Insufficient storage during pre-restore safety backup aborts restore safely
        final actor = BackupActorContext(
          shopId: snap.shopId,
          userId: snap.activeUserId,
          deviceId: snap.deviceId,
        );
        final backupArtifact = (await fullDiskService.createBackup(actor: actor)
                as PosSuccess<BackupArtifact>)
            .data;

        await (db.update(db.shops)..where((t) => t.id.equals(snap.shopId)))
            .write(const ShopsCompanion(name: Value('LIVE SHOP UNTOUCHED')));

        final fullDiskRestore = await fullDiskService.restoreBackup(
          actor: actor,
          bytes: backupArtifact.bytes,
          expectedFingerprint: backupArtifact.preview.sha256Fingerprint,
          createSafetyBackup: true,
        );
        expect(fullDiskRestore, isA<PosError<RestoreResult>>());
        expect(
          (fullDiskRestore as PosError<RestoreResult>).code,
          BackupErrorCode.storageError.name,
        );
        // Live DB must remain 100% untouched!
        expect((await db.getPrimaryShop())!.name, 'LIVE SHOP UNTOUCHED');

        // 4. TOCTOU fingerprint mismatch aborts restore safely
        final mismatchRes = await fullDiskService.restoreBackup(
          actor: actor,
          bytes: backupArtifact.bytes,
          expectedFingerprint: '0' * 64,
          createSafetyBackup: false,
        );
        expect(mismatchRes, isA<PosError<RestoreResult>>());
        expect(
          (mismatchRes as PosError<RestoreResult>).code,
          BackupErrorCode.fingerprintMismatch.name,
        );
        expect((await db.getPrimaryShop())!.name, 'LIVE SHOP UNTOUCHED');

        // 5. Corrupted/truncated/unsupported payloads via controller all preserve live DB
        for (final badBytes in <Uint8List>[
          Uint8List.fromList(utf8.encode('not-json')),
          Uint8List.sublistView(
            backupArtifact.bytes,
            0,
            backupArtifact.bytes.length ~/ 2,
          ),
          Uint8List.fromList(
            utf8.encode(
              jsonEncode(
                Map<String, dynamic>.from(
                  jsonDecode(utf8.decode(backupArtifact.bytes))
                      as Map<String, dynamic>,
                )..['backupVersion'] = 99,
              ),
            ),
          ),
        ]) {
          gateway.nextPick = (fileName: 'bad.essybackup', bytes: badBytes);
          await controller.pickAndInspectBackup();
          final s = container.read(backupRestoreControllerProvider);
          expect(s.inspectedPreview, isNull);
          expect(s.errorMessage, isNotNull);
        }
        expect((await db.getPrimaryShop())!.name, 'LIVE SHOP UNTOUCHED');
      },
    );
  });
}
