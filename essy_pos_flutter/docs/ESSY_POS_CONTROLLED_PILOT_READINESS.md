# Essy POS — Controlled Real-Shop Pilot Operational Reliability Audit

**Audit Type:** Read-Only Operational Reliability & Pilot Readiness Audit  
**Date:** 2026-12-29  
**Project Directory:** `essy_pos_flutter/` *(original Kotlin reference project `app/` preserved untouched)*  
**Target Device Tested:** Samsung Galaxy A32 (`SM-A325F`, MediaTek Helio G80 / Mali-G52 MC2, Android 13, 1080×2400 @ 90 Hz)  
**Final Engineering Decision:** **CONTROLLED PILOT READY WITH RESTRICTIONS** *(Not public-release ready)*

---

## 1. Project Snapshot, Architecture & Version (Phase 1)

| Property | Verified Value |
| --- | --- |
| **Application Name / Version** | `essy_pos_flutter` `1.0.0+1` (`versionName=1.0.0`, `versionCode=1`) |
| **Flutter / Dart SDK** | Flutter `3.24.5` / Dart `3.5.4` |
| **State & Routing** | Riverpod `2.6.1`, GoRouter `14.8.1` (`StatefulShellRoute.indexedStack`) |
| **Persistence** | Drift `2.23.1` / SQLite, **Schema v8** (`PRAGMA foreign_keys = ON`, `WAL`, `synchronous = NORMAL`, `temp_store = MEMORY`, `cache_size = -2000`) |
| **Rendering Engine** | Skia OpenGL (retained; Impeller Vulkan rejected after Step 5 Mali-G52 experiment) |
| **Git Branch / HEAD** | `main` @ `fcde70c` (*Phase 3B-3.1: Close final audit findings*) |
| **Working Tree** | **61 modified (`M`)** + **18 untracked (`??`)** files/directories (all preserved untouched; includes UI redesign, v8 image catalog, Steps 1–3 perf fixes, `DEF-PILOT-01/02`, `OBS-PILOT-03`, tests, audit docs, and 2 stray untracked debug dumps: `essy_errors.txt`, `essy_gfxinfo.txt`) |
| **Automated Quality Gates** | `flutter analyze`: **0 issues** \| `flutter test`: **124 / 124 passed** \| `app-release.apk`: **60.2 MB** |

---

## 2. Database & Data Integrity Audit (Phase 2)

