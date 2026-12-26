# Essy POS Flutter — Migration Testing Plan & Report

## 1. Phase 1 Executed & Passing Test Suites (`20/20` Passed)

Command executed:
```bash
flutter analyze
flutter test --reporter expanded
```
- **Static Analysis (`flutter analyze`)**: `No issues found!`
- **Automated Tests (`flutter test`)**: **`20 / 20` Passed (`0` Failed)**

### Suite Breakdown

1. **`test/core/lkr_money_time_and_security_test.dart` (`10` tests — All Passed)**
   - Exact LKR rupee formatting (`Rs. 0.00`, `Rs. 1,250.50`, `-Rs. 25.00`, custom `රු.`/`ரூ.` prefixes, max 64-bit signed integer `Rs. 92,233,720,368,547,758.07` with zero `double` precision loss).
   - Decimal LKR parsing & strict rejection of `> 2` decimal places (`"150.555"`, `"150.500"`), malformed text, and 64-bit overflow.
   - Whole and fractional milli-unit line totals (`5 * 170.00 = 850.00`, `0.75 kg * 310.00 = 232.50`, `0.333 kg * 220.00 = 73.26`) and exact `0.5`-cent `HALF_UP` midpoint rounding boundary verification.
   - Milli-unit quantity formatting & parsing (`"5"`, `"1.5"`, `"0.75"`, `"0.333"`, zero/negative/`> 3`-decimal rejection).
   - Safe 64-bit integer overflow protection (`MoneyOverflowException` on `safeAddCents`, `safeSubtractCents`, `safeMultiplyCents`, and `lineTotalCents`).
   - `Asia/Colombo` (`UTC+05:30`) business timezone formatting, UTC midnight boundary crossing (`2026-12-25T18:47:58Z` -> `26 Dec 2026, 12:17 AM` / `20261226`), ISO-8601 `+05:30` serialization, and `startOfTodayEpochMs()`.
   - Salted `PBKDF2-HMAC-SHA256` PIN hashing uniqueness & plaintext absence.
   - Bit-for-bit verification against real Java 21 JCE `SecretKeyFactory("PBKDF2WithHmacSHA256")` vectors (`"1234"`, `"0000"`, `"Sampath#2026"`).
   - Rejection of malformed hashes, empty secrets, invalid iteration counts, and non-URL-safe Base64 tampering.
   - `InMemorySecureCredentialStore` token CRUD & clear verification.

2. **`test/database/database_foundation_and_migration_test.dart` (`6` tests — All Passed)**
   - Drift v2 schema creation verifying all **16 operational tables** and **41 named SQLite indexes** directly in `sqlite_master`.
   - Concurrent idempotent `DatabaseInitializer.ensureInitialized()` seeding `"Sampath Grocery & Stores"`, device `C1`, Owner (`1234`) & Cashier (`0000`) accounts, 6 categories, 15 starter SKUs, and 15 `OPENING_STOCK` movements with `SUM(quantity_delta_milli) == current_stock_milli` verified across every SKU.
   - Foreign key enforcement (`PRAGMA foreign_keys == 1`, `ON DELETE RESTRICT` blocking deletion of products referenced by stock movements, `ON DELETE SET NULL` preserving products when categories are deleted, `ON DELETE CASCADE` cleaning draft rows) and unique barcode constraint enforcement.
   - Atomic multi-table transaction rollback verification on mid-transaction failure.
   - File-backed SQLite WAL persistence across cold close and reopen (`shops` + `cart_draft_items` recovery).
   - Non-destructive **`v1 -> v2` schema migration** upgrading an authentic 14-table Room v1 SQLite database (`PRAGMA user_version = 1`) to 16-table Drift v2 (`user_version = 2`), preserving existing shop/product/sale records and inserting FK-validated `sale_refunds` & `sale_refund_items`.

3. **`test/features/navigation_theme_and_localization_test.dart` (`4` tests — All Passed)**
   - Material 3 `EssyTheme` Light & Dark verification (Kade Emerald primary, Harvest Amber secondary, Slate Teal tertiary, `EssyExtendedColors`, `48dp`/`54dp` spacing tokens, and `FontFeature.tabularFigures()`).
   - Mobile `< 720dp` bottom `NavigationBar` launching on **Sell** (`/sell`) as primary destination and switching across all 5 branches (`Sell`, `Products`, `Stock`, `Sales`, `More`).
   - Desktop `>= 720dp` automatic upgrade to left `NavigationRail` with live `Offline Ready` badge.
   - Trilingual ARB resource lookup (`en`, `si`, `ta`), live runtime language & dark-theme switching, `>= 48dp` interactive touch target verification, and zero-overflow traversal across all 5 tabs in Sinhala and Tamil at **`1.3x` text scaling on a `360 x 640` viewport**.

---

## 2. Full Migration Parity Test Matrix (Phases 1–7)

