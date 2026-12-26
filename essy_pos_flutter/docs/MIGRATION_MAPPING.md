# Essy POS — Verified Kotlin-to-Flutter/Dart Component Mapping

Every mapping below was verified directly against the 28 Kotlin source files and 9 Kotlin test suites in the reference Android project (`../app/src/`).

---

## 1. Application Entry, DI & Navigation

| Kotlin Component (`app/src/main/java/lk/essypos/app/`) | Role in Kotlin Project | Flutter / Dart Replacement (`essy_pos_flutter/lib/`) | Notes & Adaptation |
| :--- | :--- | :--- | :--- |
| `EssyPosApplication.kt` | `@HiltAndroidApp` + on-demand `WorkManager` `Configuration.Provider` | `main.dart` (`ProviderScope`) + `core/sync/sync_scheduler.dart` | Riverpod `ProviderContainer` / `ProviderScope` replaces compile-time Dagger/Hilt singletons cleanly across all 5 OSes. |
| `MainActivity.kt` | `ComponentActivity`, `LocalePreferenceManager.wrapContext`, async IO DB warm-up, `setContent` | `main.dart` + `app/app.dart` (`EssyPosApp`) | Async Drift DB warm-up runs off UI frame via Riverpod `FutureProvider`; reactive `Locale` updates `MaterialApp.router` directly. |
| `di/DatabaseModule.kt` | Hilt `@Provides` for `EssyPosDatabase` (WAL + 2 MB cache pragmas), DAOs, `TimeProvider` | `core/database/database_provider.dart` + `core/formatting/time_provider.dart` | Drift `NativeDatabase.createInBackground` applies identical `PRAGMA journal_mode = WAL`, `PRAGMA synchronous = NORMAL`, `PRAGMA temp_store = MEMORY`, `PRAGMA cache_size = -2000`, and `PRAGMA foreign_keys = ON`. |
| `di/RepositoryModule.kt` | Hilt `@Binds` `PosRepository` -> `OfflinePosRepository` | `core/database/repository_providers.dart` | Feature-scoped & core Riverpod providers expose domain repository interfaces. |
| `ui/navigation/EssyPosNavigation.kt` | `TopLevelDestination` (`SELL`, `PRODUCTS`, `STOCK`, `SALES`, `MORE`) + Material 3 `NavigationBar` | `app/router/app_router.dart` (`GoRouter` `StatefulShellRoute.indexedStack`) + `shared/widgets/adaptive_pos_scaffold.dart` | Mobile (`< 720dp`) renders Material 3 `NavigationBar`; Desktop/Tablet (`>= 720dp`) upgrades automatically to `NavigationRail`. |

---

## 2. Core Utilities, Design System, Localization & Security

