import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:essy_pos_flutter/core/database/database_initializer.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/backup/data/backup_crypto.dart';
import 'package:essy_pos_flutter/features/backup/data/local_backup_service.dart';
import 'package:essy_pos_flutter/features/backup/domain/backup_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _FixedClock extends SystemTimeProvider {
  _FixedClock(this._epochMs);
  final int _epochMs;

  @override
  int nowEpochMs() => _epochMs;
}

void main() {
  group('Phase 4.1 Backup Cryptography Hardening (AES-256-GCM + AAD + KDF)',
      () {
    late EssyPosDatabase db;
    late _FixedClock clock;
    late ShopFoundationSnapshot shop;
    late BackupActorContext ownerActor;
    late Directory tempDir;
    late LocalBackupService service;

    setUp(() async {
      db = EssyPosDatabase.inMemory();
      clock = _FixedClock(1766985600000);
      tempDir = await Directory.systemTemp.createTemp('essy_crypto_hardening_');
      await DatabaseInitializer(database: db, timeProvider: clock)
          .ensureInitialized();
      shop = (await db.loadFoundationSnapshot())!;
      ownerActor = BackupActorContext(
        shopId: shop.shopId,
        userId: shop.activeUserId,
        deviceId: shop.deviceId,
      );
      // Use 10,000 iterations for fast unit tests; production default (600,000)
      // is explicitly verified in Test #1 below.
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

    test(
      '1-2. Default production KDF is OWASP 600,000 PBKDF2-HMAC-SHA256 + AES-256-GCM and decrypts cleanly',
      () async {
        expect(BackupCrypto.defaultPbkdf2Iterations, 600000);
        expect(BackupCrypto.v2CipherName, 'AES-256-GCM');
        expect(BackupCrypto.v2KdfName, 'PBKDF2-HMAC-SHA256');

        final prodService = LocalBackupService(
          database: db,
          timeProvider: clock,
          safetyBackupDirectoryResolver: () async => tempDir,
        );
        const testPass = 'Kade#StrongPass2026!';
        final createRes = await prodService.createBackup(
          actor: ownerActor,
          passphrase: testPass,
        );
        expect(createRes, isA<PosSuccess<BackupArtifact>>());
        final artifact = (createRes as PosSuccess<BackupArtifact>).data;
        expect(artifact.preview.backupVersion, 2);
        expect(artifact.preview.encrypted, isTrue);
        expect(artifact.preview.cipherName, 'AES-256-GCM');
        expect(artifact.preview.kdfName, 'PBKDF2-HMAC-SHA256');
        expect(artifact.preview.kdfIterations, 600000);

        // Correct password decrypts and verifies
        final okInspect = await prodService.inspectBackup(
          actor: ownerActor,
          bytes: artifact.bytes,
          passphrase: testPass,
        );
        expect(okInspect, isA<PosSuccess<BackupPreview>>());
        final preview = (okInspect as PosSuccess<BackupPreview>).data;
        expect(preview.shopId, shop.shopId);
        expect(preview.isLegacyFormat, isFalse);

        // Passphrase never appears in serialized backup bytes or preview
        final rawText = utf8.decode(artifact.bytes);
        expect(rawText.contains(testPass), isFalse);
      },
    );

    test(
      '3-6. Rejects wrong password, modified ciphertext, modified GCM tag, and modified AAD metadata',
      () async {
        const pass = 'SuperSecretKadePass99';
        final artifact = (await service.createBackup(
          actor: ownerActor,
          passphrase: pass,
        ) as PosSuccess<BackupArtifact>)
            .data;
        final baseMap =
            jsonDecode(utf8.decode(artifact.bytes)) as Map<String, dynamic>;

        // 3. Wrong password rejected & never leaks password in error message
        final wrongPassRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: artifact.bytes,
          passphrase: 'WrongPassword123',
        );
        expect(wrongPassRes, isA<PosError<BackupPreview>>());
        final wrongErr = wrongPassRes as PosError<BackupPreview>;
        expect(wrongErr.code, BackupErrorCode.invalidPassword.name);
        expect(wrongErr.message.contains('WrongPassword123'), isFalse);
        expect(wrongErr.message.contains(pass), isFalse);

        // 4. Modified ciphertext (1-bit flip) rejected
        final modCtMap =
            jsonDecode(jsonEncode(baseMap)) as Map<String, dynamic>;
        final encCt = modCtMap['encryption'] as Map<String, dynamic>;
        final ctBytes = base64.decode(encCt['ciphertext'] as String);
        ctBytes[0] ^= 0x01;
        encCt['ciphertext'] = base64.encode(ctBytes);
        final modCtRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: Uint8List.fromList(utf8.encode(jsonEncode(modCtMap))),
          passphrase: pass,
        );
        expect(modCtRes, isA<PosError<BackupPreview>>());
        expect(
          (modCtRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidPassword.name,
        );

        // 5. Modified authentication tag (1-bit flip) rejected
        final modTagMap =
            jsonDecode(jsonEncode(baseMap)) as Map<String, dynamic>;
        final encTag = modTagMap['encryption'] as Map<String, dynamic>;
        final tagBytes = base64Url.decode(encTag['tag'] as String);
        tagBytes[0] ^= 0x80;
        encTag['tag'] = base64Url.encode(tagBytes);
        final modTagRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: Uint8List.fromList(utf8.encode(jsonEncode(modTagMap))),
          passphrase: pass,
        );
        expect(modTagRes, isA<PosError<BackupPreview>>());
        expect(
          (modTagRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidPassword.name,
        );

        // 6. Modified authenticated metadata (shopName in AAD) rejected
        final modAadMap =
            jsonDecode(jsonEncode(baseMap)) as Map<String, dynamic>;
        modAadMap['shopName'] = 'Attacker Spoofed Shop';
        final modAadRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: Uint8List.fromList(utf8.encode(jsonEncode(modAadMap))),
          passphrase: pass,
        );
        expect(modAadRes, isA<PosError<BackupPreview>>());
        expect(
          (modAadRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidPassword.name,
        );
      },
    );

    test(
      '7-12. Rejects invalid nonce, invalid salt, truncated backup, invalid envelope, unsupported algorithm, and unsupported version',
      () async {
        const pass = 'KadeTestPass42';
        final artifact = (await service.createBackup(
          actor: ownerActor,
          passphrase: pass,
        ) as PosSuccess<BackupArtifact>)
            .data;
        final baseMap =
            jsonDecode(utf8.decode(artifact.bytes)) as Map<String, dynamic>;

        // 7. Invalid nonce length (4 bytes instead of 12)
        final badNonce =
            jsonDecode(jsonEncode(baseMap)) as Map<String, dynamic>;
        (badNonce['encryption'] as Map<String, dynamic>)['nonce'] =
            base64Url.encode(Uint8List(4));
        final nonceRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: Uint8List.fromList(utf8.encode(jsonEncode(badNonce))),
          passphrase: pass,
        );
        expect(nonceRes, isA<PosError<BackupPreview>>());
        expect(
          (nonceRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidFormat.name,
        );

        // 8. Invalid salt length (5 bytes instead of 16)
        final badSalt = jsonDecode(jsonEncode(baseMap)) as Map<String, dynamic>;
        (badSalt['encryption'] as Map<String, dynamic>)['salt'] =
            base64Url.encode(Uint8List(5));
        final saltRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: Uint8List.fromList(utf8.encode(jsonEncode(badSalt))),
          passphrase: pass,
        );
        expect(saltRes, isA<PosError<BackupPreview>>());
        expect(
          (saltRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidFormat.name,
        );

        // 9. Truncated backup bytes
        final truncated = Uint8List.sublistView(
          artifact.bytes,
          0,
          artifact.bytes.length ~/ 2,
        );
        final truncRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: truncated,
          passphrase: pass,
        );
        expect(truncRes, isA<PosError<BackupPreview>>());
        expect(
          (truncRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidFormat.name,
        );

        // 10. Invalid envelope (missing format)
        final badEnv =
            Uint8List.fromList(utf8.encode(jsonEncode({'foo': 'bar'})));
        final envRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: badEnv,
          passphrase: pass,
        );
        expect(envRes, isA<PosError<BackupPreview>>());
        expect(
          (envRes as PosError<BackupPreview>).code,
          BackupErrorCode.invalidFormat.name,
        );

        // 11. Unsupported algorithm
        final badAlgo = jsonDecode(jsonEncode(baseMap)) as Map<String, dynamic>;
        (badAlgo['encryption'] as Map<String, dynamic>)['cipher'] = 'RC4-MD5';
        final algoRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: Uint8List.fromList(utf8.encode(jsonEncode(badAlgo))),
          passphrase: pass,
        );
        expect(algoRes, isA<PosError<BackupPreview>>());
        expect(
          (algoRes as PosError<BackupPreview>).code,
          BackupErrorCode.unsupportedAlgorithm.name,
        );

        // 12. Unsupported backup version (v99)
        final badVer = jsonDecode(jsonEncode(baseMap)) as Map<String, dynamic>;
        badVer['backupVersion'] = 99;
        final verRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: Uint8List.fromList(utf8.encode(jsonEncode(badVer))),
          passphrase: pass,
        );
        expect(verRes, isA<PosError<BackupPreview>>());
        expect(
          (verRes as PosError<BackupPreview>).code,
          BackupErrorCode.unsupportedVersion.name,
        );
      },
    );

    test(
      '13. Backward compatibility: reads golden physically verified v1 backup without modifying it',
      () async {
        const goldenPath =
            '/home/shasidu-malshan/.gemini/antigravity/brain/bdcf51e4-b89c-4f6e-8060-35b81a870b22/scratch/galaxy_a32_live_backup.essybackup';
        final goldenFile = File(goldenPath);
        if (!await goldenFile.exists()) {
          return; // Skip only in CI environments without local scratch fixture
        }
        final goldenBytes = await goldenFile.readAsBytes();
        final beforeHash = BackupCrypto.sha256Hex(goldenBytes);

        final inspectRes = await service.inspectBackup(
          actor: ownerActor,
          bytes: goldenBytes,
        );
        expect(inspectRes, isA<PosSuccess<BackupPreview>>());
        final preview = (inspectRes as PosSuccess<BackupPreview>).data;
        expect(preview.backupVersion, 1);
        expect(preview.isLegacyFormat, isTrue);
        expect(preview.shopName, 'Supiri Kade');
        expect(preview.recordCount, 265);

        // Isolated restore of golden v1 backup succeeds cleanly
        final isoDb = EssyPosDatabase.inMemory();
        addTearDown(isoDb.close);
        await isoDb.getPrimaryShop();
        final isoRes = await service.restoreIntoIsolatedDatabase(
          targetDatabase: isoDb,
          bytes: goldenBytes,
        );
        expect(isoRes, isA<PosSuccess<RestoreResult>>());

        // Golden file on disk was never modified
        expect(
            BackupCrypto.sha256Hex(await goldenFile.readAsBytes()), beforeHash);
      },
    );

    test(
      '14-18. Unique salts & nonces, live DB preserved on failed decryption, FK integrity, and .tmp cleanup on failure',
      () async {
        const pass = 'UniqueSaltNoncePass!';
        final a1 = (await service.createBackup(
          actor: ownerActor,
          passphrase: pass,
        ) as PosSuccess<BackupArtifact>)
            .data;
        final a2 = (await service.createBackup(
          actor: ownerActor,
          passphrase: pass,
        ) as PosSuccess<BackupArtifact>)
            .data;

        final enc1 = (jsonDecode(utf8.decode(a1.bytes))
            as Map<String, dynamic>)['encryption'] as Map<String, dynamic>;
        final enc2 = (jsonDecode(utf8.decode(a2.bytes))
            as Map<String, dynamic>)['encryption'] as Map<String, dynamic>;

        // 14. Unique random salts and nonces across consecutive backups
        expect(enc1['salt'], isNot(equals(enc2['salt'])));
        expect(enc1['nonce'], isNot(equals(enc2['nonce'])));
        expect(enc1['ciphertext'], isNot(equals(enc2['ciphertext'])));

        // 15. Failed decryption never modifies live DB
        final countBefore = (await db.select(db.products).get()).length;
        final failRestore = await service.restoreBackup(
          actor: ownerActor,
          bytes: a1.bytes,
          expectedFingerprint: a1.preview.sha256Fingerprint,
          passphrase: 'WrongPasswordForRestore',
          createSafetyBackup: false,
        );
        expect(failRestore, isA<PosError<RestoreResult>>());
        expect((await db.select(db.products).get()).length, countBefore);
        expect(
          (failRestore as PosError<RestoreResult>)
              .message
              .contains('WrongPasswordForRestore'),
          isFalse,
        );

        // 16. Successful encrypted v2 restore preserves FK integrity
        final okRestore = await service.restoreBackup(
          actor: ownerActor,
          bytes: a1.bytes,
          expectedFingerprint: a1.preview.sha256Fingerprint,
          passphrase: pass,
          createSafetyBackup: false,
        );
        expect(okRestore, isA<PosSuccess<RestoreResult>>());
        final fk = await db.customSelect('PRAGMA foreign_key_check').get();
        expect(fk, isEmpty);

        // 17. Temporary .tmp file is cleaned up on write failure
        final dirAsTarget = Directory(p.join(tempDir.path, 'existing_dir'));
        await dirAsTarget.create();
        final writeErr = await service.writeBackupAtomically(
          artifact: a1,
          targetFile: File(dirAsTarget.path),
        );
        expect(writeErr, isA<PosError<BackupArtifact>>());
        expect(await File('${dirAsTarget.path}.tmp').exists(), isFalse);
      },
    );
  });
}
