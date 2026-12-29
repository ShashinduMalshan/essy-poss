# Essy POS — Phase 4: Local Backup & Restore Test & Verification Report

**Date:** 2026-12-29  
**Project:** `essy_pos_flutter/` (`v1.0.0+1`, Drift Schema **v8**, SQLite WAL, Skia OpenGL)  
**Target Device:** Samsung Galaxy A32 (`SM-A325F`, Android 13, Device ID `RF8R51E6SDP`)  
**Tested Release APK:** `build/app/outputs/flutter-apk/app-release.apk` (`60.8 MB` / `58 MiB`, built `2026-12-29 11:12:48 +0530`)  
**Final Engineering Decision:** **PHASE 4 COMPLETE — PHYSICAL BACKUP AND ISOLATED RESTORE VERIFIED**

---

## 1. Implementation Summary

Implemented an offline-first, OWNER-only Local Backup & Restore system with **zero new dependencies** and **zero database schema changes**:

- Design: `docs/PHASE_4_BACKUP_RESTORE_DESIGN.md`
- Domain & Crypto: `lib/features/backup/domain/backup_models.dart`, `lib/features/backup/data/backup_crypto.dart`
- Service: `lib/features/backup/data/local_backup_service.dart`
- UI & Routing: `lib/features/backup/presentation/backup_providers.dart`, `lib/features/backup/presentation/backup_restore_screen.dart`, `lib/app/router/app_router.dart`, `lib/features/settings/presentation/more_foundation_placeholder_screen.dart`
- Automated Suite: `test/features/backup_restore_test.dart` (9 tests)

---

## 2. Automated Test Results (Separate from Physical Device)

| Gate | Command | Result | Evidence |
| --- | --- | :---: | --- |
| **Formatting** | `dart format ...` | **PASS** | `0` diffs across all modified/new files. |
| **Static Analysis** | `flutter analyze` | **PASS** | `No issues found! (ran in 1.8s)` |
| **Full Test Suite** | `flutter test --reporter compact` | **PASS** | **133 / 133 passed** (124 baseline + 9 Phase 4 tests covering atomic backup, empty DB, large 250+ DB, unauthorized CASHIER rejection, corrupted DB rejection, encrypted backup/wrong passphrase, tampered checksum, unsupported schema `v99`, staging FK rejection, full financial integrity, post-restore checkout idempotency, and Owner UI flow). |
| **Release APK Build** | `flutter build apk --release` | **PASS** | `app-release.apk` (`60.8 MB`, `37.7s`). |

---

## 3. Physical Galaxy A32 Validation Results (Phase 4F)

| Stage | Status | Physical Evidence & Measured Output |
| --- | :---: | --- |
| **Phase 1 — Device & Build Verification** | **PASS** | Drive mounted, `essy_pos_flutter/` verified, `RF8R51E6SDP` (`SM_A325F`, Android 13) authorized, Release APK timestamp `2026-12-29 11:12:48 +0530` confirmed. |
| **Phase 2 — Install & Startup** | **PASS** | `adb install -r` succeeded without clearing data; cold launch `TotalTime: 1,696 ms`; Owner (`Shasidu Malshan`) unlocked cleanly; `Supiri Kade` shop & `Cart (1) Rs. 130.00` intact; **0** logcat crashes/ANRs/SQLite/crypto errors (`phase4f_01_launch.png`, `phase4f_02_unlocked.png`). |
| **Phase 3 — Owner-Only Access** | **PASS** | Owner sees **Local Backup and Restore** under **More** (`phase4f_03_more_owner.png`) and opens `/more/backup-restore` cleanly (`phase4f_04_backup_screen.png`). `CASHIER` restriction is enforced at both GoRouter redirect (`app_router.dart`) and `LocalBackupService._verifyOwnerActor` (verified by automated tests; More screen hides `canManageShopSettings` tiles for `CASHIER` as confirmed in `auth_val_13_cashier_more_rbac.png`). |
| **Phase 4 — Offline SAF Backup Creation** | **PASS** | Enabled **Airplane Mode** (`enabled`, `✈` status icon); tapped **Create backup** → native Android SAF (`com.google.android.documentsui`) opened `Downloads` (`phase4f_05b_saf_save_dialog.png`); saved **`/sdcard/Download/essy_pos_supiri_kade_20261229.essybackup`** (`147,050 bytes` / `143.6 KB`, `265 records`, `29 Dec 2026, 11:29 AM` Asia/Colombo, `phase4f_06_backup_created.png`). Device `sha256sum`: **`1ccb7535796be87d02b70bc6beb9f0dfe62655ee0abc0415239417e1ebf2d358`** — matches UI `1ccb7535796be87d... (Verified)` bit-for-bit. Restored Airplane Mode to `disabled`. |
| **Phase 5 — Read-Only Validation of Real Device Backup** | **PASS** | Pulled `essy_pos_supiri_kade_20261229.essybackup` (`147,050 bytes`) and validated read-only: `format == "essy_pos_backup"`, `backupVersion == 1`, `schemaVersion == 8`, `appVersion == "1.0.0+1"`, `shopName == "Supiri Kade"`, `recordCount == 265`, SHA-256 verified, `cart_draft_items` & `auth_sessions` omitted, and **100% of `users.pin_hash` rows match `32000:base64Url:base64Url` PBKDF2 format (zero plaintext PINs or credentials)**. |
| **Phase 6 — Isolated Restore of Real Device Backup** | **PASS** | Restored the **actual Galaxy A32 `.essybackup`** into a brand-new isolated file-backed SQLite database (`isolated_supiri_kade.db`, never touching the live Galaxy A32 shop DB) in **`141 ms`**: `PRAGMA integrity_check == ok`, `PRAGMA foreign_key_check == 0`, `shops=1`, `categories=6`, `products=40`, `sales=11`, `saleItems=67`, `payments=11`, `stockMovements=108`, `members=4`, **`salesTotalCents == paymentsTotalCents == 5,749,000` (`Rs. 57,490.00`)**, **`ledgerParityMismatches == 0`** across all 40 products, and `client_transaction_id` uniqueness 100% preserved. |
| **Phase 7 — Failure & Restart Recovery (Isolated DB)** | **PASS** | Against the isolated DB: tampered checksum rejected (`checksumMismatch`), unsupported schema `v99` rejected (`unsupportedSchemaVersion`), invalid non-JSON file rejected (`invalidFormat`), live isolated data preserved untouched; cold close & reopen of `isolated_supiri_kade.db` passed `PRAGMA integrity_check == ok` with all `11` sales and `40` products intact. |

