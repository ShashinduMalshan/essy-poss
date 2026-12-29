# Essy POS — Phase 4.2 Full Backup & Restore Workflow Validation Report

**Date:** 2026-12-29  
**Project:** `essy_pos_flutter` (`v1.0.0+1`, Drift Schema `v8`, Flutter `3.24.5` / Dart `3.5.4`, Skia OpenGL)  
**Target Device:** Samsung Galaxy A32 (`SM-A325F`, MediaTek Helio G80, Android 13, `RF8R51E6SDP`)  
**Related Plan:** [PHASE_4_2_RESTORE_VALIDATION_PLAN.md](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/docs/PHASE_4_2_RESTORE_VALIDATION_PLAN.md)

---

## 1. Executive Summary

Phase 4.2 validated the complete user-facing Local Backup & Restore workflow (`BackupRestoreScreen`, `BackupRestoreController`, `LocalBackupService`, `BackupCrypto`, and `AuthSessionController`), focusing on recovery reliability, failure safety, and protection against accidental data loss.

Two genuine recovery hardening gaps identified during read-only inspection (`REC-01` and `REC-02`) were fixed and verified with automated UI/controller regression tests. Non-destructive physical-device validation was completed end-to-end on the Samsung Galaxy A32 using the updated `60.9 MB` Release APK with **zero crashes, zero ANRs, zero SQLite/crypto exceptions**, and **100% preservation of the live `Supiri Kade` database**.

---

## 2. Recovery Hardening Fixes Applied

| ID | File | Defect Found During Inspection | Fix Applied & Verified |
| :--- | :--- | :--- | :--- |
| **REC-01** | [local_backup_service.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/data/local_backup_service.dart) | When `createSafetyBackup == true`, a failure writing the pre-restore safety backup (e.g., full storage) was silently swallowed and restore proceeded without a safety copy. | `restoreBackup` now aborts cleanly with `BackupErrorCode.storageError` before mutating any live SQLite table when safety-backup creation fails. |
| **REC-02** | [backup_providers.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/lib/features/backup/presentation/backup_providers.dart) | After a successful restore, `AuthSessionController.logout()` left the pre-restore `shopId`/`deviceId` bound in memory until a cold restart. | `confirmAndRestore` now calls `await ref.read(authSessionControllerProvider.notifier).initializeSession()` right after `logout()`, immediately re-binding `/login` to the restored shop and device. |

---

## 3. Quality Gates

| Gate | Command | Result |
| :--- | :--- | :--- |
| Formatting | `dart format --output=none --set-exit-if-changed lib/features/backup test/features/backup_restore_workflow_42_test.dart` | **PASS** (0 changes) |
| Static Analysis | `flutter --no-version-check analyze` | **PASS** (0 issues) |
| Automated Tests | `flutter --no-version-check test --reporter compact` | **PASS** (**140 / 140** passed in 27s) |
| Release APK Build | `flutter --no-version-check build apk --release` | **PASS** (`60.9 MB`, `build/app/outputs/flutter-apk/app-release.apk`) |

---

## 4. Automated Workflow & Failure Matrix Results

Suite: [backup_restore_workflow_42_test.dart](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/test/features/backup_restore_workflow_42_test.dart)

| Scenario | Scope | Status | Verification Evidence |
| :--- | :--- | :--- | :--- |
| Full UI encrypted v2 backup creation | Isolated DB (`Kandy Spice Mart`, 3 sales, payments, stock movements) | **PASS** | `backup_success_banner` shown, encrypted v2 bytes saved via gateway |
| Post-backup DB mutation isolation | Mutated shop name + product stock after backup | **PASS** | Confirmed live DB diverged from backup before restore |
| SAF encrypted file selection & wrong-passphrase rejection | UI (`BackupRestoreScreen`) | **PASS** | `backup_error_banner` shown; `restoreButtonKey` remains hidden |
| Valid passphrase unlock & verified preview card | UI (`BackupRestoreScreen`) | **PASS** | `backup_preview_card` rendered with SHA-256 & schema verification |
| Confirmation dialog **Cancel** recovery | UI (`BackupRestoreScreen`) | **PASS** | Mutated shop name unchanged; zero DB modification |
| Confirmed atomic UI restore & `REC-02` auth re-bind | UI + `AuthSessionController` | **PASS** | Auth status `unauthenticated` bound to restored `shopId`; shop restored to `Kandy Spice Mart` |
| Post-restore SQLite integrity, FK & financial/ledger parity | Isolated SQLite DB | **PASS** | `PRAGMA integrity_check == ok`, `0` FK violations, exact sales/payments/movements/products counts & totals, `0` ledger balance mismatches |
| SAF picker user cancel | Controller (`BackupRestoreController`) | **PASS** | Clean no-op (`isWorking == false`, `errorMessage == null`) |
| SAF permission exception | Controller (`BackupRestoreController`) | **PASS** | Clean error state (`isWorking == false`), live DB untouched |
| Insufficient storage safety-backup abort (`REC-01`) | Service + Controller | **PASS** | Returns `BackupErrorCode.storageError`; live DB untouched |
| TOCTOU fingerprint mismatch | Service + Controller | **PASS** | Rejected before transaction; live DB untouched |
| Corrupted, truncated, and unsupported-version (`v99`) payloads | Controller | **PASS** | Rejected with clear error codes; live DB untouched |

