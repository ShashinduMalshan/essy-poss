# Essy POS — Phase 4: Local Backup & Restore Architecture Design

**Status:** Approved Design (Phase 4A)  
**Target Project:** `essy_pos_flutter/` (`v1.0.0+1`, Drift Schema **v8**, SQLite WAL)  
**Dependencies Added:** **None** (uses existing `drift`, `sqlite3`, `crypto`, `path_provider`, `path`, `file_picker`, `flutter_riverpod`, `go_router`)  
**Schema Changes Required:** **None** (remains Drift Schema v8)

---

## 1. Objectives & Threat Model

Protect small Sri Lankan grocery shops running offline-first Essy POS against:
- Phone loss, theft, or hardware failure.
- Accidental application uninstall or OS factory reset.
- Database corruption or failed application updates.
- Device replacement without cloud connectivity.

Core principles:
1. **Zero silent data loss:** Never overwrite the live database with an unvalidated backup.
2. **Offline-first:** 100% functional with Airplane Mode enabled; no cloud dependency required.
3. **Exact financial fidelity:** Preserve all 64-bit integer LKR cents, integer milli-unit quantities, UUIDs, and idempotency keys without floating-point conversion.
4. **OWNER-only access:** Ordinary `CASHIER` and `MANAGER` accounts cannot inspect, create, or restore backups.

---

## 2. Schema Inventory & Table Backup Policy (Drift v8 — 18 Tables)

| # | Table | Policy | Rationale |
| --- | --- | :---: | --- |
| 1 | `shops` | **INCLUDE** | Shop identity, currency (`LKR`), timezone (`Asia/Colombo`), inactivity timeout, `setup_completed`. |
| 2 | `users` | **INCLUDE** | Staff records & PBKDF2-HMAC-SHA256 PIN hashes (never plaintext PINs). Lockout counters are safely cleared on restore so an owner is never locked out. |
| 3 | `shop_members` | **INCLUDE** | Role assignments (`OWNER`, `MANAGER`, `CASHIER`) and active/inactive shop membership. |
| 4 | `devices` | **INCLUDE** | Registered counter/device identifiers referenced by sales, stock movements, and checkout sessions. |
| 5 | `categories` | **INCLUDE** | Product category taxonomy and active status. |
| 6 | `products` | **INCLUDE** | Full catalog: names, SKUs, barcodes, exact integer-cent prices, integer milli-unit stock, min stock, image paths. |
| 7 | `customers` | **INCLUDE** | Shop customer directory. |
| 8 | `sales` | **INCLUDE** | Immutable receipt headers, receipt numbers, `client_transaction_id` idempotency keys, exact cent totals. |
| 9 | `sale_items` | **INCLUDE** | Immutable receipt line-item snapshots (names, unit prices, milli-quantities, line totals). |
| 10 | `sale_refunds` | **INCLUDE** | Refund headers linked to original sales. |
| 11 | `sale_refund_items` | **INCLUDE** | Refund line items. |
| 12 | `payments` | **INCLUDE** | Payment records, tender amounts, change amounts. |
| 13 | `stock_movements` | **INCLUDE** | Append-only inventory ledger with `balance_after_milli` and `client_operation_id`. |
| 14 | `sync_events` | **INCLUDE** | Pending offline sync outbox records. |
| 15 | `device_sync_cursors` | **INCLUDE** | Device sync cursor checkpoints. |
| 16 | `checkout_sessions` | **INCLUDE** | Persistent checkout recovery records. |
| 17 | `cart_draft_items` | **OMIT** | **Documented recovery policy:** In-progress shopping carts are transient counter drafts; restoring stale drafts risks accidentally billing old items to the next customer. |
| 18 | `auth_sessions` | **OMIT** | **Security policy:** Ephemeral local auth sessions are never exported or replayed; operators must re-authenticate with their PIN after a restore. |

---

