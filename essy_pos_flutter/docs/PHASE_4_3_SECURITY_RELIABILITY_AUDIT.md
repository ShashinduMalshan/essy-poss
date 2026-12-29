# Essy POS — Phase 4.3 Backup & Restore Security and Reliability Audit

**Date:** 2026-12-29  
**Project:** `essy_pos_flutter` (`v1.0.0+1`, Drift Schema `v8`, Flutter `3.24.5` / Dart `3.5.4`, Skia OpenGL)  
**Target Device:** Samsung Galaxy A32 (`SM-A325F`, MediaTek Helio G80, Android 13, `RF8R51E6SDP`)  
**Scope:** End-to-end security, failure-mode, database-atomicity, and performance audit of Local Backup & Restore (`lib/features/backup/` + `EssyPosDatabase` WAL/transaction lifecycle).

---

## 1. Stage 1 — Initial Baseline & Change Preservation

- **Git Branch:** `main`
- **HEAD Commit:** `fcde70c`
- **Initial Working Tree:** `93` uncommitted paths (`64` modified, `29` untracked) — **100% preserved** (zero resets, checkouts, stashes, or cleans).
- **Prior Verified Baseline (Phase 4.2):** `dart format` clean, `flutter analyze` `0` issues, `140 / 140` automated tests passing, Release APK `60.9 MB`.
- **Golden Backups Verified Byte-for-Byte Untouched:**
  - `galaxy_a32_live_backup.essybackup` (v1 unencrypted, `147,050 B`): `1ccb7535796be87d02b70bc6beb9f0dfe62655ee0abc0415239417e1ebf2d358`
  - `galaxy_a32_live_v2_encrypted.essybackup` (v2 AES-256-GCM, `196,039 B`): `d1046e30b49e78f85d18ee4838b86614c784c5345c448e66cdff8acc137b1794`
- **Inspected Source Files:**
  - [backup_crypto.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/data/backup_crypto.dart)
  - [local_backup_service.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/data/local_backup_service.dart)
  - [backup_models.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/domain/backup_models.dart)
  - [backup_providers.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/presentation/backup_providers.dart)
  - [backup_restore_screen.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/presentation/backup_restore_screen.dart)
  - [essy_pos_database.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/core/database/essy_pos_database.dart)

---

## 2. Stage 2 — Failure Mode Analysis

### A. Backup Creation Failures

| Scenario | Current Behaviour | Risk / Gap | Severity |
| :--- | :--- | :--- | :--- |
| Insufficient storage | `writeBackupAtomically` catches `FileSystemException`, deletes `.tmp`, returns `storageError`. SAF write exception caught in controller. | Raw `$e` OS error leaked into UI message (`REL-43-03`). | LOW |
| Interrupted file writing / partial file | `writeBackupAtomically` writes `.tmp` → `flush()` → read-back SHA-256 verify → atomic `rename()`. Partial `.tmp` is deleted on error. | Solid. Desktop `PlatformBackupFileGateway` also writes `.tmp` → `flush()` → `rename()`. | PASS |
| Process termination during backup | Live DB is only read inside a read-only transaction (`_readAllTables`); `.tmp` file never replaces target until verified. | No corruption of live DB. Orphaned `.tmp` may remain on disk if killed mid-write (benign). | PASS |
| SAF permission revocation / unavailable destination | Caught in `BackupRestoreController.createAndSaveBackup`, clears `isWorking`, reports `storageError`. | Clean recovery; raw exception string shown (`REL-43-03`). | LOW |
| Failed checksum / encryption | Caught inside `createBackup`, returns `storageError`, never writes partial file. | Solid. | PASS |
| Concurrent backup requests | Serialized via `LocalBackupService._serialized` queue AND `BackupRestoreController` `state.isWorking` guard. | Solid. | PASS |

### B. Restore Failures

