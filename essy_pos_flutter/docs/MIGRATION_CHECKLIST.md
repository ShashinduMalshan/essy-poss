# Essy POS — Kotlin to Flutter/Dart Migration Checklist (Phase 0 Audit)

## 1. Source-of-Truth Audit Findings (Verified Against Actual Kotlin Code & Room Schemas)

Before planning implementation, all 28 production Kotlin files, 3 XML locale files, Room schema exports (`1.json` and `2.json`), and 34 automated tests across 9 test suites were inspected directly. Key source-code facts verified (including important nuances beyond high-level summaries):

1. **Actual Room Database Has 16 Tables (`version = 2`), Not 14**:
   - Milestone 1 (`1.json`) defined 14 tables: `shops`, `users`, `shop_members`, `devices`, `categories`, `products`, `customers`, `sales`, `sale_items`, `payments`, `stock_movements`, `sync_events`, `device_sync_cursors`, and `cart_draft_items`.
   - Milestone 2 (`2.json`, `EssyPosDatabase.MIGRATION_1_2`) added 2 append-only refund tables: **`sale_refunds`** and **`sale_refund_items`**.
   - **Migration Action**: Drift schema will include all **16 tables** from day one, and the Dart backup importer will accept both `databaseVersion: 1` (14-table) and `databaseVersion: 2` (16-table) `essy-pos-local-backup` JSON files so existing Android shop data migrates losslessly.
2. **Exact Enum Wire Values in SQLite**:
   - `UserRole`: `OWNER`, `MANAGER`, `CASHIER`
   - `UnitType`: `PCS` (`pcs`, decimal=`false`), `PACK` (`pack`, `false`), `KG` (`kg`, `true`), `G` (`g`, `false`), `L` (`L`, `true`), `ML` (`mL`, `false`)
   - `SaleStatus`: `COMPLETED`, `PARTIALLY_REFUNDED`, `REFUNDED`
   - `PaymentMethod`: `CASH`
   - `StockMovementType`: `OPENING_STOCK`, `PURCHASE`, `SALE`, `CUSTOMER_RETURN`, `DAMAGED`, **`MANUAL_ADJUSTMENT`** *(note: stored string in SQLite is `MANUAL_ADJUSTMENT`, not `ADJUSTMENT`)*
   - `SyncStatus`: `PENDING`, `SYNCING`, `SYNCED`, `FAILED`, `CONFLICT`
   - `SyncEntityType`: `SHOP`, `PRODUCT`, `SALE`, `SALE_REFUND`, `STOCK_MOVEMENT`
   - `SyncOperation`: `CREATE`, `UPDATE`, `REVERSE`
3. **Exact Monetary & Quantity Rules (`LkrMoney.kt`)**:
   - Currency stored as 64-bit integer **cents** (`1 LKR = 100 cents`), formatted `"Rs. 1,250.50"` (negative `"-Rs. 25.00"`).
   - Quantities stored as 64-bit integer **milli-units** (`1 whole unit = 1,000 milli-units`), formatted `"5"`, `"0.75"`, `"1.5"`.
   - Line total calculation: `BigDecimal(unitPriceCents) * BigDecimal(quantityMilli) / 1000` with **`RoundingMode.HALF_UP`** to nearest cent.
   - Pro-rata discount-adjusted refund line calculation: `BigDecimal(itemLineTotalCents) * BigDecimal(saleTotalCents) / BigDecimal(saleSubtotalCents)` (`HALF_UP`), with exact remainder clamping when refunding the final remaining quantity on a line so 1-cent rounding drift cannot occur.
4. **Exact Salted PBKDF2 Credential Format (`CredentialHasher.kt`)**:
   - Algorithm: `PBKDF2WithHmacSHA256`, `32,000` iterations, `16-byte` random salt, `256-bit` (`32-byte`) derived key.
   - Stored format: `"$iterations:${base64UrlNoPad(salt)}:${base64UrlNoPad(derivedKey)}"` with constant-time byte comparison.
   - Preserving this exact wire format in Dart allows PIN hashes imported from Android Room backups to authenticate in Flutter immediately without resetting staff PINs.
5. **Exact Portable Backup Envelope (`LocalBackupManager.kt`)**:
   - Format identifier: `"essy-pos-local-backup"`, `backupVersion: 1`, `MAX_BACKUP_BYTES = 16 * 1024 * 1024` (16 MiB).
   - Checksum: `sha256` hex digest over canonicalized (lexicographically sorted object keys, no whitespace) JSON of `{createdAtEpochMs, backupVersion, databaseVersion, format, tables}`.
   - Pre-restore safety: validates schema, single-shop consistency, in-memory SQLite staging (`PRAGMA foreign_keys = ON` + `PRAGMA foreign_key_check`), constant-time TOCTOU file fingerprint continuity between preview and confirm, and `UserRole.OWNER` RBAC gating.