| # | Integrity Requirement | Status | Implementation & Verification Evidence |
| --- | --- | :---: | --- |
| 1 | **Sales & sale items transactionally consistent** | **PASS** | `DriftCheckoutRepository.completeCashSale` wraps sale header, sale items, payment, stock decrement, stock movements, sync outbox, and cart clear in a single Drift SQLite transaction; verified by `atomic_cash_checkout_test.dart`. |
| 2 | **Stock movements match stock changes** | **PASS** | Append-only `stock_movements` ledger (`OPENING_STOCK`, `PURCHASE_RECEIVED`, `MANUAL_ADJUSTMENT_IN/OUT`, `DAMAGED`, `EXPIRED`, `SALE`, `SALE_RETURN` ready); conditional SQL updates verify `current_stock_milli >= qty` inside the transaction (`inventory_ledger_repository_test.dart`, `inventory_audit_verification_test.dart`). |
| 3 | **Checkout retries cannot create duplicate sales** | **PASS** | Database-level `UNIQUE(client_transaction_id)` + persistent `checkout_sessions` table recovers committed receipts across crashes/restarts without creating duplicate sales (`checkout_reliability_patch_test.dart`, `checkout_edge_cases_audit_test.dart`). |
| 4 | **Cart data isolated by shop, cashier & device** | **PASS** | `cart_draft_items` scoped strictly by `(shop_id, cashier_id, device_id, product_id)` and queried with shop-scoped `LEFT JOIN products` (`persistent_cart_repository_test.dart` + Galaxy A32 bidirectional round-trip screenshots `auth_val_19`, `auth_val_22`, `auth_val_23`). |
| 5 | **Inactive / missing products cannot be sold** | **PASS** | Cart marks inactive (`productInactive`) and missing (`productMissing`) rows unavailable and blocks `isReadyForCheckout`; checkout transaction independently re-validates product existence and active status (`cart_stock_availability_warning_test.dart`, `checkout_edge_cases_audit_test.dart`). |
| 6 | **Insufficient stock prevents checkout** | **PASS** | Early in-cart `NOT ENOUGH STOCK` warning (`OBS-PILOT-03`) blocks UI checkout CTA without silently mutating quantities; authoritative SQL conditional decrement remains enforced inside checkout transaction (`cart_stock_availability_warning_test.dart` + `obs_pilot_03_05_stock_warning_29_vs_16.png`). |
| 7 | **Deactivated cashiers cannot authenticate** | **PASS** | `DriftAuthRepository` validates active user and active `shop_members` row inside transaction; shop-scoped deactivation preserves historical sales (`auth_rbac_and_cashiers_test.dart`, `security_hardening_3b11_test.dart`, `auth_val_29`/`auth_val_30`). |
| 8 | **Foreign keys & constraints effective** | **PASS** | `PRAGMA foreign_keys = ON` executed in `beforeOpen` on every SQLite connection (`essy_pos_database.dart:155`); verified by `database_foundation_and_migration_test.dart`. |
| 9 | **Application restart does not corrupt persistent data** | **PASS** | WAL mode + atomic transactions + file-backed close/reopen tests (`database_foundation_and_migration_test.dart`, `checkout_edge_cases_audit_test.dart`) + cold-start recovery on Galaxy A32 (`auth_val_01_initial.png`). |

**Data-Integrity Observation:** `PRAGMA synchronous = NORMAL` in WAL mode is standard for Android mobile SQLite (safe against app crashes; only a sudden full-device power loss before OS flush can roll back the last uncommitted WAL frame). No silent corruption risk was identified.

---

## 3. Backup & Restore Readiness (Phase 3) — **HIGH RISK (NOT IMPLEMENTED)**

| # | Backup / Restore Question | Audit Finding |
| --- | --- | --- |
| 1 | Does backup functionality currently exist in Flutter? | **NO.** Only trilingual ARB strings (`app_en.arb`, `app_si.arb`, `app_ta.arb`) were ported from the Kotlin reference (`app/src/main/java/lk/essypos/app/data/backup/LocalBackupManager.kt`). No Dart backup service or UI exists in `essy_pos_flutter/lib/`. |
| 2 | Are DB files, attachments & metadata included? | **NO** (not implemented). |
| 3 | Are backup files protected appropriately? | **NO** (not implemented). |
| 4 | Does restore validate before replacing data? | **NO** (not implemented). |
| 5 | Can interrupted backup/restore corrupt data? | **N/A** (not implemented — must be designed transactionally/atomically before shipping). |
| 6 | Does backup preserve sales, stock, products, categories, cashiers? | **NO** (not implemented). |

**Operational Impact:** If a pilot shop's phone is lost, damaged, factory-reset, or the app is uninstalled, **100% of local shop records (products, sales, stock ledger, cashiers) are permanently lost** because cloud sync is not yet active.

**Required Backup & Restore Design (Port of Kotlin `LocalBackupManager`):**
1. **Portable Versioned Archive / JSON Snapshot:** Include `backup_format_version`, `schema_version` (`8`), `created_at_epoch_ms`, `shop_id`, SHA-256 integrity checksum, and full UUID-preserving dumps of `shops`, `users`, `shop_members`, `devices`, `categories`, `products`, `sales`, `sale_items`, `payments`, `stock_movements`, `sync_events` (excluding transient `auth_sessions` / plaintext PINs; preserving PBKDF2 hashes).
2. **Atomic Export via Android SAF (`file_picker`):** Write to a temporary staging file first, verify checksum, then stream to user-selected SAF URI (never write partial files in place).
3. **Validated Atomic Restore:** Parse and verify format version, schema compatibility, SHA-256 checksum, and foreign-key integrity *before* touching live tables; show confirmation summary (shop name, record count, timestamp); execute inside a staging copy or single SQLite transaction so any failure leaves the original database untouched.
4. **Access Control:** OWNER-only under **More → Backup & Restore**, with an explicit warning if backups are unencrypted (or optional passphrase-based AES-GCM encryption).

