# Essy POS — Phase 4.3 Failure-Recovery & Performance Test Report

**Date:** 2026-12-29  
**Project:** `essy_pos_flutter` (`v1.0.0+1`, Drift Schema `v8`, Flutter `3.24.5` / Dart `3.5.4`, Skia OpenGL)  
**Test Suite:** [backup_phase43_security_reliability_test.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/test/features/backup_phase43_security_reliability_test.dart)  
**Parent Audit:** [PHASE_4_3_SECURITY_RELIABILITY_AUDIT.md](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/docs/PHASE_4_3_SECURITY_RELIABILITY_AUDIT.md)

---

## 1. Automated Quality Gates

| Gate | Command | Result |
| :--- | :--- | :--- |
| Formatting | `dart format --output=none --set-exit-if-changed lib/features/backup test/features/backup_phase43_security_reliability_test.dart` | **PASS** (0 changes) |
| Static Analysis | `flutter --no-version-check analyze` | **PASS** (0 issues) |
| Full Automated Test Suite | `flutter --no-version-check test --reporter compact` | **PASS** (**144 / 144** passed in 34s) |
| Release APK Build | `flutter --no-version-check build apk --release` | **PASS** (`60.9 MB`, `build/app/outputs/flutter-apk/app-release.apk`) |

---

## 2. Automated Failure-Recovery Matrix (Isolated Deterministic Fixtures)

Every failure test verified post-failure live DB invariants: `PRAGMA integrity_check == ok`, `PRAGMA foreign_key_check == empty`, intact shop identity, exact product/sales counts, exact payment totals, and `0` stock ledger mismatches.

| Scenario | Defect / Requirement | Status | Measured Result |
| :--- | :--- | :--- | :--- |
| Concurrent `createBackup` serialization | Concurrency safety | **PASS** | Both encrypted & unencrypted backups serialized cleanly via `_serialized` |
| Unwritable target atomic write failure | `REL-43-03`, `.tmp` cleanup | **PASS** | Returned `storageError`, deleted `.tmp`, no raw OS path leaked |
| Tampered AES-256-GCM authentication tag | AEAD integrity | **PASS** | Rejected with `invalidPassword`; live DB unchanged |
| Tampered AAD metadata (`shopName`) | AAD binding | **PASS** | Rejected with `invalidPassword`; live DB unchanged |
| Malformed legacy v1 (short salt/IV, invalid MAC hex) | `SEC-43-03` | **PASS** | Rejected with `invalidFormat` in `< 200 ms` without burning PBKDF2 CPU |
| Negative product stock in backup payload | `REL-43-01` | **PASS** | Rejected in staging with `databaseCorrupted`; live DB unchanged |
| Missing primary-shop device record in backup | `REL-43-01` | **PASS** | Rejected in staging with `missingRequiredData`; live DB unchanged |
| File-backed WAL restore + reactive Drift stream | `REL-43-02` | **PASS** | `db.select(db.shops).watch()` emitted restored shop name immediately without restart |
| File-backed WAL checkpoint + DB close/reopen | `REL-43-02` | **PASS** | Reopened DB passed `PRAGMA integrity_check`, `0` FK violations, exact invariants |
| Safety-backup retention pruning (4 restores) | `REL-43-05` | **PASS** | `backups/` pruned to newest `3` `safety_pre_restore_*.essybackup` files |
| Switching from verified backup to encrypted backup | `SEC-43-02` | **PASS** | Stale `inspectedPreview` immediately cleared (`null`) |
| Oversized file (`> 50 MB`) selected via gateway | `SEC-43-01` | **PASS** | Rejected with `fileTooLarge` before loading bytes into RAM |
| Failed safety backup / full disk (`REC-01`), SAF cancel/permission, TOCTOU, wrong password, corrupted/truncated/v99 payloads | Phase 4.2 + 4.3 combined (`backup_restore_workflow_42_test.dart` + `backup_restore_test.dart`) | **PASS** | All rejected cleanly; live DB 100% preserved |

---

## 3. Stage 7 Performance & Resource Measurements

### A. Synthetic Large Dataset (Isolated File-Backed WAL SQLite, Production 600,000 PBKDF2 Iterations, Host x86_64 Dart VM)

- **Dataset:** `1,822` total records (`500+` products, `100` real offline cash sales, `200` sale items, `100` payments, `700+` stock movements).
- **Unencrypted backup:** `886,759 bytes` (`866.0 KB`) in **`61–97 ms`**.
- **Encrypted v2 backup (`AES-256-GCM` + `PBKDF2-600k`):** `1,182,314 bytes` (`1.13 MB`) in **`2,319–3,589 ms`**.
- **Encrypted v2 preview/decryption (`600k`):** **`2,391–3,584 ms`**.
- **Full isolated restore (decrypt + staging DB integrity/FK/owner/device validation + atomic WAL apply + `PRAGMA wal_checkpoint(TRUNCATE)`):** **`2,492–3,657 ms`** (only `~73–101 ms` non-KDF SQLite/staging overhead for `1,822` records).

### B. Physical Samsung Galaxy A32 (`SM-A325F`, MediaTek Helio G80, Android 13, Release APK `60.9 MB`)

- **App cold launch (Counter Locked):** `90.1 MB` PSS.
- **v2 encrypted backup (`265` records, `196,039 B`, `600k` PBKDF2 on background isolate):** `~19.2 s` (from Phase 4.1); UI remains responsive on background isolate; peak `144.3–163.6 MB` PSS across full preview/wrong-pass/cancel session.
- **Corrupted JSON backup rejection via Android SAF (`SEC-43-01` `withData: false` path):** Instant rejection (`"The selected file is not a valid Essy POS backup."`), `98.6 MB` PSS, `0` crashes/ANRs/exceptions.
- **Background & resume on Backup & Restore screen:** Clean resume to exact screen state, `98.6 MB` PSS, `0` logcat errors.
- **Memory risk on 2–3 GB low-RAM phones:** Backup files up to `50 MB` are now capped before reading (`SEC-43-01`), and realistic kade backups (`150 KB – 1.2 MB`) stay well under `165 MB` PSS on Galaxy A32.

---

## 4. Explicitly Untested Scenarios

1. **Actual OS process termination (`SIGKILL`) / sudden battery removal mid-transaction on physical Android hardware:** Only simulated exceptions and file-backed close/reopen durability were tested; SQLite ACID WAL + `PRAGMA wal_checkpoint(TRUNCATE)` provides the underlying durability guarantee.
2. **Physical destructive live-DB overwrite restore via Android SAF:** Intentionally skipped on the live `Supiri Kade` Galaxy A32 to protect real shop data; requires a secondary/disposable Android test device.
3. **Physical low-storage (`ENOSPC`) exhaustion on Galaxy A32:** Simulated deterministically in automated tests (`REC-01` / `writeBackupAtomically`); intentionally not induced by filling the user's personal phone storage.