6. **Known Kotlin Limitations Carried Forward to Be Addressed/Documented**:
   - `DatabaseInitializer` seeds starter shop `"Sampath Grocery & Stores"` (`Owner` PIN `1234`, `Cashier` PIN `0000`, 6 categories, 15 Sri Lankan kade SKUs with `OPENING_STOCK` ledger movements) on empty DB.
   - Active cashier selection (`selectedCashierId`) was in-memory only in Kotlin; in Flutter we will preserve fast PIN switching while supporting secure session persistence.
   - `OutboxSyncWorker` preserves `PENDING` outbox records without fake cloud deletion while no Spring Boot backend endpoint is configured.

---

## 2. Master Phased Migration Checklist

### Phase 0: Audit & Migration Plan (Current Phase — Completed)
- [x] Inspect entire Kotlin project (`28` production `.kt` files, `3` locale `strings.xml` files, `build.gradle.kts`, `libs.versions.toml`).
- [x] Read and cross-verify `README.md`, `ARCHITECTURE.md`, `DATABASE_SCHEMA.md`, `DESIGN_SYSTEM.md`, `PERFORMANCE_AUDIT.md`, and `MILESTONE_2_REPORT.md` against actual code.
- [x] Inspect Room exported schemas (`1.json` and `2.json`) and `MIGRATION_1_2`.
- [x] Inspect all 34 Kotlin automated tests across 9 test suites.
- [x] Audit local Flutter SDK (`3.24.5` stable, Dart `3.5.4`), host `libsqlite3.so` (`3.46.1`), Android SDK (`34.0.0`), and Linux desktop build toolchain requirements.
- [x] Audit third-party pub.dev plugin compatibility across **Android, Windows, Linux, macOS, and iOS**.
- [x] Create separate `essy_pos_flutter` project without modifying or deleting any file in the original Kotlin project.
- [x] Scaffold feature-first Clean Architecture directory hierarchy (`lib/app`, `lib/core`, `lib/features/*`, `lib/shared`).
- [x] Author `MIGRATION_CHECKLIST.md`, `MIGRATION_MAPPING.md`, `PLATFORM_COMPATIBILITY.md`, `DATABASE_SCHEMA.md`, `ARCHITECTURE.md`, `DESIGN_SYSTEM.md`, `PERFORMANCE_AUDIT.md`, `TESTING_REPORT.md`, and `README.md`.

### Phase 1: Flutter Foundation (Completed)
- [x] Configure `pubspec.yaml` with SDK-compatible dependencies (`flutter_riverpod 2.6.1`, `go_router 14.8.1`, `drift 2.23.1`, `sqlite3 2.9.4`, `sqlite3_flutter_libs 0.5.42`, `path_provider 2.1.5`, `path 1.9.0`, `dio 5.11.1`, `freezed_annotation 2.4.4`, `flutter_secure_storage 9.2.4`, `file_picker 8.3.7`, `intl 0.19.0`, `crypto 3.0.8`, `uuid 4.7.0`, `flutter_localizations`, plus `drift_dev 2.23.1`, `build_runner 2.4.13`, `freezed 2.5.7`).
- [x] Configure Android (`minSdk = 26`, Gradle `8.12`, AGP `8.7.3`, Kotlin `2.1.10`) and preserve cross-platform runners (`android`, `ios`, `linux`, `macos`, `windows`).
- [x] Implement `LkrMoney` exact integer cents & milli-unit arithmetic (`BigInt`-safe `HALF_UP` rounding, 64-bit overflow detection, parsing, formatting, zero `double`).
- [x] Implement `TimeProvider` / `SystemTimeProvider` (`Asia/Colombo` `UTC+05:30` start-of-day, receipt compact date `yyyyMMdd`, display & ISO-8601 timestamps).
- [x] Implement `CredentialHasher` (`PBKDF2-HMAC-SHA256`, 32,000 iterations, verified bit-for-bit against Java 21 JCE `SecretKeyFactory` hashes) and platform-aware `PlatformSecureCredentialStore`.
- [x] Implement Material 3 `EssyTheme` (Light & Dark schemes, Kade Emerald `#0B6E4F` primary, Harvest Amber `#B45309` secondary, tabular numerals `FontFeature.tabularFigures()`, minimum `48dp`–`54dp` touch targets).
- [x] Implement ARB localization (`app_en.arb`, `app_si.arb`, `app_ta.arb`) for English, Sinhala (`සිංහල`), and Tamil (`தமிழ்`) with runtime language switching and 1.3x text-scale overflow verification.
- [x] Implement Drift SQLite database (`EssyPosDatabase` schema v2 with all **16 tables**, `41` named indexes, `PRAGMA foreign_keys = ON`, WAL mode pragmas, non-destructive `v1 -> v2` migration, background isolate connection, and `DatabaseInitializer` starter Sri Lankan shop seeding).
- [x] Implement responsive `GoRouter` navigation shell: 5-tab `NavigationBar` on mobile (`< 720dp`) and `NavigationRail` on desktop/tablet (`>= 720dp`) for `Sell`, `Products`, `Stock`, `Sales`, and `More` with clearly identified Phase 1 placeholders.
- [x] Verify Phase 1 codegen, `flutter analyze` (`0` issues), `flutter test` (`20/20` passing), and platform builds.