---

## 4. Authentication Endurance Results (Phase 4 — Physical Galaxy A32)

**Tested Binary:** `app-release.apk` (`v1.0.0`, Skia OpenGL, `PID 19450`)  
**Method:** 5 consecutive manual Lock → Owner PIN Unlock cycles performed directly on the phone by the authorized owner (2026-12-29), building on the 10/10 Authentication & RBAC physical-device validation completed immediately prior.

| Metric | Before 5 Lock/Unlock Cycles | After 5 Lock/Unlock Cycles | Delta / Assessment |
| --- | ---: | ---: | --- |
| **Process PID** | `19450` | `19450` | **PASS** (zero restarts/crashes) |
| **TOTAL PSS** | `188.4 MB` (`192,954 KB`) | `199.0 MB` (`203,751 KB`) | `+10.5 MB` (Graphics cache) |
| **Java Heap** | `2.4 MB` (`2,456 KB`) | `4.3 MB` (`4,412 KB`) | Healthy |
| **Native Heap** | `39.0 MB` (`39,964 KB`) | `36.8 MB` (`37,712 KB`) | `-2.2 MB` (zero native/SQLite leak) |
| **Graphics** | `92.1 MB` (`94,282 KB`) | `111.6 MB` (`114,290 KB`) | Bounded Skia texture cache |
| **Views / Activities / AppContexts** | `8` / `1` / `5` | `8` / `1` / `5` | **PASS** (zero Android leak) |
| **Logcat (`FATAL`/`ANR`/`E/flutter`/`SQLiteException`)** | `0` | `0` | **PASS** |
| **Owner Session & Cart Integrity** | `Shasidu Malshan`, `Cart (1) Rs. 130.00` | `Shasidu Malshan`, `Cart (1) Rs. 130.00` | **PASS** (`auth_endurance_post_5cycles.png`) |

**Prior Session Auth/RBAC & Isolation Evidence (Same APK, 2026-12-29):**
- 10/10 checks **PASS**: Owner login (`auth_val_18`), 5-attempt lockout `29s` (`auth_val_11`), Owner cashier create/deactivate (`auth_val_09`, `auth_val_29`, `auth_val_30`), Cashier login (`auth_val_12`, `auth_val_21`), Cashier RBAC restrictions on More & Sales (`auth_val_13`, `auth_val_14`), manual lock (`auth_val_05`), automatic 5-min inactivity lock (`auth_val_01`), PIN unlock (`auth_val_02`), and bidirectional Owner ↔ Cashier cart persistence & isolation (`auth_val_19`, `auth_val_22`, `auth_val_23`).

---

## 5. Operational Reliability Review — 15 Core Workflows (Phase 5)

