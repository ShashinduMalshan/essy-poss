# Essy POS — Phase 4.1: Backup Cryptography Hardening Security Design

**Status:** Stage A Security Audit & Approved Design  
**Target Project:** `essy_pos_flutter/` (`v1.0.0+1`, Flutter `3.24.5` / Dart `3.5.4`, Drift Schema **v8**)  
**Golden Compatibility Fixture:** `galaxy_a32_live_backup.essybackup` (`backupVersion: 1`, `147,050 bytes`, `265 records`, SHA-256 `1ccb7535796be87d...`)

---

## 1. Stage A Audit — Vulnerabilities in Phase 4 (`backupVersion: 1`)

Inspection of `lib/features/backup/data/backup_crypto.dart` and `lib/features/backup/data/local_backup_service.dart` identified five concrete cryptographic weaknesses in the v1 encrypted format:

| # | Finding | Severity | Technical Impact |
| --- | --- | :---: | --- |
| **CR-01** | **Custom stream cipher (`HMAC-SHA256-CTR`) instead of vetted AEAD** | **HIGH** | Bespoke cryptographic constructions lack formal cryptanalytic vetting and hardware acceleration, increasing implementation and side-channel risk. |
| **CR-02** | **Weak offline KDF work factor (`PBKDF2-HMAC-SHA256`, `32,000` iterations)** | **HIGH** | `32,000` iterations is far below the OWASP 2024/2025 minimum of `600,000` iterations for PBKDF2-HMAC-SHA256 (or Argon2id `19 MiB, t=2, p=1`), making a stolen `.essybackup` file vulnerable to fast offline GPU brute-force attacks. |
| **CR-03** | **Unauthenticated envelope metadata (missing AAD)** | **MEDIUM** | In v1, `HMAC-SHA256` authenticates `prefix || salt || iv || ciphertext`, but does **not** authenticate envelope metadata (`format`, `backupVersion`, `schemaVersion`, `shopId`, `shopName`, `createdAtEpochMs`, `kdf` parameters). An attacker could alter metadata fields (e.g., downgrade `schemaVersion` or spoof `shopName` in the pre-decryption header) without breaking the ciphertext MAC. |
| **CR-04** | **No explicit zeroization of derived `Uint8List` key buffers** | **LOW** | `keyMaterial`, `encKey`, and `macKey` remain in heap memory until GC rather than being explicitly overwritten in `finally` blocks (while acknowledging Dart VM GC does not guarantee complete memory erasure). |
| **CR-05** | **Restore passphrase field not cleared after restore** | **LOW** | `_restorePassphraseController` in `backup_restore_screen.dart` retained the entered passphrase until screen disposal instead of clearing immediately after unlock/restore. |

---

## 2. Threat Model for Stolen or Copied `.essybackup` Files

- **Adversary capabilities:** Attacker obtains a copy of `.essybackup` from Downloads, SD card, USB drive, or messaging share, and runs unlimited offline dictionary/GPU brute-force attacks or tampers with ciphertext, authentication tag, nonce, salt, or JSON metadata.
- **Security goals:**
  1. **Confidentiality:** No business data, customer/sales records, or PBKDF2 staff hashes recoverable without the Owner's backup passphrase.
  2. **Integrity & Authenticity:** Any 1-bit modification to ciphertext, tag, nonce, salt, or security-sensitive header metadata is rejected *before* plaintext is accepted or passed to SQLite.
  3. **Domain separation & freshness:** Every encrypted backup uses a fresh CSPRNG 16-byte salt and fresh CSPRNG 12-byte GCM nonce; nonces are never reused with the same derived key.
  4. **Zero PIN coupling:** Account PINs are never reused automatically as backup passphrases, and existing PBKDF2 PIN authentication (`32000:salt:dk`) is completely untouched.

---

## 3. Selected Cryptographic Algorithms & Parameters (`backupVersion: 2`)

### 3.1 Authenticated Encryption: **AES-256-GCM** (via `package:cryptography 2.9.0`)
- **Library:** `cryptography 2.9.0` (`AesGcm.with256bits(nonceLength: 12)`) executed on a background Dart isolate (`Isolate.run`). *Note:* `cryptography_flutter 2.3.4` was removed during build validation due to an upstream `@internal` compilation error against Flutter 3.24.5's `meta 1.15.0`.
- **Key size:** `256` bits (`32` bytes), freshly derived per backup.
- **Nonce (IV):** `96` bits (`12` bytes), generated via `Random.secure()` per backup (standard NIST SP 800-38D GCM nonce length).
- **Authentication tag (MAC):** `128` bits (`16` bytes), verified by AES-GCM *before* plaintext is returned (`SecretBoxAuthenticationError` on wrong key, tampered ciphertext, tampered tag, or tampered AAD).
- **Associated Authenticated Data (AAD):** Canonical UTF-8 JSON of security-sensitive envelope metadata:
  ```json
  {
    "format": "essy_pos_backup",
    "backupVersion": 2,
    "schemaVersion": 8,
    "appVersion": "1.0.0+1",
    "createdAtEpochMs": 1766985600000,
    "shopId": "<uuid>",
    "shopName": "Supiri Kade",
    "recordCount": 265,
    "encrypted": true,
    "cipher": "AES-256-GCM",
    "kdf": "PBKDF2-HMAC-SHA256",
    "kdfParams": {"iterations": 600000, "salt": "<base64url-16B>"},
    "nonce": "<base64url-12B>"
  }
  ```
  Modifying ANY field in the envelope metadata or KDF parameters invalidates the GCM tag immediately!