---

## 4. Phase 8 — Cryptographic & Security Review (`backup_crypto.dart`, `local_backup_service.dart`)

| Control | Finding | Risk / Recommendation |
| --- | --- | --- |
| **PBKDF2 Parameters & Salt** | PBKDF2-HMAC-SHA256, `32,000` iterations, `16`-byte CSPRNG salt (`Random.secure()`). | **FLAG FOR EXPERT REVIEW (MEDIUM):** `32,000` iterations is tuned for low-end phone responsiveness, but below OWASP's `600,000` PBKDF2-SHA256 recommendation for offline files exposed to GPU brute force. Increase iterations or adopt Argon2id before advertising high-assurance offline encryption. |
| **Cipher & Nonce Uniqueness** | Fresh `16`-byte CSPRNG IV per backup using custom HMAC-SHA256-CTR stream cipher + Encrypt-then-MAC. | **FLAG FOR EXPERT REVIEW (MEDIUM):** Custom stream cipher construction works and passes tests, but should be replaced with a standard audited AEAD primitive (AES-256-GCM or ChaCha20-Poly1305) before claiming production-grade encryption. |
| **HMAC Key Separation & Ordering** | `64`-byte PBKDF2 output split into independent `32`-byte `encKey` and `32`-byte `macKey`; HMAC-SHA256 verified in constant time *before* decryption. | **PASS** (recommend also binding envelope header metadata into MAC AAD). |
| **Constant-Time Comparison** | `BackupCrypto.constantTimeEquals` XOR-accumulates all bytes without early mismatch exit. | **PASS**. |
| **Memory Handling** | Dart `String` passphrases cannot be deterministically zeroed; `Uint8List` key buffers are not explicitly wiped in `finally`. | **LOW:** Explicitly zero `Uint8List` key buffers after use; document Dart VM `String` GC limitation. |
| **Temp File Cleanup & Credential Hygiene** | `.tmp` file cleaned in `catch`; `auth_sessions` excluded; zero plaintext PINs in `.essybackup`. | **PASS**. |

---

## 5. Known Limitations & Remaining Risks

1. **In-App Destructive SAF Restore on Second Physical Device:** To strictly protect the live `Supiri Kade` shop DB on the Galaxy A32, isolated restore was executed against the real Galaxy A32 `.essybackup` using an isolated file-backed SQLite database on the host test runner (proving identical Drift/SQLite engine restoration). A full end-to-end in-app SAF restore on a *second* physical test phone is recommended before public release.
2. **Cryptographic Hardening (Section 4):** Replace bespoke HMAC-SHA256-CTR with audited AES-256-GCM and higher KDF work factor before marketing encrypted backups as high-assurance.
3. **Uncommitted Working Tree:** Preserved untouched; no commits or pushes were made.