| Scenario | Current Behaviour | Risk / Gap | Severity |
| :--- | :--- | :--- | :--- |
| Oversized non-backup file selected via SAF | `PlatformBackupFileGateway.pickBackupFile()` passes `withData: true`, eagerly allocating full file bytes in RAM before `maxBackupBytes` (`50 MB`) is checked. | **OOM crash / memory exhaustion** on 2–4 GB Android phones if user taps a large video/archive in Downloads (`SEC-43-01`). | **HIGH** |
| Selecting new encrypted file while old preview is visible | `_inspectBytes` returns `passwordRequired` without clearing `state.inspectedPreview`. | **Stale preview & `Replace local data` CTA remain visible** from previously inspected file (`SEC-43-02`). | **MEDIUM** |
| Incorrect password / corrupted ciphertext / invalid GCM tag / modified AAD metadata | `AES-256-GCM` tag verification fails (`SecretBoxAuthenticationError` → `BackupCryptoAuthException` → `invalidPassword`), zero DB writes. | Solid for v2. Legacy v1 did not validate salt/IV/ciphertext/MAC lengths prior to running PBKDF2 (`SEC-43-03`). | MEDIUM |
| Unsupported backup version / schema / missing tables / invalid JSON | Rejected in `_decodeAndValidateEnvelope` / `_parseTables` before staging DB is even opened. | Solid. | PASS |
| SQLite integrity failure / FK violations | Validated in isolated in-memory staging DB (`PRAGMA integrity_check` + `PRAGMA foreign_key_check`) before touching live DB. | Staging did not verify device presence for primary shop or reject negative stock/sales totals (`REL-43-01`). | MEDIUM |
| Insufficient storage for pre-restore safety backup | Fixed in Phase 4.2 (`REC-01`): aborts with `storageError` before mutating live tables. | Solid. | PASS |
| Process termination during staging | Staging uses an isolated in-memory `EssyPosDatabase.inMemory()`; live DB is untouched. | Zero risk to live DB. | PASS |
| Process termination during live replacement | Live replacement executes inside one SQLite ACID transaction (`_applyTablesAtomically`). Uncommitted transaction rolls back on next open. | Without post-commit `PRAGMA wal_checkpoint(TRUNCATE)`, restored data stays in `-wal` under `synchronous = NORMAL` (`REL-43-02`). | MEDIUM |

### C. Recovery Failures

| Scenario | Current Behaviour | Risk / Gap | Severity |
| :--- | :--- | :--- | :--- |
| Reactive Drift UI streams after live restore | `_applyTablesAtomically` uses `customStatement` / `customInsert`, which do **not** notify Drift's `StreamQueryStore` (`tableUpdates`). | Active Drift `watch()` streams can retain stale pre-restore rows until restart or next typed write (`REL-43-02`). | **HIGH** |
| Stale auth session / cross-shop identity after restore | Fixed in Phase 4.2 (`REC-02`): `confirmAndRestore` runs `logout()` then `initializeSession()`, re-binding `/login` to restored `shopId` and `deviceId`. | Solid. | PASS |
| Temporary staging DB left open on failure | `_validateInStagingDatabase` closes `stagingDb` in `finally`. | Solid. | PASS |
| Unbounded pre-restore safety backup accumulation | Each restore writes `safety_pre_restore_<ms>.essybackup` without pruning older safety files. | Gradual disk consumption on low-storage devices (`REL-43-05`). | LOW |

---

## 3. Stage 3 — Database Atomicity & WAL Audit

1. **Staging isolation:** `_validateInStagingDatabase` creates a fresh `EssyPosDatabase.inMemory()` (`enableWal: false`), applies all tables atomically, runs `PRAGMA integrity_check`, `PRAGMA foreign_key_check`, and verifies an active `OWNER` exists, then closes `stagingDb` in `finally`.
2. **Replacement semantics (Transactional vs. File Rename):** Essy POS intentionally replaces data via **single-transaction SQLite table replacement** (`_applyTablesAtomically`) rather than raw OS file swapping (`rename()`). On Android SQLite with `PRAGMA journal_mode = WAL`, transactional replacement avoids:
   - Orphaned `.db-wal` / `.db-shm` file desynchronization.
   - Stale open file descriptors held by Drift's background isolate or `NativeDatabase`.
   - Non-atomic multi-file replacement across `-wal` / `-shm` / `.db`.
3. **Identified Atomicity & Durability Gaps (`REL-43-02`):**
   - **Drift stream notification:** `customStatement` / `customInsert` bypass Drift's table-update tracker. Calling `targetDb.markTablesUpdated(targetDb.allTables)` immediately after the transaction commits ensures all live `watch()` streams refresh immediately.
   - **WAL durability flush:** Running a best-effort `PRAGMA wal_checkpoint(TRUNCATE)` on file-backed WAL databases right after commit flushes all restored pages out of `-wal` into `essy_pos.db` immediately.

---

## 4. Stage 4 — Security Audit

- **Cipher & Mode (v2):** Vetted `AES-256-GCM` (`package:cryptography 2.9.0`), 12-byte CSPRNG nonce (`Random.secure()`), 16-byte authentication tag. **PASS.**
- **KDF (v2):** `PBKDF2-HMAC-SHA256`, `600,000` iterations (OWASP 2024/2025 minimum), 16-byte CSPRNG salt, executed off the UI thread via `Isolate.run`. Bounded accepted iteration range (`1,000 .. 2,000,000`) prevents CPU-exhaustion DoS from crafted headers. **PASS.**
- **AAD Binding (v2):** Canonical JSON AAD binds `format`, `backupVersion`, `schemaVersion`, `appVersion`, `createdAtEpochMs`, `shopId`, `shopName`, `recordCount`, `encrypted`, `cipher`, `kdf`, `iterations`, `salt`, and `nonce` to the GCM tag. Tampering with any metadata field invalidates decryption. **PASS.**
- **Buffer Hygiene:** `SecretKeyData.destroy()` and `keyBytesCopy.fillRange(0, ..., 0)` run in `finally` blocks. Dart `String` passphrases remain subject to VM GC (documented limitation). Passphrases are never logged or persisted. **PASS.**
- **Defects Identified:**
  - **`SEC-43-01` (HIGH):** `PlatformBackupFileGateway.pickBackupFile()` loads arbitrary file sizes into RAM (`withData: true`) before enforcing the `50 MB` cap.
  - **`SEC-43-02` (MEDIUM):** Selecting an encrypted file does not clear a previously verified `inspectedPreview`.
  - **`SEC-43-03` (MEDIUM):** Legacy v1 decryption does not pre-validate `salt`/`iv`/`ciphertext`/`macHex` lengths before running PBKDF2.
  - **`REL-43-03` (LOW):** Raw exception strings (`$e`) interpolated into user-facing error messages.