| Kotlin Component | Role in Kotlin Project | Flutter / Dart Replacement | Notes & Adaptation |
| :--- | :--- | :--- | :--- |
| `core/common/LkrMoney.kt` | Exact `Long` cents (`100` = Rs. 1) & milli-units (`1000` = 1 unit), `BigDecimal` `HALF_UP` `lineTotalCents`, formatting `"Rs. 1,250.50"` | `core/formatting/lkr_money.dart` | Uses Dart 64-bit `int` + `BigInt` intermediate arithmetic with identical Half-Up rounding and deterministic `"Rs. #,##0.00"` formatting (zero `double`). |
| `core/common/TimeProvider.kt` | `Asia/Colombo` `ZoneId`, `startOfTodayEpochMs()`, `dd MMM yyyy, hh:mm a`, `yyyyMMdd` receipt date | `core/formatting/colombo_time.dart` | Fixed `UTC+05:30` (`Asia/Colombo`, which has no DST transitions since 2006) + `timezone` / `intl` formatting for identical timestamps across all platforms. |
| `core/designsystem/EssyTheme.kt` | Material 3 Light/Dark schemes, Kade Emerald `#0B6E4F`, `EssyExtendedColors` (`success`, `warning`), `tnum` typography, `EssySpacing` | `app/theme/essy_theme.dart` + `app/theme/essy_colors.dart` | `ThemeData(useMaterial3: true)` + `ThemeExtension<EssyExtendedColors>` + `FontFeature.tabularFigures()` on monetary/quantity styles. |
| `core/designsystem/EssyIcons.kt` | Custom lightweight vector icons (`Sell`, `Products`, `Stock`, `Sales`, `More`, `Barcode`, etc.) | `app/theme/essy_icons.dart` | Uses tree-shaken Material Symbols/Icons (`--tree-shake-icons` strips unused glyphs automatically in Flutter release builds). |
| `core/locale/LocalePreferenceManager.kt` + `res/values{,-si,-ta}/strings.xml` | Runtime `en` / `si` / `ta` switching + 120+ localized strings | `app/localization/l10n/` (`app_en.arb`, `app_si.arb`, `app_ta.arb`) + `features/settings/presentation/locale_Controller.dart` | Standard Flutter `gen-l10n` strongly-typed `AppLocalizations` + persisted language preference. |
| `core/security/CredentialHasher.kt` | `PBKDF2WithHmacSHA256` (32,000 iter, 16-byte salt, 256-bit key, `iter:saltB64Url:hashB64Url`, constant-time verify) | `core/security/credential_hasher.dart` | Exact bit-for-bit compatible PBKDF2-HMAC-SHA256 implementation so restored Kotlin `pin_hash` values verify identically in Dart. |
| `core/security/KeystoreTokenVault.kt` | Android Keystore AES-256-GCM wrapper for future JWT tokens | `core/security/secure_credential_store.dart` | Platform-abstracted wrapper over `flutter_secure_storage` (Keystore on Android, Keychain on iOS/macOS, DPAPI on Windows, libsecret on Linux with fallback warning). |
| `core/barcode/CameraBarcodeAnalyzer.kt` + `ui/barcode/BarcodeScannerDialog.kt` | CameraX + ZXing `EAN-13`, `EAN-8`, `UPC-A`, `UPC-E`, `Code 128`, 2,000 ms `BarcodeScanDeduplicator`, torch toggle, manual fallback | `core/platform/barcode_scanner_service.dart` + `shared/widgets/barcode_scanner_dialog.dart` | Pure-Dart `BarcodeScanDeduplicator` (2,000 ms cooldown) + `mobile_scanner` camera sheet on Android/iOS/macOS + USB/Bluetooth HID keyboard-wedge & manual dialog on Windows/Linux/all platforms. |
| `core/sync/OutboxSyncWorker.kt` | `WorkManager` `CoroutineWorker` reading `PENDING`/`FAILED` outbox batches without deleting unacknowledged events | `core/sync/outbox_sync_service.dart` + `core/sync/platform_sync_scheduler.dart` | Platform-independent `OutboxSyncService` (`Dio` REST client ready) + platform scheduler adapter (`workmanager` on Android, foreground timer/connectivity listener on Desktop & iOS). |

---

## 3. Database, Repositories & Domain Models