## 3. Backup File Format Specification (`essy_pos_backup` v1)

Extension: `.essybackup` (UTF-8 JSON envelope, bounded to `50 MB` max).

```json
{
  "format": "essy_pos_backup",
  "backupVersion": 1,
  "schemaVersion": 8,
  "appVersion": "1.0.0+1",
  "createdAtEpochMs": 1766985600000,
  "createdAtColombo": "2026-12-29 10:50:00 +05:30",
  "shopId": "<uuid>",
  "shopName": "Supiri Kade",
  "recordCount": 248,
  "encrypted": false,
  "sha256": "<hex-sha256-of-canonical-payload>",
  "payload": {
    "tables": [
      {
        "name": "shops",
        "columns": ["id", "name", "..."],
        "rows": [[{"t": "s", "v": "..."}, {"t": "i", "v": 13000}, {"t": "n"}]]
      }
    ]
  }
}
```

### Typed Cell Encoding (Zero Precision Loss)
Every SQLite cell is tagged explicitly:
- `{"t": "n"}` → SQL `NULL`
- `{"t": "i", "v": <int>}` → exact 64-bit SQLite `INTEGER` (LKR cents, milli-units, timestamps, booleans)
- `{"t": "r", "v": <double>}` → SQLite `REAL`
- `{"t": "s", "v": "<string>"}` → SQLite `TEXT`
- `{"t": "b", "v": "<base64>"}` → SQLite `BLOB`

### Optional Authenticated Encryption (`encrypted: true`)
When the Owner supplies a backup passphrase (optional, recommended for shared storage/USB):
- **Key Derivation:** PBKDF2-HMAC-SHA256 (`32,000` iterations, `16`-byte CSPRNG salt via `Random.secure()`) deriving a `64`-byte key split into `encKey` (`32` bytes) and `macKey` (`32` bytes).
- **Cipher (Encrypt-then-MAC):** SHA-256-CTR stream cipher with a fresh `16`-byte CSPRNG nonce (`iv`), authenticated by `HMAC-SHA256(macKey, headerContext || salt || iv || ciphertext)`.
- **Verification:** Constant-time MAC comparison runs *before* decryption; an incorrect passphrase or 1-bit tamper fails immediately with `BackupErrorCode.invalidPassword` / `checksumMismatch`.
- **Lost Passphrase Policy:** Passphrases are never stored, logged, or hardcoded. If an Owner forgets an encrypted backup's passphrase, that backup file **cannot be decrypted** (explicitly warned in the UI before enabling encryption).

---

## 4. Consistency, Atomic Export & Safe Restore Architecture

### 4.1 Backup Pipeline (`LocalBackupService.createBackup`)
1. **RBAC Check:** Verify authenticated `OWNER` actor against live `shop_members` (`PosPermission.manageShopSettings`).
2. **Pre-flight DB Health:** Run `PRAGMA integrity_check` (`== "ok"`) and `PRAGMA foreign_key_check` (must return `0` rows). Reject backup of a corrupted DB.
3. **Consistent Snapshot:** Read all 16 tables inside a single SQLite read transaction (`_db.transaction`), preventing torn reads across `sales`/`sale_items`/`stock_movements` during concurrent activity.
4. **Envelope & Checksum:** Build canonical UTF-8 payload, compute SHA-256 checksum (and optional PBKDF2 + Encrypt-then-MAC), serialize JSON envelope.
5. **Atomic File Finalization:** Write to `<tempDir>/essy_backup_<ts>.tmp`, flush, verify read-back SHA-256, and atomically rename to `.essybackup` (or hand verified bytes to Android SAF / `FilePicker.platform.saveFile`).

