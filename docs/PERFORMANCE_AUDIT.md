# Essy POS — Performance, Low-End Compatibility & Security Audit

## 1. Test Environment & Evidence Boundary
- **Host Automated Verification Environment**: Linux x86_64 host running JDK 21, Gradle `8.12`, Android SDK 34, and Robolectric `4.14.1` (real SQLite engine + Jetpack Compose UI semantics harness) across both **Debug** and **Release** build variants (`34` tests x `2` variants = `68` passing test executions).
- **Physical Hardware Boundary**: `adb devices -l` confirmed **no physical Android device was attached** to this build machine during execution. Accordingly, host timings and query-plan proofs are reported transparently as host-side engineering measurements—**no unverified physical 2 GB phone, camera hardware, battery drain, or eMMC flash timing claim is made**.

---

## 2. Performance & Low-End Compatibility Audit

| Audit Dimension | Engineering Mechanism & Fix | Verified Evidence |
| :--- | :--- | :--- |
| **APK & DEX Size (Budget Storage)** | Pure-JVM `com.google.zxing:core:3.5.3` instead of ~10 MB ML Kit native vision models; inline `EssyIcons` instead of ~8 MB `material-icons-extended`; `resourceConfigurations += listOf("en", "si", "ta")`; R8 `isMinifyEnabled = true` + `isShrinkResources = true`. | Debug APK: **`13,430,335` bytes (`12.81 MiB`)**. R8-minified Release APK: **`2,298,940` bytes (`2.19 MiB`)** with single `classes.dex` (`3.41 MB` uncompressed) and native libs for `arm64-v8a`, `armeabi-v7a`, `x86`, `x86_64`. |
| **SQLite Query Plans (`EXPLAIN QUERY PLAN`)** | Split `ProductDao` into 3 specialized indexed queries (`observeProductsFiltered`, `observeProductsByBarcodePrefix` using `barcode >= :lower AND barcode < :upper`, and `observeProductsByNameSearch`) + `LIMIT 80`. | `LowEndPerformanceAndQueryPlanAuditTest` proves B-Tree index usage on `idx_products_shop_barcode`, `idx_products_shop_frequent`, `idx_sales_shop_date`, and `idx_sync_events_status_created`. |
| **5,000-SKU Memory & Checkout Latency** | Never loads full catalog into heap (`LIMIT 80`); SQLite WAL mode with `PRAGMA cache_size = -2000` (2 MB cap) and `PRAGMA synchronous = NORMAL`. | In 5,000-SKU Robolectric test: active UI list capped at `<= 80` items (`< 12 MB` heap delta), steady-state 5-item atomic checkout commits in `< 80 ms` on host SQLite. |
| **CameraX Lifecycle & Frame Safety** | `PreviewView.ImplementationMode.COMPATIBLE` (TextureView avoids SurfaceView glitches on older Android 8 drivers), `960x540` `STRATEGY_KEEP_ONLY_LATEST`, reusable Y-plane byte buffer, `finally { image.close() }`, and `DisposableEffect` `unbindAll()` + executor `shutdownNow()`. | `CameraBarcodeAnalyzerTest` verifies `EAN-13`, `EAN-8`, `UPC-A`, `Code 128` in normal & 90° portrait orientation, 2,000 ms duplicate cooldown, and `isClosed == true` on every `ImageProxy` (match, duplicate, and blank frames). |
| **Compose Recomposition Hygiene** | Kotlin `2.1.10` Strong Skipping enabled + `@Immutable` on all domain models, UI states, and Room DAO projections + stable `key`s in all `LazyColumn`/`LazyRow` lists. | `LowEndPerformanceAndQueryPlanAuditTest` verifies `0` child keypad recompositions when unrelated parent text mutates. |
| **Cold Startup & Background Discipline** | Removed eager `WorkManagerInitializer` ContentProvider from `AndroidManifest.xml` (on-demand `Configuration.Provider`); DB warm-up runs asynchronously on `Dispatchers.IO`; `OutboxSyncWorker` constrained to `NetworkType.CONNECTED` + `RequiresBatteryNotLow`. | Zero main-thread blocking I/O during `MainActivity.onCreate`. |
| **Touch Targets & Localization Fit** | `heightIn(min = 48.dp–64.dp)`, `FlowRow` wrapping, and pinned bottom CTA in `CashCheckoutDialog`. | `SellScreenComposeUiTest` and `LocalizationCompatibilityTest` assert `>= 48dp` rendered bounds across English, Sinhala (`si`), and Tamil (`ta`). |

---

## 3. Security & Data Integrity Review

1. **PIN & Credential Storage**:
   - Plain-text PINs and passwords are never stored. `CredentialHasher` uses 16-byte `SecureRandom` salts + 32,000-iteration `PBKDF2WithHmacSHA256` and constant-time `MessageDigest.isEqual`, zeroing `CharArray` buffers after verification.
   - Removed the previous plain-text default PIN hint from the `More` UI screen.
   - *Remaining onboarding note*: First-launch `DatabaseInitializer` still seeds starter accounts (`Owner` PIN `1234`, `Cashier` PIN `0000`) for immediate offline trial; a mandatory first-run PIN change wizard is recommended before public production rollout.
2. **Role-Based Access Control (RBAC)**:
   - Enforced inside `OfflinePosRepository` and `BackupRestoreViewModel` (not merely hidden in Compose UI):
     - `CASHIER`: Can search products, scan barcodes, build carts, complete cash sales, and view history. Blocked from adding/editing/deactivating products, recording stock purchases, performing sale refunds, or exporting/restoring backups.
     - `MANAGER`: Can perform `CASHIER` duties + manage products, adjust stock, and execute partial/full sale refunds. Blocked from backup/restore.
     - `OWNER`: Full access including SAF local backup export and destructive local restore.
3. **Duplicate Sale & Duplicate Refund Prevention**:
   - Sales: `SellViewModel` atomic `isSubmitting` compare-and-set + `OfflinePosRepository.checkoutMutex` + SQLite `UNIQUE(client_transaction_id)`.
   - Refunds: `checkoutMutex` + transactional sum of `sale_refund_items.quantity_refunded_milli` strictly blocking any line refund exceeding `soldQuantityMilli - alreadyRefundedQuantityMilli`.
4. **Historical Sale & Migration Integrity**:
   - `SaleItemEntity` stores `product_name_snapshot`, `unit_price_cents_snapshot`, and `unit_cost_cents_snapshot`; `ON DELETE RESTRICT` prevents deleting referenced products.
   - `MIGRATION_1_2` upgrades v1 databases non-destructively and is verified against Room's exported `1.json` schema in `ProductManagementAndRefundTest`.
5. **Backup File Security Assumptions**:
   - Backup JSON files validate structural integrity (`SHA-256`), SQLite foreign-key integrity (staging DB), and TOCTOU file fingerprint continuity, and warn the Owner clearly that exported JSON files are **unencrypted** and contain business data and salted PIN hashes.
6. **Sensitive Logs**:
   - Automated source scan (`grep -rnE "Log\.|println\(|printStackTrace\(" app/src/main/java/`) confirmed **zero log statements or stack-trace dumps** in production Kotlin code.