### Phase 2A: Product & Category Management (Completed)
- [x] Implement Product & Category domain models, validators (`ProductValidator`, `CategoryValidator`), and repository contracts (`ProductRepository`, `CategoryRepository`).
- [x] Non-destructively upgrade Drift schema to v3 (`sku TEXT` + `UNIQUE idx_products_shop_sku(shop_id, sku)`).
- [x] Implement separate B-Tree indexed Drift query paths (exact barcode, barcode prefix, SKU, name, category, active/inactive, bounded `LIMIT`/`OFFSET` pagination) with strict shop-level data isolation.
- [x] Build functional Material 3 screens (`ProductsScreen`, `ProductDetailScreen`, `ProductFormScreen`, `CategoriesScreen`) with English, Sinhala, and Tamil ARB localization and `1.3x` text-scale overflow resilience.
- [x] Verify Phase 2A with repository, migration, shop-isolation, widget, and 5,000-SKU `EXPLAIN QUERY PLAN` benchmark tests (`30/30` passing, `0` analyze issues, Android Debug APK built).

### Phase 2B-1: Persistent Cart Engineering (Completed)
- [x] Non-destructively upgrade `cart_draft_items` to Drift schema v4 scoped by `(shop_id, cashier_id, device_id, product_id)` with `unit_price_cents_snapshot`.
- [x] Implement `CartRepository` & `DriftCartRepository` with per-scope concurrency serialization, atomic SQLite transactions, exact integer-cent & milli-unit calculations, and 64-bit overflow protection.
- [x] Preserve cart items on product deactivation (marking them unavailable and blocking checkout until removed) and require explicit cashier confirmation on catalog price changes.
- [x] Build functional Material 3 `CartPanel` & `SellCartWorkspaceScreen` (`>= 48dp` controls, exact quantity dialog, clear-cart confirmation, `en`/`si`/`ta` localization).
- [x] Verify all 14+ persistent cart, restart-recovery, concurrency, isolation, overflow, and widget tests (`40/40` passing, `0` analyze issues, Android Debug APK built).

### Phase 2B-2: Atomic Offline Cash Checkout & Reliability Patch (Completed)
- [x] Implement `CompleteCashSaleUseCase`, `CheckoutRepository`, and `DriftCheckoutRepository` atomic SQLite transaction (`sales` + snapshotted `sale_items` + `payments` + `stock_movements` + `sync_events` outbox + scoped `cart_draft_items` clear) with two-layer duplicate-sale protection (`CheckoutController.isSubmitting` + shop-level serialization + SQLite-persisted `checkout_sessions` v5 + `UNIQUE(client_transaction_id)` idempotency + conditional SQL stock decrement).
- [x] Implement `CashCheckoutDialog` (Total Due, quick LKR notes `Exact`, `100`, `500`, `1,000`, `2,000`, `5,000`, live Change/Shortfall calculation), `ReceiptDetailScreen` (immutable snapshots), and `SalesReceiptsScreen` (`/sales`).
- [x] Verify all checkout, rollback, competing-cashier concurrency, idempotency, snapshot-integrity, shop/cashier authorization, overflow, unresolved-session restart, and crash-recovery tests (`10/10 PASS` in `PHASE_2B_2_1_FINAL_AUDIT.md`).

