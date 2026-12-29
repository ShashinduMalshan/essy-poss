import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:essy_pos_flutter/core/errors/pos_result.dart';
import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';
import 'package:essy_pos_flutter/features/authentication/domain/auth_models.dart';
import 'package:essy_pos_flutter/features/backup/data/backup_crypto.dart';
import 'package:essy_pos_flutter/features/backup/domain/backup_models.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Offline-first Local Backup & Restore service for Essy POS.
///
/// Guarantees:
/// - OWNER-only RBAC verification against live `shop_members`.
/// - Pre-flight SQLite `PRAGMA integrity_check` and `PRAGMA foreign_key_check`.
/// - Consistent single-transaction snapshot of all 16 business & recovery tables
///   (intentionally omitting transient `cart_draft_items` and `auth_sessions`).
/// - SHA-256 payload integrity and optional PBKDF2 + Encrypt-then-MAC encryption.
/// - Atomic `.tmp` -> verify -> rename file writes.
/// - Full staging-database restore validation + pre-restore safety backup before
///   performing an atomic serialized live database replacement.
class LocalBackupService {
  LocalBackupService({
    required EssyPosDatabase database,
    required TimeProvider timeProvider,
    Future<Directory> Function()? safetyBackupDirectoryResolver,
    int? kdfIterationsOverride,
  })  : _db = database,
        _timeProvider = timeProvider,
        _safetyDirResolver =
            safetyBackupDirectoryResolver ?? getApplicationSupportDirectory,
        _kdfIterations =
            kdfIterationsOverride ?? BackupCrypto.defaultPbkdf2Iterations;

  static const String formatName = 'essy_pos_backup';
  static const int minSupportedBackupVersion = 1;
  static const int currentBackupVersion = 2;
  static const int maxSupportedSchemaVersion = 8;
  static const String appVersion = '1.0.0+1';
  static const int maxBackupBytes = 50 * 1024 * 1024; // 50 MB hard cap

  /// Strict topological parent-before-child table order for all 16 persisted
  /// business & recovery tables.
  ///
  /// Intentionally omitted per `docs/PHASE_4_BACKUP_RESTORE_DESIGN.md`:
  /// - `cart_draft_items` (transient counter drafts)
  /// - `auth_sessions` (ephemeral local auth tokens)
  static const List<String> backupTables = <String>[
    'shops',
    'users',
    'shop_members',
    'devices',
    'categories',
    'products',
    'customers',
    'sales',
    'sale_items',
    'sale_refunds',
    'sale_refund_items',
    'payments',
    'stock_movements',
    'sync_events',
    'device_sync_cursors',
    'checkout_sessions',
  ];

  /// All live tables cleared in reverse FK order during atomic replacement.
  static const List<String> _clearOrderTables = <String>[
    'auth_sessions',
    'cart_draft_items',
    'checkout_sessions',
    'device_sync_cursors',
    'sync_events',
    'stock_movements',
    'payments',
    'sale_refund_items',
    'sale_refunds',
    'sale_items',
    'sales',
    'customers',
    'products',
    'categories',
    'devices',
    'shop_members',
    'users',
    'shops',
  ];

  final EssyPosDatabase _db;
  final TimeProvider _timeProvider;
  final Future<Directory> Function() _safetyDirResolver;
  final int _kdfIterations;

  Future<void> _opLock = Future<void>.value();

  Future<T> _serialized<T>(Future<T> Function() action) {
    final prev = _opLock;
    final completer = Completer<void>();
    _opLock = prev.whenComplete(() => completer.future);
    return prev.then((_) async {
      try {
        return await action();
      } finally {
        completer.complete();
      }
    });
  }