| # | Operational Workflow | Automated Tests | Physical Galaxy A32 (`app-release.apk`) | Notes / Evidence |
| --- | --- | :---: | :---: | --- |
| 1 | Open app after cold start | **PASS** | **PASS** | Cold start `738–1,340 ms`, restores locked or authenticated session cleanly (`auth_val_01_initial.png`). |
| 2 | Sign in and open Sell | **PASS** | **PASS** | Owner & Cashier PIN login verified (`auth_val_18`, `auth_val_12`). |
| 3 | Search for products | **PASS** | **PASS** | 5,000-SKU indexed benchmark (`1.6–4.7 ms`) + live `"milk"` search & category filters (`pilot_04b`). |
| 4 | Add and remove products | **PASS** | **PASS** | 10-item & 26-item carts + clear/remove verified (`pilot_02`, `pilot_04b`, `obs_pilot_03_06`). |
| 5 | Change quantities | **PASS** | **PASS** | `+`/`-` steppers, exact quantity dialog (`29` vs `16`), one-tap `Use 16 pcs` (`obs_pilot_03_05`, `obs_pilot_03_06`). |
| 6 | Receive stock | **PASS** | **NOT TESTED** *(write flow)* | Covered by `inventory_ledger_repository_test.dart` & `inventory_ui_widget_test.dart`; Stock overview verified on device (`auth_val_25_sanity_stock.png`), but live physical-device Receive Stock submission was not executed in this audit. |
| 7 | Adjust stock | **PASS** | **NOT TESTED** *(write flow)* | Covered by automated repository/UI tests; live physical-device Stock Adjustment submission was not executed in this audit. |
| 8 | Inspect stock history | **PASS** | **NOT TESTED** *(screen)* | Covered by automated ledger & widget tests; Stock History sub-screen not opened on device during this audit. |
| 9 | Complete a cash sale | **PASS** | **PASS** | Online & Airplane Mode cash sales completed (`pilot_06`, `pilot_07`, `pilot_fix_01`, `pilot_fix_02b`). |
| 10 | Inspect the receipt | **PASS** | **PASS** | Immutable receipt detail & `+ Next Customer` return verified (`pilot_06`, `pilot_07`, `pilot_fix_02b`). |
| 11 | Inspect sales history | **PASS** | **PASS** | Daily net sales, hourly trend, recent receipts, and RBAC cashier scoping verified (`pilot_08`, `auth_val_14`). |
| 12 | Switch cashier | **PASS** | **PASS** | Full Owner ↔ Cashier round-trip verified (`auth_val_12`–`auth_val_23`). |
| 13 | Lock and unlock | **PASS** | **PASS** | Manual lock, 5-min inactivity lock, and 5× consecutive lock/unlock endurance verified (`auth_endurance_post_5cycles.png`). |
| 14 | Restart the application | **PASS** | **PASS** | Verified via APK reinstall / cold launch preserving shop, products, sales, and session state (`auth_val_01_initial.png`). |
| 15 | Continue working offline | **PASS** | **PASS** | Full Airplane Mode cash checkout, receipt generation, and Sales History persistence verified (`pilot_07`, `pilot_08`). |

---

## 6. Low-Memory Readiness Review (Phase 6)

- **Bounded Queries & Lists:** **GOOD.**
  - Sell catalog (`product_providers.dart:155`): `limit: 80`; Product search (`drift_product_repository.dart`): `limit.clamp(1, 250)`.
  - Inventory list (`inventory_providers.dart:98`): `limit: 200`.
  - Sales history (`drift_checkout_repository.dart`): SQL `WHERE` RBAC filter applied before `LIMIT`/`OFFSET` (default `50`).
  - SQLite cache bounded to ~2 MB (`PRAGMA cache_size = -2000`).
- **Streams, Timers & Rebuild Isolation:** **GOOD.**
  - `_lockoutTimer` timers in `cashier_login_screen.dart` and `pin_lock_screen.dart` are cancelled in `dispose()` and on auth transitions.
  - Step 1 cart rebuild isolation keeps `_ProductCardCartControl` subscribed only to its own `productId` quantity; zero redundant catalog stream recreation (`freeze_and_stream_stability_regression_test.dart`).
- **Image & Graphics Cache Finding (`MEDIUM` Risk):**
  - `ProductVisualBadge` properly sets `cacheWidth` / `cacheHeight` (`product_visual_badge.dart:102,117`), and Steps 2–3 eliminated redundant card clipping and heavy blur shadows.
  - **However**, `main.dart` does not cap `PaintingBinding.instance.imageCache.maximumSizeBytes` (defaults to `100 MB`). During the 20-minute Galaxy A32 endurance soak, TOTAL PSS rose from `141 MB` to `273 MB` and plateaued at `260–264 MB` (`Graphics ~155 MB`, `GL mtrack 136.5 MB`).
  - **Honest Limit:** Low-RAM (`2–3 GB`) physical Android phones have **NOT** been tested; low-RAM compatibility is **not claimed** until measured on an actual 2–3 GB device.