---

## 5. Physical Device Validation (Samsung Galaxy A32 — Non-Destructive)

All physical tests ran on `RF8R51E6SDP` (Android 13, Release APK `60.9 MB`) against the real `Supiri Kade` installation without clearing app data or overwriting the live database.

| Step | Physical Action | Status | Measured Metrics & Evidence |
| :--- | :--- | :--- | :--- |
| 1 | `adb install -r` Release APK + cold launch | **PASS** | Existing `Supiri Kade` data preserved; Counter Locked shown; baseline `90.9 MB` PSS (`p42_initial.png`) |
| 2 | Manual Owner PIN unlock (performed on-device by Owner) | **PASS** | `Supiri Kade` Sell screen + existing `Cart (2) • Rs. 320.00` intact (`p42_unlocked.png`) |
| 3 | Android SAF picker open + Back cancel | **PASS** | Returned cleanly to Backup & Restore screen with zero errors or stuck spinner (`p42_saf_cancelled.png`) |
| 4 | Android SAF search & select v2 encrypted backup (`196,039 B`) | **PASS** | Returned in `~2.1s`; immediate `"This backup is encrypted. Enter the backup passphrase to continue."` prompt (`p42_v2_selected.png`) |
| 5 | Wrong passphrase verification (`600k` PBKDF2 on background isolate) | **PASS** | Cleanly rejected (`"Incorrect backup passphrase or modified backup file."`), Restore CTA hidden, `149.2 MB` PSS (`p42_wrong_pass.png`) |
| 6 | Valid passphrase decryption & preview verification | **PASS** | `SHA-256 & Schema Verified` • `Shop: Supiri Kade` • `Created: 29 Dec 2026, 12:11 PM` • `Backup v2 • Schema v8` • `265 (191.4 KB)`; `159.8 MB` PSS (`p42_v2_preview.png`) |
| 7 | Tap **Replace local data** → inspect confirmation dialog → tap **Cancel** | **PASS** | Warning dialog clearly stated irreversibility + record count (`p42_confirm_dialog.png`); Cancel returned cleanly; Sell screen cart (`Cart (2) • Rs. 320.00`) & stock (`16 pcs left`, `112 kg left`) 100% untouched (`p42_after_cancel_sell.png`), `163.6 MB` PSS |
| 8 | Logcat health check | **PASS** | `0` fatal exceptions, `0` ANRs, `0` SQLite/Flutter/OOM errors |
| 9 | Physical destructive overwrite restore on live `Supiri Kade` device | **NOT TESTED** | Intentionally skipped to protect live pilot shop data. Full destructive UI restore was validated in automated isolated DB tests (`backup_restore_workflow_42_test.dart`) and real v2 backup bytes were validated via isolated file-backed SQLite restore in Phase 4.1. Physical destructive overwrite requires a secondary test device. |

---

## 6. Golden Backup Integrity Check

Both golden backup artifacts in scratch storage were independently verified byte-for-byte untouched:

- **v1 unencrypted (`147,050` bytes):** `1ccb7535796be87d02b70bc6beb9f0dfe62655ee0abc0415239417e1ebf2d358`
- **v2 AES-256-GCM encrypted (`196,039` bytes):** `d1046e30b49e78f85d18ee4838b86614c784c5345c448e66cdff8acc137b1794`

---

## 7. Verdict

**PASS (Isolated Full Restore + Non-Destructive Physical UI Flow Verified)**

- Local Backup & Restore (`RISK-01`) is hardened, cryptographically sound (`AES-256-GCM` + canonical envelope AAD + `PBKDF2-HMAC-SHA256` 600,000 iterations), failure-safe (`REC-01`, `REC-02`), and verified across **140 / 140** automated tests and non-destructive physical Galaxy A32 SAF workflows.
- **Remaining physical limitation:** Destructive live-overwrite restore through Android SAF should be executed once on a secondary/disposable Android device before broader multi-shop rollout.