  /// Creates a consistent, integrity-verified backup artifact of the current DB.
  Future<PosResult<BackupArtifact>> createBackup({
    required BackupActorContext actor,
    String? passphrase,
    bool allowEmptyDatabase = false,
  }) {
    return _serialized(() async {
      final sw = Stopwatch()..start();
      try {
        if (!allowEmptyDatabase) {
          final authError = await _verifyOwnerActor(_db, actor);
          if (authError != null) {
            return authError;
          }
        }

        // Pre-flight SQLite health & FK integrity verification
        final integrityError = await _verifyDatabaseHealth(_db);
        if (integrityError != null) {
          return PosError<BackupArtifact>(
            integrityError,
            code: BackupErrorCode.databaseCorrupted.name,
          );
        }

        final nowMs = _timeProvider.nowEpochMs();
        final colomboIso = _timeProvider.formatDateTime(nowMs);
        final schemaVersion = await _readUserVersion(_db);

        // Read all 16 tables inside one consistent SQLite transaction
        final snapshot = await _db.transaction(() => _readAllTables(_db));
        final tableCounts = <String, int>{
          for (final t in snapshot) t.name: t.rows.length,
        };
        final totalRecords = tableCounts.values.fold<int>(0, (a, b) => a + b);

        final shopInfo = _extractPrimaryShop(snapshot);
        final payloadMap = <String, Object>{
          'tables': snapshot.map((t) => t.toJson()).toList(growable: false),
        };
        final canonicalPayloadBytes =
            Uint8List.fromList(utf8.encode(jsonEncode(payloadMap)));
        final payloadSha256 = BackupCrypto.sha256Hex(canonicalPayloadBytes);

        final trimmedPass = passphrase?.trim();
        final isEncrypted = trimmedPass != null && trimmedPass.isNotEmpty;

        final envelope = <String, Object>{
          'format': formatName,
          'backupVersion': currentBackupVersion,
          'schemaVersion': schemaVersion,
          'appVersion': appVersion,
          'createdAtEpochMs': nowMs,
          'createdAtColombo': colomboIso,
          'shopId': shopInfo.shopId,
          'shopName': shopInfo.shopName,
          'recordCount': totalRecords,
          'tableCounts': tableCounts,
          'encrypted': isEncrypted,
          'sha256': payloadSha256,
        };

        String? cipherName;
        String? kdfName;
        int? kdfIterations;
        if (isEncrypted) {
          final encryptedBlob = await BackupCrypto.encryptV2(
            plaintext: canonicalPayloadBytes,
            passphrase: trimmedPass,
            iterations: _kdfIterations,
            aadBuilder: (saltB64, nonceB64) => BackupCrypto.buildCanonicalAad(
              format: formatName,
              backupVersion: currentBackupVersion,
              schemaVersion: schemaVersion,
              appVersion: appVersion,
              createdAtEpochMs: nowMs,
              shopId: shopInfo.shopId,
              shopName: shopInfo.shopName,
              recordCount: totalRecords,
              encrypted: true,
              cipher: BackupCrypto.v2CipherName,
              kdf: BackupCrypto.v2KdfName,
              iterations: _kdfIterations,
              saltBase64Url: saltB64,
              nonceBase64Url: nonceB64,
            ),
          );
          envelope['encryption'] = encryptedBlob.toJson();
          cipherName = encryptedBlob.cipher;
          kdfName = encryptedBlob.kdf;
          kdfIterations = encryptedBlob.iterations;
        } else {
          envelope['payload'] = payloadMap;
        }

        final bytes = Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
        if (bytes.length > maxBackupBytes) {
          return PosError<BackupArtifact>(
            'Backup exceeds maximum supported size (50 MB).',
            code: BackupErrorCode.fileTooLarge.name,
          );
        }

        final fileFingerprint = BackupCrypto.sha256Hex(bytes);
        final safeShopSlug = shopInfo.shopName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
            .replaceAll(RegExp(r'^_+|_+$'), '');
        final wall = _timeProvider.toColomboWallDateTime(nowMs);
        final dateSlug =
            '${wall.year}${wall.month.toString().padLeft(2, '0')}${wall.day.toString().padLeft(2, '0')}';
        final fileName =
            'essy_pos_${safeShopSlug.isEmpty ? 'shop' : safeShopSlug}_$dateSlug.essybackup';

        final preview = BackupPreview(
          shopId: shopInfo.shopId,
          shopName: shopInfo.shopName,
          createdAtEpochMs: nowMs,
          createdAtColombo: colomboIso,
          backupVersion: currentBackupVersion,
          schemaVersion: schemaVersion,
          appVersion: appVersion,
          recordCount: totalRecords,
          tableCounts: Map<String, int>.unmodifiable(tableCounts),
          encrypted: isEncrypted,
          sha256Fingerprint: fileFingerprint,
          byteSize: bytes.length,
          cipherName: cipherName,
          kdfName: kdfName,
          kdfIterations: kdfIterations,
        );

        sw.stop();
        return PosSuccess<BackupArtifact>(
          BackupArtifact(
            bytes: bytes,
            suggestedFileName: fileName,
            preview: preview,
            durationMs: sw.elapsedMilliseconds,
          ),
        );
      } on Object {
        return PosError<BackupArtifact>(
          'Failed to create backup safely.',
          code: BackupErrorCode.storageError.name,
        );
      }
    });
  }

  /// Writes [artifact] atomically via `<target>.tmp` + flush + SHA-256 read-back
  /// verification + atomic rename so interrupted writes never leave a valid file.
  Future<PosResult<BackupArtifact>> writeBackupAtomically({
    required BackupArtifact artifact,
    required File targetFile,
  }) async {
    final tmpFile = File('${targetFile.path}.tmp');
    try {
      await targetFile.parent.create(recursive: true);
      final raf = await tmpFile.open(mode: FileMode.write);
      try {
        await raf.writeFrom(artifact.bytes);
        await raf.flush();
      } finally {
        await raf.close();
      }

      // Verify written bytes match SHA-256 before atomic rename
      final readBack = await tmpFile.readAsBytes();
      final actualHash = BackupCrypto.sha256Hex(readBack);
      if (!BackupCrypto.constantTimeEquals(
        actualHash,
        artifact.preview.sha256Fingerprint,
      )) {
        await _safeDelete(tmpFile);
        return PosError<BackupArtifact>(
          'Backup write verification failed. Check available storage space.',
          code: BackupErrorCode.checksumMismatch.name,
        );
      }

      await tmpFile.rename(targetFile.path);
      return PosSuccess<BackupArtifact>(
        artifact.copyWith(savedPath: targetFile.path),
      );
    } on Object {
      await _safeDelete(tmpFile);
      return PosError<BackupArtifact>(
        'Could not save backup file. Check storage permissions and available space.',
        code: BackupErrorCode.storageError.name,
      );
    }
  }

  /// Read-only inspection and cryptographic validation of a selected backup file.
  Future<PosResult<BackupPreview>> inspectBackup({
    required BackupActorContext actor,
    required Uint8List bytes,
    String? passphrase,
  }) async {
    final authError = await _verifyOwnerActor(_db, actor);
    if (authError != null) {
      return PosError<BackupPreview>(authError.message, code: authError.code);
    }
    final decoded = await _decodeAndValidateEnvelope(
      bytes: bytes,
      passphrase: passphrase,
      liveDb: _db,
    );
    return switch (decoded) {
      PosSuccess<_ValidatedBackup>(data: final data) =>
        PosSuccess<BackupPreview>(data.preview),
      PosError<_ValidatedBackup>(message: final m, code: final c) =>
        PosError<BackupPreview>(m, code: c),
    };
  }