| Kotlin Component | Role in Kotlin Project | Flutter / Dart Replacement | Notes & Adaptation |
| :--- | :--- | :--- | :--- |
| `domain/model/PosEnums.kt` | `UserRole`, `UnitType`, `SaleStatus`, `PaymentMethod`, `StockMovementType`, `SyncStatus`, `SyncEntityType`, `SyncOperation` | `core/constants/pos_enums.dart` | Preserves exact SQLite `.name` string representations (`MANUAL_ADJUSTMENT`, `PARTIALLY_REFUNDED`, `SALE_REFUND`, etc.). |
| `domain/model/PosDomainModels.kt` | `ShopContext`, `ActiveCashier`, `CategorySummary`, `ProductItem`, `CartLineItem`, `CompletedSaleReceipt`, `RefundLineRequest`, `RefundableSaleItemInfo`, `CompletedRefundSummary`, `PosResult<T>` | `shared/models/` + feature `domain/` models & `core/errors/pos_result.dart` | Immutable Dart value classes (`@freezed` / `final` classes with value equality). |
| `data/local/entity/PosEntities.kt` | 16 Room `@Entity` tables (`shops` .. `cart_draft_items`, including `sale_refunds` & `sale_refund_items`) | `core/database/tables/pos_tables.dart` | 16 Drift table definitions + explicit `Index` declarations matching Room's exact SQLite table/column names, FKs (`ON DELETE RESTRICT` / `CASCADE`), and unique constraints. |
| `data/local/db/EssyPosDatabase.kt` & `PosTypeConverters.kt` | Room `version = 2` DB + `MIGRATION_1_2` + enum string converters | `core/database/essy_pos_database.dart` | Drift `@DriftDatabase` `schemaVersion => 2` with `MigrationStrategy` (`from1To2` creating `sale_refunds` & `sale_refund_items`, `beforeOpen` enabling `PRAGMA foreign_keys = ON` & WAL). |
| `data/local/db/DatabaseInitializer.kt` | Thread-safe first-launch seeding of `"Sampath Grocery & Stores"`, device `C1`, Owner & Cashier accounts, 6 categories, 15 SKUs + `OPENING_STOCK` ledger movements | `core/database/database_initializer.dart` | Async mutex-guarded Dart initializer seeding the exact same starter Sri Lankan shop, categories, 15 products, and `OPENING_STOCK` ledger entries inside one Drift transaction. |
| `data/local/dao/PosDaos.kt` | `ShopDao`, `UserDao`, `ProductDao` (3 split B-Tree search paths), `CartDraftDao`, `SaleDao`, `StockMovementDao`, `SyncEventDao` | `core/database/daos/` (`shop_dao.dart`, `user_dao.dart`, `product_dao.dart`, `cart_draft_dao.dart`, `sale_dao.dart`, `stock_movement_dao.dart`, `sync_event_dao.dart`) | Preserves the 3 split indexed billing queries (`observeProductsFiltered`, `observeProductsByBarcodePrefix` with `barcode >= ? AND barcode < ?`, `observeProductsByNameSearch`) and reactive Drift `Stream`s. |
| `domain/repository/PosRepository.kt` & `data/repository/OfflinePosRepository.kt` | RBAC-enforced offline repository with `checkoutMutex`, `completeCashSale`, `refundSale`, product CRUD/deactivation, stock adjustments, cart draft | `features/*/domain/` interfaces + `core/database/offline_pos_repository.dart` | Preserves async `Mutex` serialization, `client_transaction_id` idempotency, RBAC role checks (`OWNER` / `MANAGER` / `CASHIER`), and single-transaction atomic commits. |
| `domain/usecase/CompleteCashSaleUseCase.kt` | Atomic offline cash checkout use case | `features/checkout/domain/complete_cash_sale_use_case.dart` | Pure Dart domain use case invoked by checkout controller. |
| `data/backup/LocalBackupManager.kt` | SAF JSON v1 backup export/inspect/restore across all 16 tables with canonical SHA-256, in-memory SQLite FK check, TOCTOU fingerprint check | `features/backup/data/local_backup_manager.dart` + `features/backup/domain/backup_storage_destination.dart` | Wire-compatible with Kotlin `essy-pos-local-backup` v1 JSON files! Validates against an isolated in-memory SQLite instance (`sqlite3.openInMemory()`) with `PRAGMA foreign_key_check` before atomic restore. |

---

## 4. Presentation Screens & Controllers