---

## 7. Risk Register, Evidence & Corrective Actions (Phase 7)

| ID | Risk / Finding | Severity | Status | Recommended Corrective Action |
| --- | --- | :---: | :---: | --- |
| **RISK-01** | **Local Backup & Restore** (Phase 4 & Phase 4.1 hardened `AES-256-GCM + AAD + 600k PBKDF2` implemented & verified on Galaxy A32) | **LOW** *(mitigated from HIGH)* | Verified (`138/138` tests + Galaxy A32 SAF backup & isolated restore) | Offline unencrypted v1 (`143.6 KB`) and hardened encrypted v2 (`191.4 KB`, `19.2 s` on Helio G80) backups verified via Android SAF + isolated restore (`docs/PHASE_4_1_CRYPTOGRAPHY_TEST_REPORT.md`). |
| **RISK-02** | **Android Release APK signed with `signingConfigs.debug`** (`android/app/build.gradle`) | **HIGH** *(for public release)* / **LOW** *(controlled sideload pilot)* | Open | Configure an external release keystore (outside git) and build `--split-per-abi` APKs or AAB before public distribution. |
| **RISK-03** | **Low-RAM (2–3 GB) device memory unverified & `imageCache` untuned** (`~264 MB` PSS plateau on Galaxy A32) | **MEDIUM** | Open | Cap `PaintingBinding.instance.imageCache.maximumSizeBytes` (e.g. `32–48 MB`) and test a 20-minute soak on a 2–3 GB RAM Android device. |
| **RISK-04** | **Stock write flows (Receive Stock, Adjust Stock, Stock History) not physically exercised on device** | **MEDIUM** | Open | Perform 1 manual Receive Stock, 1 Stock Adjustment, and Stock History verification on Galaxy A32 before pilot day 1. |
| **RISK-05** | **61 modified + 18 untracked files uncommitted** (including 2 stray debug files: `essy_errors.txt`, `essy_gfxinfo.txt`) | **MEDIUM** | Open | Review diff, remove stray debug text dumps, and commit/tag a reproducible pilot release commit before deploying to any shop. |
| **RISK-06** | **Cosmetic `"Phase 1 Foundation Placeholder"` badge on More screen** (`auth_val_03`, `auth_val_13`) | **LOW** | Open | Remove placeholder badge copy on the More tab before broader pilot / release. |

**Key Physical-Device Evidence Filenames (`scratch/`):**
- Auth & RBAC (10/10): `auth_val_01_initial.png`, `auth_val_02_owner_unlocked.png`, `auth_val_04_owner_cashiers.png`, `auth_val_05_manual_lock.png`, `auth_val_09_cashier_created.png`, `auth_val_11_lockout.png`, `auth_val_12_cashier_sell.png`, `auth_val_13_cashier_more_rbac.png`, `auth_val_14_cashier_sales_rbac.png`, `auth_val_18_owner_sell_recovered.png`, `auth_val_19_owner_cart_recovered.png`, `auth_val_21_cashier_sell_recovered.png`, `auth_val_22_cashier_cart_recovered.png`, `auth_val_23_owner_final_sell.png`, `auth_val_29_active_after_cleanup.png`, `auth_val_30_inactive_confirmed.png`.
- Auth Endurance (5× Lock/Unlock): `auth_endurance_post_5cycles.png` (`PID 19450`, `188.4 → 199.0 MB` PSS, `0` errors).
- 20-Min Endurance Soak: `endurance_20min/memory_snapshots.csv`, `screen_t10m.png`, `screen_t20m.png`.
- Checkout, Offline & Stock Warning: `pilot_06_receipt_online.png`, `pilot_07_receipt_airplane_mode_verified.png`, `pilot_fix_01_keypad_unclipped.png`, `pilot_fix_02b_after_next_customer.png`, `obs_pilot_03_05_stock_warning_29_vs_16.png`, `obs_pilot_03_06_after_use_available.png`.

