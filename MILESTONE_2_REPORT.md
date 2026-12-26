# Milestone 2 — Engineering & Verification Report

## 1. Executive Summary
Milestone 2 transforms **Essy POS** into a complete offline-first grocery POS candidate ready for controlled shop trials on Android devices, while preserving all Milestone 1 architecture, Material 3 design tokens, and existing passing tests.

> **Distribution Status**: The generated `app-release-unsigned.apk` (`2,298,940` bytes / `2.19 MiB`) is shrunk and optimized with R8, **but is unsigned** and therefore **must not be used for public distribution** until signed with a production keystore (see [README.md](README.md#production-release-signing-guide)) and validated on physical target hardware.

---

## 2. Features Implemented

1. **Local Backup and Restore (`More > Settings`)**:
   - Exports all **16 Room business tables** (`shops`, `users`, `shop_members`, `devices`, `categories`, `customers`, `products`, `sales`, `sale_items`, `sale_refunds`, `sale_refund_items`, `payments`, `stock_movements`, `sync_events`, `device_sync_cursors`, `cart_draft_items`) to a portable typed JSON envelope via Android Storage Access Framework (`CreateDocument` / `OpenDocument`) with zero Google Drive dependency.
   - Preserves all UUID primary/foreign keys, records `backupVersion` (`1`), `databaseVersion` (`2`), `createdAtEpochMs`, and canonical `SHA-256` integrity checksum, and remains backward-compatible with `databaseVersion = 1` (14-table) backups.
   - Validates imports inside an isolated in-memory `SQLiteDatabase` staging instance (`PRAGMA foreign_keys = ON` + `PRAGMA foreign_key_check`) before touching live data, enforces `UserRole.OWNER` authorization, verifies TOCTOU file fingerprint continuity after preview confirmation, and supports both same-shop restore and explicit Owner-confirmed fresh-device/reinstall recovery.
   - Introduces `BackupStorageDestination` (`SafUriBackupDestination`) so optional encrypted cloud backup can be plugged in later without rewriting backup validation logic.
2. **Real-Time Offline Camera Barcode Scanning**:
   - Evaluated **ZXing Core (`3.5.3`) vs. ML Kit Barcode Scanning**: selected pure-JVM `com.google.zxing:core:3.5.3` + **CameraX (`1.4.1`)** because it runs 100% offline immediately with zero Google Play Services dependency and keeps the entire R8-minified release APK at **`2.19 MiB`**.
   - Implemented `BarcodeScannerDialog` + `CameraBarcodeAnalyzer` + `GroceryBarcodeDecoder` + `BarcodeScanDeduplicator`:
     - Live `PreviewView` viewfinder + flashlight (torch) toggle.
     - Automatic decoding of `EAN-13`, `EAN-8`, `UPC-A`, `UPC-E`, and `Code 128` from CameraX YUV_420_888 luminance planes off the main thread, including 90-degree portrait orientation fallback.
     - 2,000 ms duplicate-scan cooldown while the same barcode remains visible, with instant acceptance of distinct consecutive barcodes.
     - Mandatory `finally { image.close() }` on every frame and `DisposableEffect` camera unbinding + executor shutdown when closed.
     - Graceful handling of camera permission denial and camera-less devices, immediate add-to-cart on product match, and one-tap **Create Product** flow when an unknown barcode is scanned.
3. **Product Editing, Activation/Deactivation & RBAC**:
   - Authorized users (`OWNER` / `MANAGER`) can edit product `name`, `barcode` (with shop-wide uniqueness check and integrated camera barcode scan button), `sellingPrice`, `costPrice`, `category`, `unitType`, and `minStockLevel`, and toggle `Activate` / `Deactivate`.
   - Deactivating a product preserves all historical `sale_items` and `stock_movements` references, hides the item from billing, removes it from unbilled cart drafts, and updates reactive Room `Flow` lists immediately.
4. **Safe Partial & Full Sale Refunds / Reversals**:
   - Added append-only `sale_refunds` and `sale_refund_items` tables (`MIGRATION_1_2`) plus `SaleStatus.PARTIALLY_REFUNDED`.
   - Authorized users (`OWNER` / `MANAGER`; blocked for `CASHIER`) can search receipts in `Sales`, inspect original items and remaining refundable quantities, enter a mandatory refund reason, perform partial or full refunds, optionally return items to sellable inventory (`StockMovementType.CUSTOMER_RETURN`), and record `SyncOperation.REVERSE` outbox events.
   - Strictly prevents refunding more than the remaining unrefunded quantity and updates today's Net Sales & Refunds summary immediately.
5. **Complete English, Sinhala (`සිංහල`) & Tamil (`தமிழ்`) Localization**:
   - Externalized all visible UI strings into `res/values/strings.xml`, `res/values-si/strings.xml`, and `res/values-ta/strings.xml`.
   - Added `LocalePreferenceManager` and an instant language selector (`English` / `සිංහල` / `தமிழ்`) under `More` using wrap-friendly `FlowRow` and flexible `heightIn(min = ...)` touch containers.

---

## 3. Files Created or Modified

- **Build & Configuration**:
  - `gradle/libs.versions.toml`, `app/build.gradle.kts`
- **Core (Barcode, Locale, Security)**:
  - `app/src/main/java/lk/essypos/app/core/barcode/CameraBarcodeAnalyzer.kt` *(new)*
  - `app/src/main/java/lk/essypos/app/core/locale/LocalePreferenceManager.kt` *(new)*
- **Data & Backup Layer**:
  - `app/src/main/java/lk/essypos/app/data/backup/LocalBackupManager.kt` *(hardened with `BackupStorageDestination`, v1/v2 table support, cross-shop owner restore, cache invalidation)*
  - `app/src/main/java/lk/essypos/app/data/local/entity/PosEntities.kt` *(added `SaleRefundEntity`, `SaleRefundItemEntity`)*
  - `app/src/main/java/lk/essypos/app/data/local/dao/PosDaos.kt` *(added management search, active toggle, refund queries, net daily summary)*
  - `app/src/main/java/lk/essypos/app/data/local/db/EssyPosDatabase.kt` *(bumped to `version = 2`, added `MIGRATION_1_2`)*
  - `app/src/main/java/lk/essypos/app/data/local/db/DatabaseInitializer.kt`
  - `app/src/main/java/lk/essypos/app/data/repository/OfflinePosRepository.kt` *(RBAC, product update/deactivation, atomic partial/full refunds)*
  - `app/schemas/lk.essypos.app.data.local.db.EssyPosDatabase/2.json` *(exported Room v2 schema)*
- **Domain & UI Layer**:
  - `app/src/main/java/lk/essypos/app/domain/model/PosEnums.kt`, `PosDomainModels.kt`
  - `app/src/main/java/lk/essypos/app/domain/repository/PosRepository.kt`
  - `app/src/main/java/lk/essypos/app/MainActivity.kt`
  - `app/src/main/java/lk/essypos/app/ui/barcode/BarcodeScannerDialog.kt` *(new)*
  - `app/src/main/java/lk/essypos/app/ui/sell/SellViewModel.kt`, `SellScreen.kt`, `TouchNumericKeypad.kt`
  - `app/src/main/java/lk/essypos/app/ui/operations/OperationalScreens.kt`, `BackupRestoreSection.kt`
- **Localization Resources**:
  - `app/src/main/res/values/strings.xml`
  - `app/src/main/res/values-si/strings.xml` *(new — Sinhala)*
  - `app/src/main/res/values-ta/strings.xml` *(new — Tamil)*
- **Automated Tests**:
  - `app/src/test/java/lk/essypos/app/data/LocalBackupManagerTest.kt` *(9 tests)*
  - `app/src/test/java/lk/essypos/app/barcode/CameraBarcodeAnalyzerTest.kt` *(new — 3 tests)*
  - `app/src/test/java/lk/essypos/app/operations/ProductManagementAndRefundTest.kt` *(new — 5 tests)*
  - `app/src/test/java/lk/essypos/app/locale/LocalizationCompatibilityTest.kt` *(new — 2 tests)*
- **Documentation**:
  - `README.md`, `MILESTONE_2_REPORT.md`, `docs/ARCHITECTURE.md`, `docs/DATABASE_SCHEMA.md`, `docs/DESIGN_SYSTEM.md`, `docs/PERFORMANCE_AUDIT.md`

---

## 4. Database Migrations

- **Room Schema Version `1 -> 2` (`EssyPosDatabase.MIGRATION_1_2`)**:
  - Creates `sale_refunds` with foreign keys (`ON DELETE RESTRICT`) to `sales`, `shops`, `devices`, and `users`, plus indices on `(original_sale_id)`, `(shop_id, created_at_epoch_ms)`, `(device_id)`, and `(cashier_id)`.
  - Creates `sale_refund_items` with foreign keys to `sale_refunds` (`ON DELETE CASCADE`), `sale_items` (`ON DELETE RESTRICT`), and `products` (`ON DELETE RESTRICT`), plus indices on `(refund_id)`, `(original_sale_item_id)`, and `(product_id)`.
  - Verified against an authentic Room v1 database built from `schemas/.../1.json` in `ProductManagementAndRefundTest`.

---

## 5. Tests Executed & Verification Results

| Verification Step | Command / Tool | Result |
| :--- | :--- | :--- |
| **Debug Unit, DB, Barcode, Refund, Backup & Compose UI Tests** | `./gradlew :app:testDebugUnitTest` | **34 / 34 Passed** (`0` failures, `0` skipped) |
| **Release Unit, DB, Barcode, Refund, Backup & Compose UI Tests** | `./gradlew :app:testReleaseUnitTest` | **34 / 34 Passed** (`0` failures, `0` skipped) |
| **Android Lint Analysis** | `./gradlew :app:lint` | **Passed (`0` errors, `77` non-blocking warnings)** |
| **Debug APK Build & Signature Verification** | `./gradlew :app:assembleDebug` + `apksigner verify` | **Passed** (`13,430,335` bytes / `12.81 MiB`, verified with debug key) |
| **Release R8 Shrinking, Resource Shrinking & APK Inspection** | `./gradlew :app:assembleRelease` + `unzip -l` | **Passed** (`2,298,940` bytes / `2.19 MiB`; `minifyReleaseWithR8` & `shrinkReleaseRes` executed; contains `classes.dex`, `resources.arsc`, `baseline.prof`, and CameraX/graphics `.so` libs for `arm64-v8a`, `armeabi-v7a`, `x86`, `x86_64`) |
| **Release Signing Check** | `apksigner verify app-release-unsigned.apk` | Expected `DOES NOT VERIFY (Missing META-INF/MANIFEST.MF)` — unsigned build artifact; production signing steps documented in `README.md`. |

### Test Breakdown (`34` Tests per Variant — All Original 15 Tests Preserved)
- `Phase1CoreFoundationTest` (`3` tests): Exact LKR cents math, fractional weight totals, PBKDF2 PIN hashing.
- `Phase1DatabaseFoundationTest` (`2` tests): Onboarding seeding, ledger balance parity, duplicate barcode & PIN checks.
- `SellCheckoutPersistenceAndEdgeCaseTest` (`5` tests): Offline search, 6-way concurrent checkout idempotency, ViewModel triple-tap lock, cold SQLite reopen cart recovery, historical price snapshot immutability.
- `SellScreenComposeUiTest` (`2` tests): 1-tap add-to-cart, `>= 48dp` touch target bounds, live LKR checkout change UI.
- `LowEndPerformanceAndQueryPlanAuditTest` (`3` tests): `EXPLAIN QUERY PLAN` B-Tree index verification, 5,000-SKU search/checkout benchmark & heap bound, Compose Strong Skipping recomposition check.
- `LocalBackupManagerTest` (`9` tests): 16-table round-trip export/restore, bit-flip corruption rejection, unsupported version rejection, cross-shop protection, Owner-confirmed fresh-device restore via `BackupStorageDestination`, mid-restore SQLite trigger abort rollback, TOCTOU changed-file rejection, live Room observer invalidation.
- `CameraBarcodeAnalyzerTest` (`3` tests): `EAN-13`, `EAN-8`, `UPC-A`, and `Code 128` decoding in normal & 90° portrait luminance buffers, 2,000 ms duplicate cooldown suppression, instant distinct-code acceptance, and mandatory `ImageProxy.close()` verification.
- `ProductManagementAndRefundTest` (`5` tests): Product editing & barcode uniqueness, product deactivation/reactivation & historical preservation, partial + full sale refunds + duplicate refund prevention + ledger/report updates, RBAC blocking `CASHIER` from edits/refunds, and `MIGRATION_1_2` v1->v2 upgrade verification.
- `LocalizationCompatibilityTest` (`2` tests): English, Sinhala, and Tamil string resolution, preference persistence, and localized Compose rendering with `>= 48dp` touch target verification.

---

## 6. Physical Device Testing Evidence
- Checked attached devices via `/home/shasidu-malshan/Android/Sdk/platform-tools/adb devices -l`: **no physical Android device or emulator was connected** to the build machine.
- Consequently, **no physical-device cold startup, real camera lens autofocus, low-light barcode scan latency, battery temperature, or 2 GB RAM LMK hardware measurement was captured in this environment**, and no unverified hardware claim is made.

---

## 7. Known Limitations & Remaining Production Risks

1. **Unsigned Release APK**: `app-release-unsigned.apk` must be signed with a private release keystore before shop installation or Play Store distribution.
2. **Unencrypted Backup Files & Large-DB Memory**: SAF backup JSON files use SHA-256 accidental-corruption detection and Owner RBAC gating, but are unencrypted (containing shop records and salted PBKDF2 PIN hashes) and parse via `org.json` DOM in memory (capped at 16 MiB). Passphrase-based AES-256-GCM encryption and streaming `JsonReader`/`JsonWriter` serialization are recommended before multi-year production usage.
3. **Starter Onboarding PINs & Process-Restart Session Re-Binding**: `DatabaseInitializer` seeds default starter accounts (`Owner = 1234`, `Cashier = 0000`) for immediate offline evaluation, and `selectedCashierId` is held in memory (defaulting to the primary shop member after cold app restart). A mandatory first-launch Owner PIN setup wizard and persisted lock-screen session re-entry are recommended before untrusted multi-staff deployment.
4. **Physical Low-End Device & Camera Field Testing Pending**: Before production rollout, test `app-release-signed.apk` on a physical Android 8.0–10 smartphone with 2 GB RAM to measure real cold-start TTID, camera autofocus speed on curved/crinkled grocery packets under shop lighting, and power-loss recovery.
5. **Cloud Synchronization Backend Not Yet Connected**: `OutboxSyncWorker` and `sync_events` queue all `PRODUCT`, `SALE`, `SALE_REFUND`, and `STOCK_MOVEMENT` mutations locally; the Spring Boot REST backend and multi-device conflict resolution endpoints remain future milestone work.