  /// Performs a safe, staging-validated, atomic database restoration.
  ///
  /// 1. Verifies OWNER permission.
  /// 2. Re-verifies TOCTOU file fingerprint matches confirmed preview.
  /// 3. Validates format, schema version, SHA-256 / MAC, and decrypts if needed.
  /// 4. Restores into an isolated temporary staging SQLite DB and runs
  ///    `PRAGMA integrity_check` + `PRAGMA foreign_key_check`.
  /// 5. Creates a pre-restore safety backup of the live DB on disk.
  /// 6. Replaces live tables inside one atomic SQLite transaction (rolls back
  ///    completely if any error occurs).
  Future<PosResult<RestoreResult>> restoreBackup({
    required BackupActorContext actor,
    required Uint8List bytes,
    required String expectedFingerprint,
    String? passphrase,
    bool createSafetyBackup = true,
  }) {
    return _serialized(() async {
      final sw = Stopwatch()..start();
      final authError = await _verifyOwnerActor(_db, actor);
      if (authError != null) {
        return PosError<RestoreResult>(authError.message, code: authError.code);
      }

      final actualFingerprint = BackupCrypto.sha256Hex(bytes);
      if (!BackupCrypto.constantTimeEquals(
        expectedFingerprint,
        actualFingerprint,
      )) {
        return PosError<RestoreResult>(
          'The selected backup file changed after confirmation. Please select it again.',
          code: BackupErrorCode.fingerprintMismatch.name,
        );
      }

      final decoded = await _decodeAndValidateEnvelope(
        bytes: bytes,
        passphrase: passphrase,
        liveDb: _db,
      );
      if (decoded
          case PosError<_ValidatedBackup>(message: final m, code: final c)) {
        return PosError<RestoreResult>(m, code: c);
      }
      final validated = (decoded as PosSuccess<_ValidatedBackup>).data;

      // Step 4: Validate completely inside an isolated staging SQLite database
      final stagingError = await _validateInStagingDatabase(validated);
      if (stagingError != null) {
        return stagingError;
      }

      // Step 5: Create safety backup of current live DB before touching live data.
      // REC-01: Never proceed with live replacement if safety backup fails (e.g. full storage).
      String? safetyPath;
      if (createSafetyBackup) {
        final safetyRes = await _writePreRestoreSafetyBackup(actor);
        switch (safetyRes) {
          case PosSuccess<String>(data: final path):
            safetyPath = path;
          case PosError<String>(message: final m, code: final c):
            return PosError<RestoreResult>(
              'Could not create pre-restore safety backup. Your existing shop data was not modified. ($m)',
              code: c ?? BackupErrorCode.storageError.name,
            );
        }
      }

      // Step 6: Atomic replacement inside a single SQLite transaction
      try {
        await _applyTablesAtomically(_db, validated.tables);
      } on Object {
        return PosError<RestoreResult>(
          'Restore failed safely; your existing shop database was preserved.',
          code: BackupErrorCode.foreignKeyViolation.name,
        );
      }

      sw.stop();
      return PosSuccess<RestoreResult>(
        RestoreResult(
          preview: validated.preview,
          restoredAtEpochMs: _timeProvider.nowEpochMs(),
          durationMs: sw.elapsedMilliseconds,
          safetyBackupPath: safetyPath,
        ),
      );
    });
  }

  /// Restores [bytes] into an isolated [targetDatabase] (used for Phase 4E/4F
  /// isolated verification without modifying the live operational database).
  Future<PosResult<RestoreResult>> restoreIntoIsolatedDatabase({
    required EssyPosDatabase targetDatabase,
    required Uint8List bytes,
    String? passphrase,
  }) async {
    final sw = Stopwatch()..start();
    final decoded = await _decodeAndValidateEnvelope(
      bytes: bytes,
      passphrase: passphrase,
      liveDb: targetDatabase,
    );
    if (decoded
        case PosError<_ValidatedBackup>(message: final m, code: final c)) {
      return PosError<RestoreResult>(m, code: c);
    }
    final validated = (decoded as PosSuccess<_ValidatedBackup>).data;

    final stagingError = await _validateInStagingDatabase(validated);
    if (stagingError != null) {
      return stagingError;
    }

    try {
      await _applyTablesAtomically(targetDatabase, validated.tables);
    } on Object catch (e) {
      return PosError<RestoreResult>(
        'Isolated restore failed: $e',
        code: BackupErrorCode.foreignKeyViolation.name,
      );
    }

    sw.stop();
    return PosSuccess<RestoreResult>(
      RestoreResult(
        preview: validated.preview,
        restoredAtEpochMs: _timeProvider.nowEpochMs(),
        durationMs: sw.elapsedMilliseconds,
      ),
    );
  }