| Kotlin Component | Role in Kotlin Project | Flutter / Dart Replacement | Notes & Adaptation |
| :--- | :--- | :--- | :--- |
| `ui/sell/SellViewModel.kt` | Reactive billing state (`searchQuery`, `categories`, `products`, `cartItems`, `discountCents`, `quickQuantityTarget`, `checkoutState`, `completedReceipt`, double-tap lock) | `features/sell/presentation/sell_controller.dart` | Riverpod `Notifier` / `StreamProvider` graph with granular `select(...)` subscriptions to minimize widget rebuilds on 2 GB RAM devices. |
| `ui/sell/SellScreen.kt` | Adaptive 1-pane (`< 600dp`) / 2-pane (`>= 600dp`) billing UI, category strip, product rows, cart dock/sheet, quick qty, discount, cash checkout, receipt, unknown-barcode product creator | `features/sell/presentation/sell_screen.dart` + `features/cart/presentation/` + `features/checkout/presentation/` | Modularized into focused widgets (`ProductCatalogPane`, `CartPanel`, `CompactCheckoutDock`, `CashCheckoutDialog`, `ReceiptDialog`) + desktop keyboard/scanner focus support. |
| `ui/sell/TouchNumericKeypad.kt` | Zero-IME-lag `>= 52dp` touch keypad | `shared/widgets/touch_numeric_keypad.dart` | Reusable `const`-friendly stateless widget supporting both touch taps and desktop physical numpad keys. |
| `ui/operations/OperationalScreens.kt` (`ProductsSectionRoute`) | Product search, `Show Inactive`, Add/Edit Product dialog, Activate/Deactivate | `features/products/presentation/products_screen.dart` + `product_editor_dialog.dart` | Preserves RBAC read-only mode for `CASHIER` and full CRUD + barcode scan trigger for `OWNER`/`MANAGER`. |
| `ui/operations/OperationalScreens.kt` (`StockSectionRoute`) | Low-stock alert cards, `+ Purchase` restock, `stock_movements` ledger list | `features/inventory/presentation/stock_screen.dart` | Adds full movement type selector (`PURCHASE`, `DAMAGED`, `CUSTOMER_RETURN`, `MANUAL_ADJUSTMENT`) for `OWNER`/`MANAGER`. |
| `ui/operations/OperationalScreens.kt` (`SalesSectionRoute`) | Today's Net Sales / Refunds / Bills summary, receipt search, sale list, Partial/Full `SaleRefundDialog` | `features/sales/presentation/sales_screen.dart` + `sale_refund_dialog.dart` + `features/reports/presentation/daily_summary_card.dart` | Preserves partial/full quantity validation, mandatory reason, optional stock return, and net revenue reporting. |
| `ui/operations/OperationalScreens.kt` (`MoreSectionRoute`) & `BackupRestoreSection.kt` | Language switcher (`en`/`si`/`ta`), sync outbox card, PIN cashier switching, `OWNER`-only Backup & Restore | `features/settings/presentation/more_screen.dart` + `features/cashiers/presentation/` + `features/backup/presentation/backup_restore_card.dart` | Uses `file_picker` native save/open dialogs across Android, Windows, Linux, macOS, and iOS. |

---

## 5. Automated Test Suite Mapping (34 Kotlin Tests -> Equivalent Dart/Flutter Tests)

| Kotlin Test File | Count | Flutter / Dart Test Replacement (`essy_pos_flutter/test/`) |
| :--- | :---: | :--- |
| `core/Phase1CoreFoundationTest.kt` | 3 | `test/core/lkr_money_and_security_test.dart` |
| `data/Phase1DatabaseFoundationTest.kt` | 2 | `test/database/database_foundation_test.dart` |
| `sell/SellCheckoutPersistenceAndEdgeCaseTest.kt` | 5 | `test/features/checkout_persistence_and_edge_case_test.dart` |
| `sell/SellScreenComposeUiTest.kt` | 2 | `test/features/sell_screen_widget_test.dart` |
| `audit/LowEndPerformanceAndQueryPlanAuditTest.kt` | 3 | `test/database/performance_and_query_plan_audit_test.dart` |
| `data/LocalBackupManagerTest.kt` | 9 | `test/features/local_backup_manager_test.dart` |
| `barcode/CameraBarcodeAnalyzerTest.kt` | 3 | `test/core/barcode_deduplicator_and_scanner_test.dart` |
| `operations/ProductManagementAndRefundTest.kt` | 5 | `test/features/product_management_and_refund_test.dart` |
| `locale/LocalizationCompatibilityTest.kt` | 2 | `test/features/localization_compatibility_test.dart` |