### 3.2 Key Derivation Function (KDF): **OWASP-Compliant PBKDF2-HMAC-SHA256 (`600,000` iterations)**
- **Evaluation of Argon2id vs PBKDF2-HMAC-SHA256:**
  - `package:cryptography` implements `Argon2id` in pure Dart (not offloaded to native Android C/JNI by `cryptography_flutter`), whereas `PBKDF2-HMAC-SHA256` IS natively offloaded on Android via `javax.crypto.SecretKeyFactory` (`cryptography_flutter`), AND meets the exact **OWASP Password Storage Cheat Sheet minimum of `600,000` iterations** for PBKDF2-HMAC-SHA256 (`bits: 256`, `16`-byte CSPRNG salt).
  - Using native-offloaded `PBKDF2-HMAC-SHA256` (`600,000` iterations) avoids multi-second pure-Dart Argon2id stalls and 19+ MiB Dart heap spikes on budget Android phones (MediaTek Helio G80 / 2–3 GB RAM) while strictly complying with OWASP's `600,000`-iteration floor.
  - Because `kdf` and `kdfParams` are stored in the authenticated envelope, future native Argon2id support can be added seamlessly without breaking v2 compatibility.
  - Performance is benchmarked directly on the physical Samsung Galaxy A32 in Stage G.

---

## 4. Backup Envelope Structure (`backupVersion: 2`)

```json
{
  "format": "essy_pos_backup",
  "backupVersion": 2,
  "schemaVersion": 8,
  "appVersion": "1.0.0+1",
  "createdAtEpochMs": 1766985600000,
  "createdAtColombo": "29 Dec 2026, 11:45 AM",
  "shopId": "<uuid>",
  "shopName": "Supiri Kade",
  "recordCount": 265,
  "tableCounts": {"shops": 1, "...": 0},
  "encrypted": true,
  "sha256": "<hex-sha256-of-canonical-plaintext-payload>",
  "encryption": {
    "cipher": "AES-256-GCM",
    "kdf": "PBKDF2-HMAC-SHA256",
    "iterations": 600000,
    "salt": "<base64url-16-bytes>",
    "nonce": "<base64url-12-bytes>",
    "tag": "<base64url-16-bytes>",
    "ciphertext": "<base64-ciphertext>"
  }
}
```
- When `encrypted == false`, `payload` holds the canonical JSON tables and `sha256` verifies payload integrity (identical structure to v1 for portability).

---

## 5. Backward Compatibility & Migration Strategy (Stage E)

1. **Unencrypted `backupVersion: 1` (including golden `galaxy_a32_live_backup.essybackup`):** Fully readable and restorable without modification. Never silently rewritten.
2. **Legacy encrypted `backupVersion: 1` (`SHA256-CTR-HMAC-SHA256`, `32,000` iterations):** Read-only decryption path retained strictly for `backupVersion == 1` so existing v1 encrypted backups remain recoverable. `BackupPreview.isLegacyFormat` is set to `true` so the UI advises creating a hardened v2 backup after restoring. **New backups NEVER use v1.**
3. **Unknown/future versions (`backupVersion > 2` or `< 1`) or unknown `cipher`/`kdf`:** Rejected immediately with `BackupErrorCode.unsupportedVersion` / `invalidFormat`.

---

## 6. Key, Password & Memory Handling (Stage D)

- Clear `_backupPassphraseController` and `_restorePassphraseController` immediately after backup creation, failed unlock, or restore completion, and on `dispose()`.
- Do not persist passphrases in Riverpod state (`BackupRestoreState` never holds a passphrase field).
- Zero temporary `Uint8List` key/plaintext buffers in `finally` blocks (`buffer.fillRange(0, buffer.length, 0)`).
- **Honest Dart Runtime Limitation:** Dart `String` objects are immutable and garbage-collected; clearing a `Uint8List` reduces exposure window but does **not** guarantee that all copies of passphrases or keys have been physically erased from RAM by the Dart VM or OS.
- Never include passphrases, derived keys, PINs, or decrypted table contents in exceptions, SnackBars, logs, or crash reports.

---

## 7. Testing & Physical Benchmark Strategy (Stages F & G)

- **Automated security suite (`test/features/backup_crypto_hardening_test.dart`):** Covers all 18 required test scenarios (v2 creation, correct decryption, wrong password, modified ciphertext, modified GCM tag, modified AAD metadata, invalid nonce, invalid salt, truncated file, invalid envelope, unsupported algorithm, unsupported version, golden v1 compatibility, unique random salts/nonces, live DB preservation on failure, FK/integrity check on restore, temp file cleanup, zero secret leakage in errors/logs).
- **Physical Galaxy A32 benchmark:** Measure key derivation duration, AES-256-GCM encryption/decryption duration, file size, memory, UI responsiveness, offline SAF encrypted backup creation, and isolated restore validation without modifying live shop data.