  Future<PosError<BackupArtifact>?> _verifyOwnerActor(
    EssyPosDatabase db,
    BackupActorContext actor,
  ) async {
    if (actor.shopId.trim().isEmpty ||
        actor.userId.trim().isEmpty ||
        actor.deviceId.trim().isEmpty) {
      return PosError<BackupArtifact>(
        'Authenticated owner session is required.',
        code: BackupErrorCode.unauthorized.name,
      );
    }

    final rows = await db.customSelect(
      '''
      SELECT m.role, m.is_active AS member_active, u.is_active AS user_active
      FROM shop_members m
      INNER JOIN users u ON u.id = m.user_id
      INNER JOIN devices d ON d.shop_id = m.shop_id AND d.id = ?3
      WHERE m.shop_id = ?1 AND m.user_id = ?2
      LIMIT 1
      ''',
      variables: [
        Variable.withString(actor.shopId),
        Variable.withString(actor.userId),
        Variable.withString(actor.deviceId),
      ],
    ).get();

    if (rows.isEmpty) {
      return PosError<BackupArtifact>(
        'Only an active shop owner can manage backups.',
        code: BackupErrorCode.unauthorized.name,
      );
    }

    final row = rows.first;
    final role = UserRole.fromWire(row.read<String>('role'));
    final memberActive = row.read<bool>('member_active');
    final userActive = row.read<bool>('user_active');
    if (!memberActive ||
        !userActive ||
        !RolePermissionPolicy.allows(
          role,
          PosPermission.manageShopSettings,
        )) {
      return PosError<BackupArtifact>(
        'Only the shop owner is permitted to create or restore backups.',
        code: BackupErrorCode.unauthorized.name,
      );
    }
    return null;
  }

  Future<String?> _verifyDatabaseHealth(EssyPosDatabase db) async {
    final integrityRows = await db.customSelect('PRAGMA integrity_check').get();
    final ok = integrityRows.length == 1 &&
        integrityRows.first.data.values.first?.toString().toLowerCase() == 'ok';
    if (!ok) {
      return 'Database integrity check failed. Backup aborted to prevent exporting corrupted data.';
    }
    final fkRows = await db.customSelect('PRAGMA foreign_key_check').get();
    if (fkRows.isNotEmpty) {
      return 'Database foreign-key check detected ${fkRows.length} violation(s).';
    }
    return null;
  }

  Future<int> _readUserVersion(EssyPosDatabase db) async {
    final row = await db.customSelect('PRAGMA user_version').getSingle();
    return (row.data.values.first as int?) ?? maxSupportedSchemaVersion;
  }

  Future<List<_BackupTableData>> _readAllTables(EssyPosDatabase db) async {
    final presentRows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    final presentNames = presentRows.map((r) => r.read<String>('name')).toSet();

    final result = <_BackupTableData>[];
    for (final tableName in backupTables) {
      if (!presentNames.contains(tableName)) {
        continue;
      }
      final colRows =
          await db.customSelect('PRAGMA table_info("$tableName")').get();
      final columns =
          colRows.map((r) => r.read<String>('name')).toList(growable: false);
      final dataRows =
          await db.customSelect('SELECT * FROM "$tableName"').get();
      final encodedRows = <List<Map<String, Object?>>>[];
      for (final row in dataRows) {
        final cells = <Map<String, Object?>>[];
        for (final col in columns) {
          cells.add(_encodeCell(row.data[col]));
        }
        encodedRows.add(cells);
      }
      result.add(
        _BackupTableData(
          name: tableName,
          columns: columns,
          rows: encodedRows,
        ),
      );
    }
    return result;
  }

  static Map<String, Object?> _encodeCell(Object? value) {
    if (value == null) {
      return const <String, Object?>{'t': 'n'};
    }
    if (value is bool) {
      return <String, Object?>{'t': 'i', 'v': value ? 1 : 0};
    }
    if (value is int) {
      return <String, Object?>{'t': 'i', 'v': value};
    }
    if (value is double) {
      return <String, Object?>{'t': 'r', 'v': value};
    }
    if (value is String) {
      return <String, Object?>{'t': 's', 'v': value};
    }
    if (value is Uint8List) {
      return <String, Object?>{'t': 'b', 'v': base64.encode(value)};
    }
    if (value is List<int>) {
      return <String, Object?>{'t': 'b', 'v': base64.encode(value)};
    }
    return <String, Object?>{'t': 's', 'v': value.toString()};
  }

