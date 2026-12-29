# Essy POS — Phase 4.1: Backup Cryptography Hardening Test Report

**Date:** 2026-12-29  
**Project:** `essy_pos_flutter/` (`v1.0.0+1`, Flutter `3.24.5` / Dart `3.5.4`, Drift Schema **v8**, Skia OpenGL)  
**Target Device:** Samsung Galaxy A32 (`SM-A325F`, MediaTek Helio G80 / Mali-G52 MC2, Android 13, `RF8R51E6SDP`)  
**Tested Release APK:** `build/app/outputs/flutter-apk/app-release.apk` (`60.9 MB`)  
**Final Phase 4.1 Status:** **COMPLETE** *(with documented pure-Dart KDF latency advisory & Dart VM memory-erasure limitation)*

---

## 1. Security Issues Found & Resolved (Stage A → Stages B–E)

| ID | Finding in Phase 4 (v1) | Resolution in Phase 4.1 (v2) |
| --- | --- | --- |
| **CR-01** | Custom `HMAC-SHA256-CTR` stream cipher | Replaced with vetted **`AES-256-GCM`** (`package:cryptography 2.9.0`, `AesGcm.with256bits(nonceLength: 12)`). |
| **CR-02** | `PBKDF2-HMAC-SHA256` at `32,000` iterations | Upgraded to OWASP 2024/2025 minimum **`600,000` iterations** (`256`-bit key, `16`-byte CSPRNG salt via `Random.secure()`), running on a background Dart isolate (`Isolate.run`). |
| **CR-03** | Unauthenticated envelope metadata | Bound canonical header metadata (`format`, `backupVersion`, `schemaVersion`, `appVersion`, `createdAtEpochMs`, `shopId`, `shopName`, `recordCount`, `encrypted`, `cipher`, `kdf`, `iterations`, `salt`, `nonce`) into **AES-256-GCM AAD**. |
| **CR-04** | Derived key buffers not explicitly wiped | Explicit `derivedKeyData.destroy()` + `keyBytesCopy.fillRange(0, len, 0)` in `finally` blocks (with Dart VM GC limitation documented). |
| **CR-05** | Passphrase input controllers retained text | Both `_backupPassphraseController` and `_restorePassphraseController` clear immediately after backup/restore (`phase41_07_v2_saved.png`). |

*Library note:* `cryptography_flutter 2.3.4` was evaluated and removed because it fails to compile against Flutter 3.24.5's `meta 1.15.0` (`@internal` undefined in upstream `cryptography_flutter`). Vetted `cryptography 2.9.0` runs cleanly in a background Dart isolate with zero UI-thread blocking.

---

## 2. Cryptographic Configuration (`backupVersion: 2`)

- **Authenticated Encryption:** `AES-256-GCM` (`256`-bit key, `12`-byte CSPRNG nonce, `16`-byte GCM authentication tag)
- **Key Derivation:** `PBKDF2-HMAC-SHA256`, **`600,000` iterations**, `16`-byte CSPRNG salt (`Random.secure()`)
- **Metadata Authentication:** Canonical JSON AAD passed to `AesGcm.encrypt` and `AesGcm.decrypt`
- **Backward Compatibility:** `backupVersion: 1` (both unencrypted golden v1 backups and legacy v1 encrypted backups) remain safely readable (`isLegacyFormat == true`), never silently rewritten; all new backups use `backupVersion: 2`.
- **PIN Separation:** Existing PBKDF2 PIN authentication (`32000:salt:dk`) is completely untouched; user PINs are never reused automatically as backup passphrases.

---

## 3. Physical Samsung Galaxy A32 Performance & Validation Results (Stage G)