---

## 8. Final Engineering Decision

### Decision: **CONTROLLED PILOT READY WITH RESTRICTIONS**

**Justification:** Core POS billing, atomic offline cash checkout, integer LKR/milli-unit accounting, insufficient-stock prevention (`OBS-PILOT-03`), 20-minute continuous stability, 10/10 physical Authentication/RBAC/cart-isolation checks, and 5× manual lock/unlock endurance all **passed** on the Samsung Galaxy A32 with zero crashes or data-integrity failures. However, **Local Backup & Restore is not yet implemented in Flutter (`RISK-01`, HIGH)**, stock-receiving/adjustment UI writes have not yet been physically exercised on-device (`RISK-04`), and 2–3 GB low-RAM phones remain untested (`RISK-03`).

**Mandatory Pilot Restrictions (Until Risks Are Closed):**
1. Deploy only to a **single supervised pilot shop** on a `>= 4 GB RAM` Android device (e.g., Galaxy A32).
2. Maintain a **daily parallel paper sales summary** until Flutter Local Backup & Restore (`RISK-01`) is implemented and restore-tested.
3. Complete the quick physical-device Receive Stock / Adjust Stock / Stock History check (`RISK-04`) and tag a clean Git release commit (`RISK-05`) before pilot day 1.

---

## 9. Phase 4.2 Update — Local Backup & Restore Validation (2026-12-29)

- **`RISK-01` Status Updated: MITIGATED (Closed for Controlled Pilot)** — Offline-first OWNER-only Local Backup & Restore (`backupVersion: 2`, `AES-256-GCM` + AAD + `PBKDF2-HMAC-SHA256` 600,000 iterations, backward-compatible with `v1`) is implemented, hardened (`REC-01` safety-backup abort on full storage; `REC-02` immediate post-restore auth shop/device re-bind), and verified across **140 / 140** automated tests (`flutter analyze`: **0 issues**, Release APK `60.9 MB`).
- **Physical Galaxy A32 Verification (Non-Destructive):** Verified Android SAF cancel recovery, v2 encrypted backup selection, wrong-passphrase rejection, valid decryption & preview (`265` records, `191.4 KB`), confirmation dialog cancel recovery, and 100% live `Supiri Kade` preservation (`90.9 → 163.6 MB` PSS, `0` crashes/ANRs/exceptions). Full details in [PHASE_4_2_RESTORE_VALIDATION_REPORT.md](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/docs/PHASE_4_2_RESTORE_VALIDATION_REPORT.md).
- **Remaining Physical Limitation:** Destructive live-overwrite restore through Android SAF should be exercised once on a secondary/disposable Android device before expanding beyond the controlled pilot.
- **Remaining Open Pilot Items:** `RISK-02` (production signing key for public distribution), `RISK-03` (2–3 GB low-RAM device verification), `RISK-04` (physical stock write UI check), `RISK-05` (review & commit working tree), `RISK-06` (remove `"Phase 1 Foundation Placeholder"` More badge).
- **Phase 4.3 Security & Reliability Audit Addendum (2026-12-29):** Closed 7 additional backup/restore hardening findings (`SEC-43-01..03`, `REL-43-01..03`, `REL-43-05`), expanded automated coverage to **144 / 144** passing tests (including 1,822-record WAL/600k PBKDF2 benchmark), rebuilt `60.9 MB` Release APK, and verified non-destructive SAF corrupted-file rejection and background/resume on Galaxy A32 (`90.1 → 98.6 MB` PSS, `0` logcat errors). See [PHASE_4_3_SECURITY_RELIABILITY_AUDIT.md](file:///mnt/essy-data/essy%20pos/essy_pos_flutter/docs/PHASE_4_3_SECURITY_RELIABILITY_AUDIT.md).