  static Object? _decodeCell(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Malformed cell object');
    }
    final type = raw['t'];
    switch (type) {
      case 'n':
        return null;
      case 'i':
        final v = raw['v'];
        if (v is int) return v;
        throw const FormatException('Expected integer cell');
      case 'r':
        final v = raw['v'];
        if (v is num) return v.toDouble();
        throw const FormatException('Expected real cell');
      case 's':
        final v = raw['v'];
        if (v is String) return v;
        throw const FormatException('Expected text cell');
      case 'b':
        final v = raw['v'];
        if (v is String) return Uint8List.fromList(base64.decode(v));
        throw const FormatException('Expected base64 blob cell');
      default:
        throw FormatException('Unknown cell type: $type');
    }
  }

  static ({String shopId, String shopName}) _extractPrimaryShop(
    List<_BackupTableData> tables,
  ) {
    for (final t in tables) {
      if (t.name == 'shops' && t.rows.isNotEmpty) {
        final idIdx = t.columns.indexOf('id');
        final nameIdx = t.columns.indexOf('name');
        final row = t.rows.first;
        final id = idIdx >= 0 ? (row[idIdx]['v'] as String? ?? '') : '';
        final name = nameIdx >= 0 ? (row[nameIdx]['v'] as String? ?? '') : '';
        return (
          shopId: id,
          shopName: name.isEmpty ? 'Essy POS Shop' : name,
        );
      }
    }
    return (shopId: '', shopName: 'Empty Database');
  }

  Future<PosResult<_ValidatedBackup>> _decodeAndValidateEnvelope({
    required Uint8List bytes,
    required EssyPosDatabase liveDb,
    String? passphrase,
  }) async {
    if (bytes.isEmpty || bytes.length > maxBackupBytes) {
      return PosError<_ValidatedBackup>(
        'The backup file is empty or exceeds the 50 MB size limit.',
        code: BackupErrorCode.fileTooLarge.name,
      );
    }

    final Map<String, dynamic> root;
    try {
      final parsed = jsonDecode(utf8.decode(bytes));
      if (parsed is! Map<String, dynamic>) {
        return PosError<_ValidatedBackup>(
          'Invalid backup file format.',
          code: BackupErrorCode.invalidFormat.name,
        );
      }
      root = parsed;
    } on Object {
      return PosError<_ValidatedBackup>(
        'The selected file is not a valid Essy POS backup.',
        code: BackupErrorCode.invalidFormat.name,
      );
    }

    if (root['format'] != formatName) {
      return PosError<_ValidatedBackup>(
        'This file is not an Essy POS backup file.',
        code: BackupErrorCode.invalidFormat.name,
      );
    }

    final backupVersion = root['backupVersion'];
    if (backupVersion is! int ||
        backupVersion < minSupportedBackupVersion ||
        backupVersion > currentBackupVersion) {
      return PosError<_ValidatedBackup>(
        'Backup format version $backupVersion is not supported.',
        code: BackupErrorCode.unsupportedVersion.name,
      );
    }

    final schemaVersion = root['schemaVersion'];
    if (schemaVersion is! int ||
        schemaVersion < 1 ||
        schemaVersion > maxSupportedSchemaVersion) {
      return PosError<_ValidatedBackup>(
        'Backup database schema v$schemaVersion is not supported by this app version (max v$maxSupportedSchemaVersion).',
        code: BackupErrorCode.unsupportedSchemaVersion.name,
      );
    }

    final expectedSha = root['sha256'];
    final encrypted = root['encrypted'];
    final createdAtEpochMs = root['createdAtEpochMs'];
    final createdAtColombo = root['createdAtColombo'];
    final appVer = root['appVersion'];
    final headerShopId = root['shopId'];
    final headerShopName = root['shopName'];
    final headerRecordCount = root['recordCount'];
    if (expectedSha is! String ||
        encrypted is! bool ||
        createdAtEpochMs is! int ||
        createdAtColombo is! String ||
        appVer is! String) {
      return PosError<_ValidatedBackup>(
        'Backup metadata header is incomplete or corrupted.',
        code: BackupErrorCode.invalidFormat.name,
      );
    }

    final Uint8List payloadBytes;
    String? cipherName;
    String? kdfName;
    int? kdfIterations;
    if (encrypted) {
      final trimmedPass = passphrase?.trim() ?? '';
      if (backupVersion == 2) {
        if (headerShopId is! String ||
            headerShopName is! String ||
            headerRecordCount is! int) {
          return PosError<_ValidatedBackup>(
            'Encrypted backup header metadata is incomplete.',
            code: BackupErrorCode.invalidFormat.name,
          );
        }
        final BackupEncryptedBlobV2 blob;
        try {
          blob = BackupEncryptedBlobV2.parse(root['encryption']);
        } on BackupCryptoUnsupportedAlgorithmException catch (e) {
          return PosError<_ValidatedBackup>(
            e.message,
            code: BackupErrorCode.unsupportedAlgorithm.name,
          );
        } on BackupCryptoFormatException catch (e) {
          return PosError<_ValidatedBackup>(
            e.message,
            code: BackupErrorCode.invalidFormat.name,
          );
        }
        if (trimmedPass.isEmpty) {
          return PosError<_ValidatedBackup>(
            'This backup is encrypted. Enter the backup passphrase to continue.',
            code: BackupErrorCode.passwordRequired.name,
          );
        }
        final aad = BackupCrypto.buildCanonicalAad(
          format: formatName,
          backupVersion: backupVersion,
          schemaVersion: schemaVersion,
          appVersion: appVer,
          createdAtEpochMs: createdAtEpochMs,
          shopId: headerShopId,
          shopName: headerShopName,
          recordCount: headerRecordCount,
          encrypted: true,
          cipher: blob.cipher,
          kdf: blob.kdf,
          iterations: blob.iterations,
          saltBase64Url: blob.saltBase64Url,
          nonceBase64Url: blob.nonceBase64Url,
        );
        try {
          payloadBytes = await BackupCrypto.decryptV2(
            blob: blob,
            passphrase: trimmedPass,
            aad: aad,
          );
        } on BackupCryptoFormatException catch (e) {
          return PosError<_ValidatedBackup>(
            e.message,
            code: BackupErrorCode.invalidFormat.name,
          );
        } on BackupCryptoAuthException {
          return PosError<_ValidatedBackup>(
            'Incorrect backup passphrase or modified backup file.',
            code: BackupErrorCode.invalidPassword.name,
          );
        }
        cipherName = blob.cipher;
        kdfName = blob.kdf;
        kdfIterations = blob.iterations;
      } else {
        // Legacy backupVersion == 1 read-only compatibility path
        final LegacyBackupEncryptedBlobV1 legacyBlob;
        try {
          legacyBlob = LegacyBackupEncryptedBlobV1.parse(root['encryption']);
        } on BackupCryptoUnsupportedAlgorithmException catch (e) {
          return PosError<_ValidatedBackup>(
            e.message,
            code: BackupErrorCode.unsupportedAlgorithm.name,
          );
        } on BackupCryptoFormatException catch (e) {
          return PosError<_ValidatedBackup>(
            e.message,
            code: BackupErrorCode.invalidFormat.name,
          );
        }
        if (trimmedPass.isEmpty) {
          return PosError<_ValidatedBackup>(
            'This legacy backup is encrypted. Enter the backup passphrase to continue.',
            code: BackupErrorCode.passwordRequired.name,
          );
        }
        try {
          payloadBytes = await BackupCrypto.decryptLegacyV1Async(
            blob: legacyBlob,
            passphrase: trimmedPass,
          );
        } on BackupCryptoFormatException catch (e) {
          return PosError<_ValidatedBackup>(
            e.message,
            code: BackupErrorCode.invalidFormat.name,
          );
        } on BackupCryptoAuthException {
          return PosError<_ValidatedBackup>(
            'Incorrect backup passphrase or damaged legacy backup file.',
            code: BackupErrorCode.invalidPassword.name,
          );
        }
        cipherName = 'SHA256-CTR-HMAC-SHA256 (Legacy v1)';
        kdfName = 'PBKDF2-HMAC-SHA256';
        kdfIterations = legacyBlob.iterations;
      }
    } else {
      final rawPayload = root['payload'];
      if (rawPayload is! Map<String, dynamic>) {
        return PosError<_ValidatedBackup>(
          'Backup payload is missing or malformed.',
          code: BackupErrorCode.invalidFormat.name,
        );
      }
      payloadBytes = Uint8List.fromList(utf8.encode(jsonEncode(rawPayload)));
    }

    final actualSha = BackupCrypto.sha256Hex(payloadBytes);
    if (!BackupCrypto.constantTimeEquals(expectedSha, actualSha)) {
      return PosError<_ValidatedBackup>(
        'Backup checksum verification failed. The file may be incomplete or modified.',
        code: BackupErrorCode.checksumMismatch.name,
      );
    }

    final List<_BackupTableData> parsedTables;
    try {
      final payloadMap =
          jsonDecode(utf8.decode(payloadBytes)) as Map<String, dynamic>;
      final rawTables = payloadMap['tables'] as List<dynamic>;
      parsedTables = _parseTables(rawTables);
    } on Object catch (e) {
      return PosError<_ValidatedBackup>(
        'Backup table payload is invalid: $e',
        code: BackupErrorCode.invalidFormat.name,
      );
    }

    final tableCounts = <String, int>{
      for (final t in parsedTables) t.name: t.rows.length,
    };
    final totalRecords = tableCounts.values.fold<int>(0, (a, b) => a + b);
    final shopInfo = _extractPrimaryShop(parsedTables);

    String? liveShopId;
    try {
      final liveShop = await liveDb.getPrimaryShop();
      liveShopId = liveShop?.id;
    } on Object {
      liveShopId = null;
    }

    final preview = BackupPreview(
      shopId: shopInfo.shopId,
      shopName: shopInfo.shopName,
      createdAtEpochMs: createdAtEpochMs,
      createdAtColombo: createdAtColombo,
      backupVersion: backupVersion,
      schemaVersion: schemaVersion,
      appVersion: appVer,
      recordCount: totalRecords,
      tableCounts: Map<String, int>.unmodifiable(tableCounts),
      encrypted: encrypted,
      sha256Fingerprint: BackupCrypto.sha256Hex(bytes),
      byteSize: bytes.length,
      isCrossShopReplacement: liveShopId != null &&
          shopInfo.shopId.isNotEmpty &&
          liveShopId != shopInfo.shopId,
      isLegacyFormat: backupVersion == 1,
      cipherName: cipherName,
      kdfName: kdfName,
      kdfIterations: kdfIterations,
    );

    return PosSuccess<_ValidatedBackup>(
      _ValidatedBackup(tables: parsedTables, preview: preview),
    );
  }

  List<_BackupTableData> _parseTables(List<dynamic> rawTables) {
    final seen = <String>{};
    final byName = <String, _BackupTableData>{};
    for (final raw in rawTables) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Table entry must be an object');
      }
      final name = raw['name'];
      final cols = raw['columns'];
      final rows = raw['rows'];
      if (name is! String ||
          !backupTables.contains(name) ||
          seen.contains(name) ||
          cols is! List<dynamic> ||
          rows is! List<dynamic>) {
        throw FormatException('Unexpected or duplicate table: $name');
      }
      seen.add(name);
      final colNames = cols.cast<String>().toList(growable: false);
      final parsedRows = <List<Map<String, Object?>>>[];
      for (final r in rows) {
        if (r is! List<dynamic> || r.length != colNames.length) {
          throw FormatException('Row column count mismatch in $name');
        }
        final cells = <Map<String, Object?>>[];
        for (final cell in r) {
          _decodeCell(cell); // validate cell typing eagerly
          cells.add(Map<String, Object?>.from(cell as Map<String, dynamic>));
        }
        parsedRows.add(cells);
      }
      byName[name] = _BackupTableData(
        name: name,
        columns: colNames,
        rows: parsedRows,
      );
    }

    // Require core business tables to be present in the backup
    const requiredCore = <String>[
      'shops',
      'users',
      'shop_members',
      'devices',
      'categories',
      'products',
      'sales',
      'sale_items',
      'payments',
      'stock_movements',
    ];
    for (final req in requiredCore) {
      if (!byName.containsKey(req)) {
        throw FormatException('Missing required table: $req');
      }
    }

    // Return in strict topological order
    return <String>[
      for (final t in backupTables)
        if (byName.containsKey(t)) t,
    ].map((name) => byName[name]!).toList(growable: false);
  }

  /// Restores the validated backup into a brand-new isolated SQLite staging DB
  /// and runs full SQLite integrity + foreign-key + owner-existence checks.
  Future<PosError<RestoreResult>?> _validateInStagingDatabase(
    _ValidatedBackup validated,
  ) async {
    final stagingDb = EssyPosDatabase.inMemory();
    try {
      // Force Drift schema creation on staging DB
      await stagingDb.getPrimaryShop();
      await _applyTablesAtomically(stagingDb, validated.tables);

      final healthError = await _verifyDatabaseHealth(stagingDb);
      if (healthError != null) {
        return PosError<RestoreResult>(
          healthError,
          code: BackupErrorCode.foreignKeyViolation.name,
        );
      }

      // If the backup has shop records, verify at least one active OWNER and
      // at least one device exist for the primary shop, and no negative stock/totals.
      final shopRows = await stagingDb.select(stagingDb.shops).get();
      if (shopRows.isNotEmpty) {
        final ownerRows = await stagingDb.customSelect(
          '''
          SELECT COUNT(*) AS cnt
          FROM shop_members m
          INNER JOIN users u ON u.id = m.user_id
          WHERE m.role = 'OWNER' AND m.is_active = 1 AND u.is_active = 1
          ''',
        ).getSingle();
        if (ownerRows.read<int>('cnt') <= 0) {
          return PosError<RestoreResult>(
            'Backup does not contain an active shop owner account and cannot be restored.',
            code: BackupErrorCode.missingRequiredData.name,
          );
        }

        // REL-43-01: Primary shop must have at least one registered device record
        final primaryShopId = shopRows.first.id;
        final deviceRows = await stagingDb.customSelect(
          'SELECT COUNT(*) AS cnt FROM devices WHERE shop_id = ?1',
          variables: [Variable.withString(primaryShopId)],
        ).getSingle();
        if (deviceRows.read<int>('cnt') <= 0) {
          return PosError<RestoreResult>(
            'Backup is missing a registered device record for the shop.',
            code: BackupErrorCode.missingRequiredData.name,
          );
        }

        // REL-43-01: Reject corrupted negative stock or negative sale totals
        final negStock = await stagingDb
            .customSelect(
              'SELECT COUNT(*) AS cnt FROM products WHERE current_stock_milli < 0',
            )
            .getSingle();
        if (negStock.read<int>('cnt') > 0) {
          return PosError<RestoreResult>(
            'Backup contains invalid negative product stock balances.',
            code: BackupErrorCode.databaseCorrupted.name,
          );
        }
        final negSales = await stagingDb
            .customSelect(
              'SELECT COUNT(*) AS cnt FROM sales WHERE total_cents < 0',
            )
            .getSingle();
        if (negSales.read<int>('cnt') > 0) {
          return PosError<RestoreResult>(
            'Backup contains invalid negative sale totals.',
            code: BackupErrorCode.databaseCorrupted.name,
          );
        }
      }
      return null;
    } on Object {
      return PosError<RestoreResult>(
        'Backup failed staging database integrity validation.',
        code: BackupErrorCode.foreignKeyViolation.name,
      );
    } finally {
      await stagingDb.close();
    }
  }

  Future<void> _applyTablesAtomically(
    EssyPosDatabase targetDb,
    List<_BackupTableData> tables,
  ) async {
    await targetDb.transaction(() async {
      // Clear existing tables in reverse FK child-before-parent order
      final presentRows = await targetDb
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .get();
      final presentNames =
          presentRows.map((r) => r.read<String>('name')).toSet();

      for (final tableName in _clearOrderTables) {
        if (presentNames.contains(tableName)) {
          await targetDb.customStatement('DELETE FROM "$tableName"');
        }
      }

      // Insert validated tables in forward FK parent-before-child order
      for (final table in tables) {
        if (!presentNames.contains(table.name) || table.rows.isEmpty) {
          continue;
        }
        // Intersect backup columns with target table columns for forward/backward compatibility
        final targetColRows = await targetDb
            .customSelect('PRAGMA table_info("${table.name}")')
            .get();
        final targetCols =
            targetColRows.map((r) => r.read<String>('name')).toSet();

        final usableIndices = <int>[];
        final usableColNames = <String>[];
        for (var i = 0; i < table.columns.length; i++) {
          final col = table.columns[i];
          if (targetCols.contains(col)) {
            usableIndices.add(i);
            usableColNames.add(col);
          }
        }
        if (usableColNames.isEmpty) {
          continue;
        }

        final quotedCols = usableColNames.map((c) => '"$c"').join(', ');
        final placeholders =
            List<String>.generate(usableColNames.length, (i) => '?${i + 1}')
                .join(', ');
        final sql =
            'INSERT INTO "${table.name}" ($quotedCols) VALUES ($placeholders)';

        final isUsersTable = table.name == 'users';
        final failedAttemptsIdx =
            isUsersTable ? usableColNames.indexOf('failed_pin_attempts') : -1;
        final lockedUntilIdx =
            isUsersTable ? usableColNames.indexOf('locked_until_epoch_ms') : -1;

        for (final row in table.rows) {
          final vars = <Variable<Object>>[];
          for (var j = 0; j < usableIndices.length; j++) {
            var decoded = _decodeCell(row[usableIndices[j]]);
            // Clear transient PIN lockouts on restore so owners are never locked out
            if (isUsersTable && j == failedAttemptsIdx) {
              decoded = 0;
            } else if (isUsersTable && j == lockedUntilIdx) {
              decoded = null;
            }
            vars.add(_toDriftVariable(decoded));
          }
          await targetDb.customInsert(sql, variables: vars);
        }
      }

      // Verify zero foreign-key violations before commit
      final fkRows =
          await targetDb.customSelect('PRAGMA foreign_key_check').get();
      if (fkRows.isNotEmpty) {
        throw StateError(
          'Foreign key integrity check failed with ${fkRows.length} violation(s).',
        );
      }
    });

    // REL-43-02: Notify all reactive Drift StreamQueryStore watchers because
    // raw customStatement/customInsert bypass typed table-update tracking.
    targetDb.markTablesUpdated(targetDb.allTables);

    // REL-43-02: Flush WAL frames durably into the main database file on
    // file-backed WAL databases so restored data survives immediate power loss.
    if (targetDb.enableWal) {
      try {
        await targetDb.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
      } on Object {
        // Best-effort checkpoint; transaction is already durably committed.
      }
    }
  }

  static Variable<Object> _toDriftVariable(Object? value) {
    if (value == null) {
      return const Variable<Object>(null);
    }
    if (value is int) {
      return Variable.withInt(value);
    }
    if (value is double) {
      return Variable.withReal(value);
    }
    if (value is String) {
      return Variable.withString(value);
    }
    if (value is Uint8List) {
      return Variable.withBlob(value);
    }
    return Variable.withString(value.toString());
  }

  Future<PosResult<String>> _writePreRestoreSafetyBackup(
    BackupActorContext actor,
  ) async {
    try {
      // Create safety snapshot without re-acquiring _serialized (already held)
      final integrityError = await _verifyDatabaseHealth(_db);
      if (integrityError != null) {
        return PosError<String>(integrityError);
      }
      final nowMs = _timeProvider.nowEpochMs();
      final colomboIso = _timeProvider.formatDateTime(nowMs);
      final schemaVersion = await _readUserVersion(_db);
      final snapshot = await _db.transaction(() => _readAllTables(_db));
      final tableCounts = <String, int>{
        for (final t in snapshot) t.name: t.rows.length,
      };
      final totalRecords = tableCounts.values.fold<int>(0, (a, b) => a + b);
      final shopInfo = _extractPrimaryShop(snapshot);
      final payloadMap = <String, Object>{
        'tables': snapshot.map((t) => t.toJson()).toList(growable: false),
      };
      final payloadBytes =
          Uint8List.fromList(utf8.encode(jsonEncode(payloadMap)));
      final envelope = <String, Object>{
        'format': formatName,
        'backupVersion': currentBackupVersion,
        'schemaVersion': schemaVersion,
        'appVersion': appVersion,
        'createdAtEpochMs': nowMs,
        'createdAtColombo': colomboIso,
        'shopId': shopInfo.shopId,
        'shopName': shopInfo.shopName,
        'recordCount': totalRecords,
        'tableCounts': tableCounts,
        'encrypted': false,
        'sha256': BackupCrypto.sha256Hex(payloadBytes),
        'payload': payloadMap,
      };
      final bytes = Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
      final dir = await _safetyDirResolver();
      final safetyFile = File(
        p.join(dir.path, 'backups', 'safety_pre_restore_$nowMs.essybackup'),
      );
      final artifact = BackupArtifact(
        bytes: bytes,
        suggestedFileName: p.basename(safetyFile.path),
        durationMs: 0,
        preview: BackupPreview(
          shopId: shopInfo.shopId,
          shopName: shopInfo.shopName,
          createdAtEpochMs: nowMs,
          createdAtColombo: colomboIso,
          backupVersion: currentBackupVersion,
          schemaVersion: schemaVersion,
          appVersion: appVersion,
          recordCount: totalRecords,
          tableCounts: tableCounts,
          encrypted: false,
          sha256Fingerprint: BackupCrypto.sha256Hex(bytes),
          byteSize: bytes.length,
        ),
      );
      final writeRes = await writeBackupAtomically(
        artifact: artifact,
        targetFile: safetyFile,
      );
      if (writeRes is PosSuccess<BackupArtifact>) {
        // REL-43-05: Retain newest 3 pre-restore safety backups to bound disk use.
        await _pruneOldSafetyBackups(safetyFile.parent, keepCount: 3);
        return PosSuccess<String>(safetyFile.path);
      }
      final err = writeRes as PosError<BackupArtifact>;
      return PosError<String>(err.message, code: err.code);
    } on Object {
      return PosError<String>(
        'Could not write pre-restore safety backup. Check available storage space.',
        code: BackupErrorCode.storageError.name,
      );
    }
  }

  static Future<void> _pruneOldSafetyBackups(
    Directory backupsDir, {
    int keepCount = 3,
  }) async {
    try {
      if (!await backupsDir.exists()) {
        return;
      }
      final safetyFiles = <File>[];
      await for (final entity in backupsDir.list()) {
        if (entity is File) {
          final name = p.basename(entity.path);
          if (name.startsWith('safety_pre_restore_') &&
              name.endsWith('.essybackup')) {
            safetyFiles.add(entity);
          }
        }
      }
      if (safetyFiles.length <= keepCount) {
        return;
      }
      safetyFiles.sort(
        (a, b) => p.basename(b.path).compareTo(p.basename(a.path)),
      );
      for (final old in safetyFiles.skip(keepCount)) {
        await _safeDelete(old);
      }
    } on Object {
      // Best-effort pruning; never fail a restore over cleanup.
    }
  }

  static Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } on Object {
      // Best-effort cleanup of temp file
    }
  }
}

class _BackupTableData {
  const _BackupTableData({
    required this.name,
    required this.columns,
    required this.rows,
  });

  final String name;
  final List<String> columns;
  final List<List<Map<String, Object?>>> rows;

  Map<String, Object> toJson() => <String, Object>{
        'name': name,
        'columns': columns,
        'rows': rows,
      };
}

class _ValidatedBackup {
  const _ValidatedBackup({
    required this.tables,
    required this.preview,
  });

  final List<_BackupTableData> tables;
  final BackupPreview preview;
}