### 4.2 Safe Restore Pipeline (`LocalBackupService.inspectBackup` + `restoreBackup`)
1. **RBAC Check:** Verify authenticated `OWNER` actor.
2. **Inspect & Validate (Read-Only):**
   - Reject empty, oversized (`> 50 MB`), or malformed JSON files.
   - Verify `format == "essy_pos_backup"`, `backupVersion == 1`, `1 <= schemaVersion <= 8` (reject future/unsupported schema versions).
   - Verify SHA-256 checksum (or PBKDF2 + HMAC-SHA256 if encrypted).
   - Validate all required tables, column compatibility, and shop identity.
   - Return `BackupPreview` (shop name, shop ID, creation time in Asia/Colombo, record count, schema version, SHA-256 fingerprint, encryption status) for explicit Owner confirmation.
3. **Staging Database Verification (Zero Impact on Live DB):**
   - Create a brand-new isolated temporary SQLite database (`EssyPosDatabase.inMemory()` or temp file with `PRAGMA foreign_keys = ON`).
   - Insert all 16 tables in strict topological parent-before-child order.
   - Run `PRAGMA integrity_check`, `PRAGMA foreign_key_check`, and verify at least one active `shops` row and active `OWNER` in `shop_members`.
   - If ANY check fails, abort immediately — the live database is untouched.
4. **Pre-Restore Safety Backup:**
   - Automatically export a safety backup of the current live database to `<appSupport>/backups/safety_pre_restore_<epochMs>.essybackup` before modifying any live rows (when file storage is available).
5. **Serialized Atomic Live Replacement:**
   - Acquire an in-process mutex preventing concurrent backup/restore operations.
   - Re-verify the backup bytes' SHA-256 fingerprint matches the confirmed preview (prevents TOCTOU file swaps).
   - Inside a single atomic SQLite transaction (`_db.transaction`):
     - Delete existing rows in reverse FK order (including clearing transient `cart_draft_items` and `auth_sessions`).
     - Insert all validated rows in forward FK order.
     - Run `PRAGMA foreign_key_check` inside the transaction; throw & roll back if any violation exists.
   - On failure: SQLite rolls back atomically, preserving 100% of original data (plus the on-disk safety backup).
   - On success: Invalidate Riverpod providers and transition cleanly to `/login` so the Owner re-authenticates against the restored credentials.

---

## 5. UI & Localization Architecture (Phase 4D)

- **Route:** `/more/backup-restore` (nested under `/more`, guarded by `PosPermission.manageShopSettings` — OWNER-only).
- **Entry point:** New **Backup & Restore** tile in **More** (visible only to `OWNER`, completely hidden from `CASHIER` and `MANAGER`).
- **Design System:** Kade Emerald (`#0B6E4F`), `#F8FAFC` background, white rounded Material 3 cards, `>= 48dp` touch targets, responsive phone/tablet/desktop layout.
- **Localization:** Uses existing trilingual (`en`, `si`, `ta`) ARB backup strings plus clean structured status cards.

---

## 6. Testing Strategy (Phases 4E & 4F)

- **Automated Suite (`test/features/backup_restore_test.dart`):**
  - Backup: successful backup, empty DB, large DB (500+ products/sales), sales + stock history, checksum validation, corrupted DB rejection, interrupted `.tmp` file recovery, concurrent DB activity.
  - Restore: successful restore, invalid file, tampered/corrupted checksum, wrong encryption passphrase, unsupported schema version (`99`), FK violation rejection, interrupted restore / rollback preserving original DB, shop identity preview, full data completeness.
  - Financial integrity after restore: sale totals, payment totals, receipt numbers, stock balances, stock movement history, sales history, cashier/shop memberships, checkout idempotency (`client_transaction_id`), zero duplicate sales/movements.
- **Physical Galaxy A32 Validation (Phase 4F):**
  - Run against an **isolated test environment / secondary test DB** (never destroying the real `Supiri Kade` shop DB): create backup on Galaxy A32, verify file & checksum, restore into isolated test DB, verify product/sale/receipt/stock history, measure duration/size/memory, and confirm original shop DB remains 100% intact.