| Measurement | Result |
| --- | --- |
| **PBKDF2 (600,000 iter) + AES-256-GCM Encrypted Backup Creation (Offline, Airplane Mode)** | **`19,224 ms` (~19.2 s)** (non-blocking background isolate; UI spinner remained responsive, 0 ANRs/crashes) |
| **Encrypted Backup Decryption + Isolated Restore (Host VM, 600,000 iter)** | **`20,234 ms` (~20.2 s)** (includes PBKDF2 + AES-GCM + staging SQLite DB validation + atomic restore) |
| **Encrypted v2 Backup File Size** | **`196,039 bytes` (`191.4 KB`)** (`essy_pos_supiri_kade_20261229.essybackup (1)`) |
| **Encrypted v2 Backup SHA-256** | `d1046e30b49e78f85d18ee4838b86614c784c5345c448e66cdff8acc137b1794` |
| **Memory Before Operation (`PID` live)** | **`136.6 MB`** (`139,876 KB` TOTAL PSS) |
| **Peak Memory During Encryption** | **`144.3 MB`** (`147,720 KB` TOTAL PSS; `+7.7 MB` delta) |
| **Isolated Restore Financial & Integrity Verification** | `PRAGMA integrity_check == ok`, `PRAGMA foreign_key_check == 0`, `sales=11`, `products=40`, `salesTotalCents == paymentsTotalCents == 5,749,000` (`Rs. 57,490.00`), `ledgerMismatches == 0` |
| **Tampering & Wrong-Password Tests on Real v2 File** | Wrong password (`invalidPassword`), modified ciphertext, modified GCM tag, modified AAD (`shopName`), and truncated file ALL rejected cleanly without modifying isolated DB |
| **Golden v1 Compatibility (`essy_pos_supiri_kade_20261229.essybackup`)** | Identified as `backupVersion: 1` (`isLegacyFormat == true`), restored cleanly into isolated DB; original file byte-for-byte unchanged (`147,050 bytes`, SHA-256 `1ccb7535796be87d02b70bc6beb9f0dfe62655ee0abc0415239417e1ebf2d358`) |

**Performance Assessment & Evidence-Based Recommendation:**
- `19.2 s` on the MediaTek Helio G80 (pure-Dart 600,000-iteration PBKDF2) is **safe and acceptable for occasional manual daily/weekly encrypted shop backups** because it runs on a background isolate without freezing the UI, and we intentionally did **not** weaken OWASP's `600,000`-iteration minimum.
- **Recommended future optimization (post-pilot):** Add a minimal ~40-line Android Kotlin MethodChannel delegating `PBKDF2WithHmacSHA256` to `javax.crypto.SecretKeyFactory` (or Argon2id FFI) to reduce `19.2 s` to `< 1.0 s` without lowering KDF strength.

**Evidence Screenshots (`scratch/`):**
- `phase41_03_check_unlock.png`, `phase41_04_backup_screen_airplane.png`, `phase41_05_passphrase_field.png`, `phase41_06_saf_v2_dialog.png`, `phase41_07_v2_saved.png`.

---

## 4. Automated Verification Results

| Gate | Command | Result |
| --- | --- | :---: |
| **Formatting** | `dart format` (handwritten Phase 4.1 files) | **PASS** (`0` diffs) |
| **Static Analysis** | `flutter analyze` | **PASS** (`No issues found!`) |
| **Full Test Suite** | `flutter test --reporter compact` | **PASS** (**138 / 138 passed**, including all 18 security checks in `test/features/backup_crypto_hardening_test.dart` and all 9 tests in `test/features/backup_restore_test.dart`) |
| **Release APK Build** | `flutter build apk --release` | **PASS** (`60.9 MB`) |

---

## 5. Remaining Security Limitations

1. **Dart VM Memory Erasure:** Clearing `Uint8List` key buffers reduces exposure window, but Dart `String` passphrases are immutable and garbage-collected; complete physical RAM erasure is not guaranteed by the Dart VM.
2. **In-App Destructive Restore UI:** Isolated restoration was verified on a separate file-backed SQLite database to strictly protect the live `Supiri Kade` shop DB on the Galaxy A32; full in-app SAF restore UI should be exercised on a second dedicated test phone before public release.
3. **Pure-Dart 600k PBKDF2 Latency (~19.2 s on Helio G80):** Acceptable for occasional backups; native Android KDF offload recommended before public release.

---

## 6. Files Changed (Phase 4.1)

- `pubspec.yaml` / `pubspec.lock` *(added `cryptography: ^2.7.0` → `2.9.0`)*
- `lib/features/backup/domain/backup_models.dart`
- `lib/features/backup/data/backup_crypto.dart`
- `lib/features/backup/data/local_backup_service.dart`
- `lib/features/backup/presentation/backup_restore_screen.dart`
- `test/features/backup_restore_test.dart`
- `test/features/backup_crypto_hardening_test.dart` *(new)*
- `docs/PHASE_4_1_CRYPTOGRAPHY_SECURITY_DESIGN.md` *(new)*
- `docs/PHASE_4_1_CRYPTOGRAPHY_TEST_REPORT.md` *(new)*
- `docs/ESSY_POS_RELEASE_READINESS_AUDIT.md`, `docs/ESSY_POS_CONTROLLED_PILOT_READINESS.md`