### Phase 3A: Inventory Ledger Foundation (Completed)
- [x] Extend `StockMovementType` (`OPENING_STOCK`, `PURCHASE_RECEIVED`, `MANUAL_ADJUSTMENT_IN`, `MANUAL_ADJUSTMENT_OUT`, `DAMAGED`, `EXPIRED`, `SALE`, forward-ready `SALE_RETURN`) and migrate Drift schema `v5 -> v6` (`client_operation_id` unique index, `business_timestamp_epoch_ms`, `idx_stock_movements_shop_business_ts`, `idx_products_shop_active_stock`).
- [x] Implement append-only `InventoryRepository`, `DriftInventoryRepository` (conditional SQL stock updates, atomic rollback, persistent `client_operation_id` idempotency, indexed low-stock/out-of-stock/history/category-total queries), `ReceiveStockUseCase`, `AdjustStockUseCase`, and Riverpod `InventoryActionController`.
- [x] Build trilingual (`en`, `si`, `ta`) Material 3 screens: `InventoryOverviewScreen` (`/stock`), `ReceiveStockScreen` (`/stock/receive`), `StockAdjustmentScreen` (`/stock/adjust`), `LowStockScreen` (`/stock/low-stock`), and `StockMovementHistoryScreen` (`/stock/history`).
- [x] Verify all inventory ledger, concurrency, rollback, checkout-compatibility, `v5 -> v6` migration, and trilingual UI tests (`63/63` passing, `0` analyze issues, Android Debug APK built).

### Phase 3B+: Remaining Business Operations (Cashiers RBAC, Sales Refunds, Daily Reports)
- [x] `ProductsScreen` CRUD & deactivation (completed in Phase 2A).
- [ ] Implement `Cashiers` & RBAC enforcement (`OWNER`, `MANAGER`, `CASHIER` permissions enforced in both repository and UI + fast PIN switching).
- [ ] Implement `SalesScreen` & `Reports`: receipt search, itemized sale & refund history, atomic **Partial & Full Sale Refunds** (`sale_refunds` + `sale_refund_items` + optional `SALE_RETURN` stock restoration + duplicate-refund prevention), and Today's Net Sales / Gross Revenue / Discounts / Refunds / Transaction Count summary.
- [ ] Verify Phase 3B+ RBAC and partial/full refund tests.

### Phase 4: Reliability (Backup/Restore, Cross-Platform Barcode Scanning, Migrations)
- [ ] Implement `LocalBackupManager` in Dart supporting the exact `essy-pos-local-backup` v1 JSON format (compatible with Kotlin Android backups!), canonical SHA-256 verification, isolated in-memory SQLite staging + `PRAGMA foreign_key_check`, TOCTOU fingerprint verification, `OWNER` authorization, atomic transactional restore, and native file pickers (`file_picker`).
- [ ] Implement platform-aware `BarcodeScannerService`:
  - Mobile (Android & iOS / macOS where camera supported): live camera preview, flashlight toggle, offline 1D formats (`EAN-13`, `EAN-8`, `UPC-A`, `UPC-E`, `Code 128`), 2,000 ms duplicate cooldown, lifecycle disposal, and unknown-barcode "Create Product" flow.
  - Desktop (Windows, Linux, macOS) & Mobile fallback: hardware USB/Bluetooth HID keyboard-wedge scanner listener + manual barcode entry dialog.
- [ ] Implement Drift schema migration tests (v1 14-table -> v2 16-table upgrade + Kotlin Room JSON backup import verification).

### Phase 5: Offline-First Synchronization Foundation
- [ ] Implement platform-independent `OutboxSyncService` + `Dio` REST client contract (idempotent `SyncEvent` batch push, `DeviceSyncCursor` delta pull contract, `PENDING` / `SYNCING` / `SYNCED` / `FAILED` / `CONFLICT` state transitions, exponential backoff).
- [ ] Wire platform-appropriate background/foreground sync triggers (Android `Workmanager` adapter when endpoint configured; desktop/iOS foreground & connectivity-resumed scheduler; clear `Offline Ready / N pending sync` UI indicator without fake cloud deletion).

### Phase 6 & Phase 7: Cross-Platform Verification, Performance Audit & Final Report
- [ ] Execute full test suite (`flutter test`) covering all 18+ mandatory test scenarios and compare outputs directly with Kotlin reference tests.
- [ ] Execute 5,000-product benchmark (`EXPLAIN QUERY PLAN` index verification, barcode prefix range scan latency, name search latency, 5-item atomic checkout latency).
- [ ] Verify builds across available toolchains on host (Android APK build + host verification; document exact build prerequisites/results for Linux, Windows, macOS, and iOS honestly without unverified claims).
- [ ] Complete security review and produce final `TESTING_REPORT.md`, `PERFORMANCE_AUDIT.md`, and final migration report.
