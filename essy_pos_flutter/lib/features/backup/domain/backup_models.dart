import 'package:flutter/foundation.dart';

/// Machine-readable error codes for local backup and restore operations.
enum BackupErrorCode {
  unauthorized,
  databaseCorrupted,
  invalidFormat,
  unsupportedVersion,
  unsupportedSchemaVersion,
  unsupportedAlgorithm,
  checksumMismatch,
  passwordRequired,
  invalidPassword,
  foreignKeyViolation,
  missingRequiredData,
  fingerprintMismatch,
  fileTooLarge,
  storageError,
  cancelled,
}

/// Authenticated actor context verified against SQLite before backup/restore.
@immutable
class BackupActorContext {
  const BackupActorContext({
    required this.shopId,
    required this.userId,
    required this.deviceId,
  });

  final String shopId;
  final String userId;
  final String deviceId;
}

/// Read-only preview metadata extracted and verified from a backup file.
@immutable
class BackupPreview {
  const BackupPreview({
    required this.shopId,
    required this.shopName,
    required this.createdAtEpochMs,
    required this.createdAtColombo,
    required this.backupVersion,
    required this.schemaVersion,
    required this.appVersion,
    required this.recordCount,
    required this.tableCounts,
    required this.encrypted,
    required this.sha256Fingerprint,
    required this.byteSize,
    this.isCrossShopReplacement = false,
    this.isLegacyFormat = false,
    this.cipherName,
    this.kdfName,
    this.kdfIterations,
  });

  final String shopId;
  final String shopName;
  final int createdAtEpochMs;
  final String createdAtColombo;
  final int backupVersion;
  final int schemaVersion;
  final String appVersion;
  final int recordCount;
  final Map<String, int> tableCounts;
  final bool encrypted;

  /// SHA-256 hex digest of the complete backup file bytes (used for TOCTOU verification).
  final String sha256Fingerprint;
  final int byteSize;
  final bool isCrossShopReplacement;

  /// True when inspecting a backward-compatible `backupVersion == 1` file.
  final bool isLegacyFormat;
  final String? cipherName;
  final String? kdfName;
  final int? kdfIterations;
}

/// Verified backup artifact ready to be saved atomically via file system or SAF.
@immutable
class BackupArtifact {
  const BackupArtifact({
    required this.bytes,
    required this.suggestedFileName,
    required this.preview,
    required this.durationMs,
    this.savedPath,
  });

  final Uint8List bytes;
  final String suggestedFileName;
  final BackupPreview preview;
  final int durationMs;
  final String? savedPath;

  BackupArtifact copyWith({String? savedPath}) {
    return BackupArtifact(
      bytes: bytes,
      suggestedFileName: suggestedFileName,
      preview: preview,
      durationMs: durationMs,
      savedPath: savedPath ?? this.savedPath,
    );
  }
}

/// Result of a validated, atomic database restoration.
@immutable
class RestoreResult {
  const RestoreResult({
    required this.preview,
    required this.restoredAtEpochMs,
    required this.durationMs,
    this.safetyBackupPath,
  });

  final BackupPreview preview;
  final int restoredAtEpochMs;
  final int durationMs;
  final String? safetyBackupPath;
}
