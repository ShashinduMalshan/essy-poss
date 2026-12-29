# Essy POS — Phase 4.2: Full Backup & Restore Workflow Validation Plan

**Status:** Read-Only Inspection Complete (Zero Code Modified)  
**Project Path:** `/mnt/essy-data/essy pos/essy_pos_flutter` (`v1.0.0+1`, Drift Schema **v8**, SQLite WAL)  
**Golden Backups Preserved:**
- v1 unencrypted: `essy_pos_supiri_kade_20261229.essybackup` (`147,050 bytes`, SHA-256 `1ccb7535...`)
- v2 encrypted: `essy_pos_supiri_kade_20261229.essybackup (1)` (`196,039 bytes`, SHA-256 `d1046e30...`)

---

## 1. Read-Only Recovery & Atomicity Audit Findings (Step 2 & Step 6)

Inspection of `local_backup_service.dart`, `backup_crypto.dart`, `backup_providers.dart`, `backup_restore_screen.dart`, `auth_providers.dart`, and `database_connection.dart` verified the core transactional restore path and identified **two concrete recovery/reliability findings**:

| ID | Severity | Location | Finding & Impact | Recommended Fix |
| --- | :---: | --- | --- | --- |
| **REC-01** | **MEDIUM** | `local_backup_service.dart:384-390` | When `createSafetyBackup == true` and `_writePreRestoreSafetyBackup(actor)` fails (e.g., **insufficient storage** or read-only directory), `restoreBackup` currently ignores the `PosError` and proceeds to overwrite the live database without a safety backup. | Abort `restoreBackup` with `BackupErrorCode.storageError` if `createSafetyBackup == true` and the safety backup cannot be written & SHA-256 verified. |
| **REC-02** | **MEDIUM** | `backup_providers.dart:352-355` + `auth_providers.dart:631-645` | After a **cross-shop** restore, `confirmAndRestore` calls `authSessionControllerProvider.notifier.logout()`, which preserves the *previous* `state.shopId` and `state.deviceId` in `AuthSessionControllerState` until the next `restoreSession()`. On `/login`, the restored shop's cashiers may not resolve until app restart. | After `logout()`, call `await ref.read(authSessionControllerProvider.notifier).restoreSession()` (or reset `shopId`/`deviceId` and re-read from SQLite) so `/login` immediately binds to the restored shop. |

### Verified Recovery & Atomicity Guarantees
- **Open SQLite safety (No raw file-swap races):** Live restore executes inside a single serialized Drift/SQLite transaction (`_db.transaction`) rather than unlinking/renaming an open `.db`/`.db-wal`/`.db-shm` file under the active `NativeDatabase.createInBackground` isolate.
- **Process termination / mid-restore interruption:** Because all deletes and inserts run inside one WAL transaction, an OS kill or power loss before `COMMIT` rolls back cleanly on next SQLite open, leaving 100% of pre-restore data intact.
- **Staging validation before live writes:** Every restore first loads all 16 tables into a brand-new isolated SQLite database (`EssyPosDatabase.inMemory()` with `PRAGMA foreign_keys = ON`) and verifies `PRAGMA integrity_check == 'ok'`, `PRAGMA foreign_key_check == 0`, and active `OWNER` presence before touching the live DB.
- **TOCTOU protection:** `restoreBackup` re-computes `SHA-256` on the full file bytes and compares in constant time against the preview's `expectedFingerprint`.
- **Transient session hygiene:** `cart_draft_items` and `auth_sessions` are cleared atomically during restore; operators must re-authenticate with their PIN.

---

## 2. Isolated End-to-End UI Restore Validation Plan (Steps 3–5)

### 2.1 Isolated Test Environment (Zero Touch to Live `Supiri Kade` DB)
Construct a dedicated isolated test shop (`"Kandy Spice Mart"`) with:
- 3 categories, 6 products with distinct stock quantities (`PCS`, `KG`, `L`).
- 2 staff members (`OWNER` + `CASHIER`), 1 device.
- 3 completed atomic cash sales (`sale_items`, `payments`, `stock_movements`, unique `client_transaction_id`s).
- Export a hardened **v2 encrypted backup** (`AES-256-GCM` + `PBKDF2-HMAC-SHA256` + AAD) via `BackupRestoreScreen`.
- Mutate the isolated DB after backup (rename shop, edit product price/stock, add a post-backup sale) so restoration is unambiguously observable.

### 2.2 Full User-Facing Restore Workflow (Widget + Isolated SQLite Integration Test)
Using the real `BackupRestoreScreen` + `BackupRestoreController` + `LocalBackupService` against the isolated DB:
1. Open `/more/backup-restore` as `OWNER`.
2. Tap **Select Backup File** (mocked `BackupFileGateway` returning the real v2 encrypted bytes).
3. Verify `requiresPassphrase == true` and passphrase field renders.
4. Enter passphrase and tap **Verify Passphrase**.
5. Verify `backup_preview_card` displays Shop Name, Created Date (`Asia/Colombo`), Backup v2 / Schema v8, Record Count, and `SHA-256 & Schema Verified` badge.
6. Tap **Restore Data** → verify explicit confirmation dialog (`backupRestoreConfirmationTitle`).
7. Confirm restore → verify staging validation, pre-restore safety backup creation, atomic live replacement, provider invalidation, and clean transition to `/login`.
8. Re-open / inspect the restored isolated DB: verify exact pre-mutation shop name, product count, stock balances, ledger parity (`0` mismatches), sales & payment totals, and Owner/Cashier memberships.

### 2.3 Failure Scenarios Matrix (All 11 Required Cases)
Test through the full `BackupRestoreController` / `BackupRestoreScreen` UI workflow:
1. **Incorrect password** → error banner shown, passphrase prompt stays available, live DB unchanged.
2. **Unsupported backup version (`v99`)** → error banner shown, selection cleared, live DB unchanged.
3. **Invalid non-JSON backup file** → error banner shown, live DB unchanged.
4. **Truncated encrypted backup** → error banner shown, live DB unchanged.
5. **Modified ciphertext (1-bit flip)** → error banner shown, live DB unchanged.
6. **Modified GCM authentication tag (1-bit flip)** → error banner shown, live DB unchanged.
7. **Insufficient storage during safety backup** → restore aborts cleanly (`REC-01`), live DB unchanged, no `.tmp` left behind.
8. **User cancellation** (cancel SAF picker AND cancel confirmation dialog) → clean recovery, live DB unchanged.
9. **SAF permission failure** (`FileGateway` throws exception) → error banner shown, `isWorking` resets to `false`, UI remains usable.
10. **Database / FK validation failure inside backup** → staging DB rejects, live DB unchanged.
11. **Application interruption / transaction failure during restore** → SQLite rolls back atomically, pre-restore safety backup remains on disk, live DB unchanged.

---

## 3. Non-Destructive Physical Galaxy A32 UI Validation Plan (Step 8)

**Strictly non-destructive** (never tap final Restore Confirm on the live `Supiri Kade` shop):
1. Open **More → Local Backup and Restore** as Owner on Galaxy A32.
2. Tap **Select Backup File** → pick the v2 encrypted backup via Android SAF → measure file selection duration.
3. Enter incorrect passphrase → measure rejection duration & verify error banner.
4. Enter correct passphrase → measure decryption & validation duration, capture verified preview card screenshot, and measure memory.
5. Tap **Restore Data** → verify confirmation dialog renders cleanly → tap **Cancel** → verify clean recovery and confirm `Supiri Kade` live DB is 100% untouched.
6. Record limitation: full destructive in-app SAF restore on a *second* physical device remains pending unless a second dedicated test phone is provided.
