# Essy POS — System Architecture

## 1. Executive Summary & Target Persona
**Essy POS** is an offline-first Android Point of Sale application purpose-built for Sri Lankan neighborhood grocery shops (*kades*). During morning and evening rush hours, cashiers handle queues of customers buying 3–15 items with cash, often on budget Android phones (2 GB RAM, quad/octa-core Cortex-A53/A55, 720p 60 Hz screen, unstable 3G/4G connectivity, Android 8.0+).

### Core Architectural Guarantees
1. **Zero-Network Billing & Scanning**: Cash sales, partial/full refunds, CameraX + ZXing 1D barcode scanning, product management, and SAF local backup/restore all operate 100% offline.
2. **Exact Monetary & Quantity Arithmetic**: All monetary amounts are stored and calculated as `Long` minor units (**LKR cents**, where `Rs. 150.50` = `15050L`) and quantities as `Long` milli-units (`1 unit = 1000L`). `Float` and `Double` are strictly prohibited in financial logic.
3. **Immutable Historical Records**: Completed sales, append-only refund records (`sale_refunds` + `sale_refund_items`), and stock ledger entries (`stock_movements`) never overwrite historical price snapshots or delete past transactions.
4. **2 GB RAM Budget Discipline**: Bounded SQLite indexed queries (`LIMIT 80` billing, `LIMIT 250` management), 2 MB capped SQLite WAL page cache, `@Immutable` UI models with Kotlin 2.1 Compose Strong Skipping, pure-JVM `com.google.zxing:core` luminance decoding (avoiding multi-megabyte ML Kit vision models or Google Play Services dependencies), and custom inline vector icons (`2.30 MB` R8-shrunk release APK).

---

## 2. Layered Clean Architecture (Pragmatic MVVM)

```text
lk.essypos.app
├── core/
│   ├── barcode/         # GroceryBarcodeDecoder (ZXing YUV), BarcodeScanDeduplicator, CameraBarcodeAnalyzer
│   ├── common/          # LkrMoney (exact cents/milli-units), TimeProvider (Asia/Colombo)
│   ├── designsystem/    # Material 3 EssyPosTheme, Color tokens, Typography (tnum), EssyIcons
│   ├── locale/          # AppLanguage (en/si/ta) & LocalePreferenceManager (ConfigurationContext wrapper)
│   ├── security/        # CredentialHasher (PBKDF2-HMAC-SHA256), KeystoreTokenVault (AES-256-GCM)
│   └── sync/            # OutboxSyncWorker (WorkManager background sync foundation)
├── data/
│   ├── backup/          # LocalBackupManager, BackupStorageDestination, SafUriBackupDestination
│   ├── local/
│   │   ├── db/          # EssyPosDatabase (v2 + MIGRATION_1_2), PosTypeConverters, DatabaseInitializer
│   │   ├── dao/         # ShopDao, UserDao, ProductDao, CartDraftDao, SaleDao, StockMovementDao, SyncEventDao
│   │   └── entity/      # 16 normalized SQLite entities with FKs & composite B-Tree indices
│   └── repository/      # OfflinePosRepository (RBAC enforcement + atomic Room @Transaction writes)
├── di/                  # Hilt modules (DatabaseModule, RepositoryModule)
├── domain/
│   ├── model/           # Immutable domain models (ProductItem, CartLineItem, RefundLineRequest, PosEnums)
│   ├── repository/      # PosRepository interface
│   └── usecase/         # CompleteCashSaleUseCase
└── ui/
    ├── barcode/         # BarcodeScannerDialog (CameraX PreviewView + torch toggle + permission/fallback UI)
    ├── navigation/      # 5-tab Bottom Navigation (Sell, Products, Stock, Sales, More)
    ├── operations/      # ProductsSectionRoute, StockSectionRoute, SalesSectionRoute, MoreSectionRoute, BackupRestoreSection
    └── sell/            # SellScreen (adaptive 1-pane/2-pane), SellViewModel, TouchNumericKeypad
```

---

## 3. Subsystem Designs Added in Milestone 2

### 3.1 Local Backup & Restore (`data/backup`)
- **`BackupStorageDestination` Gateway**: Decouples backup serialization/validation from the underlying transport (`SafUriBackupDestination` for Android Storage Access Framework today; ready for optional Google Drive / REST cloud object storage later).
- **Two-Phase Validation & TOCTOU Protection**:
  1. `inspect()` parses the bounded (`<= 16 MiB`) UTF-8 JSON envelope, verifies the canonical `SHA-256` payload checksum, checks schema/table column compatibility (`v1` 14-table and `v2` 16-table forward compatibility), loads all rows into an isolated in-memory `SQLiteDatabase.create(null)` with `PRAGMA foreign_keys = ON`, runs `PRAGMA foreign_key_check`, and computes a file `fingerprint`.
  2. `restoreFrom()` re-verifies the file `fingerprint` in constant time (preventing file-swap races after preview), verifies `UserRole.OWNER` authorization, and replaces all tables inside a single Room `withTransaction` block—rolling back cleanly if any SQLite constraint fails.

### 3.2 Real-Time CameraX + ZXing Barcode Scanner (`core/barcode`, `ui/barcode`)
- **Why ZXing Core (`3.5.3`) over ML Kit Barcode Scanning**:
  - Works 100% offline on first boot with zero Google Play Services requirement (essential for budget/AOSP phones in rural shops where Play Services model downloads stall).
  - Adds only `~350 KB` to the R8-minified APK (`2.30 MB` total release APK vs. 8–16 MB for bundled ML Kit native `.so` models).
- **Pipeline**: CameraX `ImageAnalysis` (`960x540`, `STRATEGY_KEEP_ONLY_LATEST`) -> single background thread executor -> extracts contiguous Y (luminance) plane into a reusable buffer -> crops central `85% x 60%` scan band (with 90-degree clockwise portrait rotation fallback) -> `BarcodeScanDeduplicator` (2,000 ms cooldown for identical codes, instant pass-through for distinct codes) -> `finally { image.close() }` -> main-thread callback -> auto-adds matching product to cart or prompts to create a new product with pre-filled barcode.

### 3.3 Append-Only Partial & Full Refunds (`sale_refunds`, `sale_refund_items`)
- Original `sales` and `sale_items` rows are never deleted or had their prices/quantities overwritten.
- `OfflinePosRepository.refundSale` runs under `checkoutMutex` + Room `withTransaction`:
  - Enforces `OWNER` or `MANAGER` RBAC permission.
  - Sums prior `sale_refund_items` for the target sale and rejects any line request exceeding `soldQuantityMilli - alreadyRefundedQuantityMilli`.
  - Calculates exact pro-rata discount-adjusted refund cents (preventing 1-cent rounding drift when refunding the final remaining quantity).
  - Optionally restores inventory via `StockMovementType.CUSTOMER_RETURN` ledger movements, updates `sales.status` (`PARTIALLY_REFUNDED` or `REFUNDED`), records a `SyncOperation.REVERSE` outbox event, and updates `observeDailySummary()` net revenue immediately.

### 3.4 Trilingual Runtime Localization (`en`, `si`, `ta`)
- All UI strings reside in `res/values/strings.xml`, `res/values-si/strings.xml` (Sinhala), and `res/values-ta/strings.xml` (Tamil).
- `LocalePreferenceManager` wraps `MainActivity.attachBaseContext` and provides a reactive Compose `LocalContext` override so cashiers can switch between **English**, **සිංහල**, and **தமிழ்** instantly offline without restarting the app.