---

## 5. Prioritized Remediation Plan (Stage 8)

All changes below are minimal, backward-compatible with v1 and v2 backups, and do not alter backup format, crypto parameters, or database schema:

1. **Fix `SEC-43-01` (HIGH):** In [backup_providers.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/presentation/backup_providers.dart), check `file.size > LocalBackupService.maxBackupBytes` before reading file bytes (using `withData: false` when `path` is available, falling back cleanly if `bytes` is provided) and return a clean `fileTooLarge` error.
2. **Fix `REL-43-02` (HIGH):** In [local_backup_service.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/data/local_backup_service.dart), call `targetDb.markTablesUpdated(targetDb.allTables)` and best-effort `PRAGMA wal_checkpoint(TRUNCATE)` after `_applyTablesAtomically` commits.
3. **Fix `SEC-43-02` (MEDIUM):** In [backup_providers.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/presentation/backup_providers.dart), clear `inspectedPreview` whenever a new file is picked or requires/fails passphrase verification.
4. **Fix `SEC-43-03` (MEDIUM):** In [backup_crypto.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/data/backup_crypto.dart), pre-validate legacy v1 `salt` (`>= 16 B`), `iv` (`>= 12 B`), `ciphertext` (non-empty), and `macHex` (`64` hex chars) before running PBKDF2.
5. **Fix `REL-43-01` (MEDIUM):** In [local_backup_service.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/data/local_backup_service.dart), extend `_validateInStagingDatabase` to reject backups with negative product stock (`current_stock_milli < 0`), negative sale totals (`total_cents < 0`), or missing primary-shop device record (when `shops` is non-empty).
6. **Fix `REL-43-03` & `REL-43-05` (LOW):** Sanitize user-facing error messages (no raw `$e` paths/SQL) and prune older `safety_pre_restore_*.essybackup` files to retain the newest 3 after a successful safety backup write.

---

## 6. Execution Summary, Final Git State & Recommendation

- **Fixed Defects:** `SEC-43-01`, `SEC-43-02`, `SEC-43-03`, `REL-43-01`, `REL-43-02`, `REL-43-03`, `REL-43-05` — all implemented with minimal, backward-compatible changes and covered by regression tests in [backup_phase43_security_reliability_test.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/test/features/backup_phase43_security_reliability_test.dart).
- **Quality Gates:** `dart format` clean, `flutter analyze` **0 issues**, **144 / 144** automated tests passing, Release APK **`60.9 MB`** built cleanly.
- **Physical Galaxy A32 Validation (Non-Destructive):** Installed Phase 4.3 Release APK via `adb install -r` (`90.1 MB` baseline PSS, `Supiri Kade` preserved), verified Android SAF corrupted-backup rejection (`"The selected file is not a valid Essy POS backup."`, `p43_corrupted_rejected.png`), verified app background/resume (`p43_after_bg_resume.png`, `98.6 MB` PSS), `0` logcat crashes/ANRs/exceptions, disposable test file removed.
- **Detailed Test & Benchmark Evidence:** [PHASE_4_3_FAILURE_RECOVERY_TEST_REPORT.md](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/docs/PHASE_4_3_FAILURE_RECOVERY_TEST_REPORT.md).
- **Final Git State:** `main @ fcde70c`, `96` uncommitted paths (`64` modified, `32` untracked) — 100% of original user changes preserved, zero commits/pushes; both golden v1 and v2 backups verified byte-for-byte untouched.
- **Remaining Low-Priority Items:**
  - `REL-43-04` (LOW): Static `l10n.backupSecurityWarning` copy on `BackupRestoreScreen` still states backups are unencrypted even when the encryption toggle is available.
  - Physical destructive live-DB overwrite restore on a secondary/disposable Android device.
- **Recommended Next Phase:** Pilot release hygiene & operational readiness closure (remove `"Phase 1 Foundation Placeholder"` badge & update `backupSecurityWarning` copy, run quick physical Receive/Adjust Stock verification, review & tag a clean Git pilot commit, and configure a production release signing keystore outside Git before public distribution).