| # | Test Scenario | Reference Kotlin Test | Target Dart Test File | Status |
| :- | :--- | :--- | :--- | :--- |
| 1 | Exact LKR money formatting, parsing & 64-bit overflow protection | `Phase1CoreFoundationTest` | `test/core/lkr_money_time_and_security_test.dart` | **PASSED (Phase 1)** |
| 2 | Fractional milli-unit quantity line totals & `HALF_UP` rounding | `Phase1CoreFoundationTest` | `test/core/lkr_money_time_and_security_test.dart` | **PASSED (Phase 1)** |
| 3 | Salted PBKDF2-HMAC-SHA256 PIN hashing & Java/Kotlin hash compatibility | `Phase1CoreFoundationTest` | `test/core/lkr_money_time_and_security_test.dart` | **PASSED (Phase 1)** |
| 4 | Initial shop, device `C1`, Owner/Cashier accounts & 15 starter SKUs seeding | `Phase1DatabaseFoundationTest` | `test/database/database_foundation_and_migration_test.dart` | **PASSED (Phase 1)** |
| 5 | Stock ledger balance parity (`current_stock_milli == SUM(stock_movements)`) | `Phase1DatabaseFoundationTest` | `test/database/database_foundation_and_migration_test.dart` | **PASSED (Phase 1)** |
| 6 | Duplicate barcode SQLite unique constraint rejection within shop | `Phase1DatabaseFoundationTest` | `test/database/database_foundation_and_migration_test.dart` | **PASSED (DB Layer, Phase 1)** *(Repository validation added in Phase 2/3)* |
| 7 | Cashier PIN verification, fast switching & RBAC permission enforcement | `Phase1DatabaseFoundationTest` / `ProductManagementAndRefundTest` | `test/features/product_management_and_refund_test.dart` | Planned (Phase 3) |
| 8 | Offline partial product name search (`"parippu"` -> Red Dhal) | `SellCheckoutPersistenceAndEdgeCaseTest` | `test/features/checkout_persistence_and_edge_case_test.dart` | Planned (Phase 2) |
| 9 | Offline exact & prefix B-Tree barcode search (`"4791016001190"`) | `SellCheckoutPersistenceAndEdgeCaseTest` | `test/features/checkout_persistence_and_edge_case_test.dart` | Planned (Phase 2) |
| 10 | 6-way concurrent checkout idempotency (`clientTransactionId`) | `SellCheckoutPersistenceAndEdgeCaseTest` | `test/features/checkout_persistence_and_edge_case_test.dart` | Planned (Phase 2) |
| 11 | Controller/UI rapid triple-tap checkout lock | `SellCheckoutPersistenceAndEdgeCaseTest` | `test/features/checkout_persistence_and_edge_case_test.dart` | Planned (Phase 2) |
| 12 | Cold SQLite reopen active cart draft & shop recovery | `SellCheckoutPersistenceAndEdgeCaseTest` | `test/database/database_foundation_and_migration_test.dart` | **PASSED (DB Layer, Phase 1)** *(Full checkout flow in Phase 2)* |
| 13 | Insufficient cash rollback (preserves active cart intact) | `SellCheckoutPersistenceAndEdgeCaseTest` | `test/features/checkout_persistence_and_edge_case_test.dart` | Planned (Phase 2) |
| 14 | Insufficient stock rollback (preserves active cart intact) | `SellCheckoutPersistenceAndEdgeCaseTest` | `test/features/checkout_persistence_and_edge_case_test.dart` | Planned (Phase 2) |
| 15 | Historical `SaleItem` price snapshot immutability after product price edit | `SellCheckoutPersistenceAndEdgeCaseTest` | `test/features/checkout_persistence_and_edge_case_test.dart` | Planned (Phase 2/3) |
| 16 | Product deactivation hides from billing & clears draft without deleting history | `ProductManagementAndRefundTest` | `test/features/product_management_and_refund_test.dart` | Planned (Phase 3) |
| 17 | Partial & full sale refunds, stock return ledger, net daily summary & duplicate-refund block | `ProductManagementAndRefundTest` | `test/features/product_management_and_refund_test.dart` | Planned (Phase 3) |
| 18 | Database schema migration (`v1` 14-table -> `v2` 16-table non-destructive upgrade) | `ProductManagementAndRefundTest` | `test/database/database_foundation_and_migration_test.dart` | **PASSED (Phase 1)** |
| 19 | Portable backup round-trip, corruption/version/TOCTOU rejection, rollback & Kotlin JSON import | `LocalBackupManagerTest` (9 tests) | `test/features/local_backup_manager_test.dart` | Planned (Phase 4) |
| 20 | Barcode duplicate scan cooldown (2,000 ms) & instant distinct-code acceptance | `CameraBarcodeAnalyzerTest` | `test/core/barcode_deduplicator_and_scanner_test.dart` | Planned (Phase 4) |
| 21 | SellScreen widget touch targets (`>= 48dp`), 1-tap add & live LKR change UI | `SellScreenComposeUiTest` | `test/features/sell_screen_widget_test.dart` | Planned (Phase 2) |
| 22 | English, Sinhala (`si`), and Tamil (`ta`) ARB resolution & 1.3x text-scale layout fit | `LocalizationCompatibilityTest` | `test/features/navigation_theme_and_localization_test.dart` | **PASSED (Phase 1 Shell)** *(Expanded across POS dialogs in Phase 6)* |
| 23 | 5,000-SKU search benchmark, `EXPLAIN QUERY PLAN` index audit & `< 80 ms` checkout | `LowEndPerformanceAndQueryPlanAuditTest` | `test/database/performance_and_query_plan_audit_test.dart` | Planned (Phase 7) |
