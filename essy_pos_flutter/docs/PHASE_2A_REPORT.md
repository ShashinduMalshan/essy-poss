# Essy POS Flutter — Phase 2A Report: Product & Category Management

**Date**: 2026-12-26 (`Asia/Colombo`)  
**Scope**: Product & Category domain logic, Drift v3 indexed repositories, Riverpod state management, trilingual Material 3 UI screens, 5,000-SKU search performance verification, and shop-level data isolation.  
**Excluded Per Scope**: Cart, Checkout, Sales, and Inventory adjustment workflows (preserved for Phase 2B / Phase 3).  
**Original Kotlin Project (`../app`)**: Preserved 100% untouched.

---

## 1. Implemented Features

### Product Management (`lib/features/products/`)
- **Create Product** (`ProductFormScreen` -> `DriftProductRepository.createProduct`):
  - Exact integer-cent selling price (`> 0`) and optional cost price (`>= 0`) parsed strictly via `LkrMoney.parseToCentsOrNull` (zero `double`).
  - Milli-unit opening stock and minimum stock alert levels parsed via `LkrMoney.parseQuantityToMilliOrNull`, enforcing whole-number rules for non-decimal units (`PCS`, `PACK`, `G`, `ML`) and fractional quantities for `KG` / `L`.
  - Optional SKU (normalized uppercase, `2–32` alphanumeric/dash/dot/underscore) and optional barcode (`3–64` non-whitespace chars), both validated for shop-scoped uniqueness.
  - Atomic single SQLite transaction inserts `products`, `OPENING_STOCK` `stock_movements` (when opening stock `> 0`), and `SyncEvent(PRODUCT, CREATE)`.
- **Edit Product** (`ProductFormScreen` -> `DriftProductRepository.updateProduct`):
  - Updates name, SKU, barcode, category, selling price, cost price, min stock, and unit type while preserving `current_stock_milli`, `sales_count`, and historical `sale_items` price snapshots.
  - Allows retaining an already-assigned inactive category while blocking newly assigning a different inactive category.
- **Product Detail** (`ProductDetailScreen`):
  - Displays selling price, optional cost price, exact integer-cent unit margin (`sellingPriceCents - costPriceCents`), current stock, min stock, SKU, barcode, category (with `Inactive Category` badge if deactivated), and `Asia/Colombo` timestamps.
- **Deactivate / Reactivate Product** (`DriftProductRepository.setProductActiveStatus`):
  - Soft-deactivates products (never permanently deletes so historical sales/stock FK integrity is preserved), clears any unbilled `cart_draft_items` rows for deactivated products atomically, and records `SyncEvent(PRODUCT, UPDATE)`.

### Category Management (`lib/features/categories/`)
- **Create, Edit & List Categories** (`CategoriesScreen` -> `DriftCategoryRepository`):
  - Case-insensitive shop-scoped unique category names, sort ordering, and live `active / total` product counts per category.
- **Safe Deactivation & Accidental Deletion Protection**:
  - `deleteCategoryIfEmpty` counts all products referencing the category inside a transaction and refuses deletion (`PosError(code: 'hasProducts')`) if any products are assigned.
  - Deactivating a category preserves product associations safely; products remain readable and filterable with a clear `Inactive Category` badge.

---

## 2. Architecture

Follows the feature-first Clean Architecture established in Phase 1:
- **Domain (`domain/`)**: Pure Dart immutable models (`ProductModel`, `CategoryModel`, `ProductSearchFilter`, `CreateProductInput`, `UpdateProductInput`), UI-independent validators (`ProductValidator`, `CategoryValidator`), and abstract repository interfaces (`ProductRepository`, `CategoryRepository`).
- **Data (`data/`)**: `DriftProductRepository` and `DriftCategoryRepository` executing transactional Drift/SQLite queries strictly scoped by `shop_id`.
- **Presentation (`presentation/`)**: Riverpod `Provider` / `Notifier` / `StreamProvider` graph (`productRepositoryProvider`, `productFilterControllerProvider`, `filteredProductsProvider`, `productDetailProvider`, `categoryRepositoryProvider`, `allShopCategoriesProvider`, `activeShopCategoriesProvider`) and thin Material 3 screens (`ProductsScreen`, `ProductDetailScreen`, `ProductFormScreen`, `CategoriesScreen`).
- **Routing (`lib/app/router/app_router.dart`)**: Replaced the Phase 1 `/products` placeholder with live `GoRouter` routes: `/products`, `/products/new`, `/products/categories`, `/products/:productId`, `/products/:productId/edit`.

---

## 3. Database Queries, Schema v3 Migration & Indexes

- **Non-Destructive Schema Upgrade (`v2 -> v3`)**:
  - Added nullable `sku TEXT` column on `products` and `UNIQUE INDEX idx_products_shop_sku ON products (shop_id, sku)` via `_migrateFrom2To3()` (preserving all 16 tables, all existing constraints, and all v1/v2 data).
- **Separate Indexed Search Query Paths (Zero Broad `OR` Clauses)**:
  1. **Exact Barcode**: `WHERE p.shop_id = ?1 AND p.barcode = ?2 ... LIMIT 1` -> `SEARCH products USING INDEX idx_products_shop_barcode`
  2. **Barcode Prefix**: `WHERE p.shop_id = ?1 AND p.barcode >= ?2 AND p.barcode < ?3 ... LIMIT ? OFFSET ?` -> `SEARCH products USING INDEX idx_products_shop_barcode`
  3. **SKU Exact / Prefix**: `WHERE p.shop_id = ?1 AND p.sku >= ?2 AND p.sku < ?3 ... LIMIT ? OFFSET ?` -> `SEARCH products USING INDEX idx_products_shop_sku`
  4. **Product Name**: `WHERE p.shop_id = ?1 AND p.is_active = 1 AND p.name_search_key LIKE ?2 ESCAPE '\' ORDER BY ... LIMIT ? OFFSET ?` -> `SEARCH products USING INDEX idx_products_shop_active_name`
  5. **Category Browse**: `WHERE p.shop_id = ?1 AND p.is_active = 1 AND p.category_id = ?2 ... LIMIT ? OFFSET ?` -> `SEARCH products USING INDEX idx_products_shop_category`
- **Bounded Pagination**: Default page size `80` (`LIMIT` / `OFFSET`, capped at `250`), preventing loading thousands of products into memory on 2 GB RAM devices.

---

## 4. Measured Performance Benchmark (5,015 Products in SQLite)

Measured in `test/database/product_search_benchmark_5000_test.dart` against 5,000 generated products + 15 starter SKUs (`5,015` total rows, active + inactive mix across 6 categories):

| Query Path | `EXPLAIN QUERY PLAN` Index Verified | Measured Wall Latency | Budget |
| :--- | :--- | :---: | :---: |
| Exact Barcode Lookup | `idx_products_shop_barcode` | **`3.57 ms`** (`3,569 µs`) | `< 50 ms` |
| Barcode Prefix Search (10 matches) | `idx_products_shop_barcode` | **`1.75 ms`** (`1,752 µs`) | `< 50 ms` |
| SKU Lookup | `idx_products_shop_sku` | **`1.12 ms`** (`1,119 µs`) | `< 50 ms` |
| Name Substring Search (`"cinnamon"`) | `idx_products_shop_active_name` | **`2.73 ms`** (`2,731 µs`) | `< 100 ms` |
| Paginated Category Browse (2 × 80 rows) | `idx_products_shop_category` | **`5.05 ms`** (`5,052 µs`) | `< 100 ms` |

---

## 5. Verification & Test Results

- `flutter pub get`: **Passed**
- `dart run build_runner build --delete-conflicting-outputs`: **Passed** (`essy_pos_database.g.dart` regenerated for v3)
- `flutter gen-l10n`: **Passed** (`en`, `si`, `ta` ARB localizations regenerated with 55+ new Phase 2A keys)
- `flutter analyze`: **Passed (`0` issues found)**
- `flutter test`: **Passed (`30 / 30` tests passing, `0` failed)**:
  - `test/core/lkr_money_time_and_security_test.dart` (`10` tests)
  - `test/database/database_foundation_and_migration_test.dart` (`6` tests — including `v1 -> v3` migration)
  - `test/database/product_search_benchmark_5000_test.dart` (`2` tests — `EXPLAIN QUERY PLAN` + 5,000-SKU latency)
  - `test/features/product_and_category_repository_test.dart` (`6` tests — validation, duplicate barcode/SKU, edit, deactivate/reactivate, category protection & inactive handling, two-shop data isolation, `v2 -> v3` migration)
  - `test/features/navigation_theme_and_localization_test.dart` (`4` tests)
  - `test/features/products_and_categories_widget_test.dart` (`2` tests — end-to-end UI create/search/detail/category flow + Sinhala/Tamil `1.3x` text-scale overflow check on `360 x 640`)
- `flutter build apk --debug`: Verified clean Android Debug APK build.

---

## 6. Known Limitations

- **RBAC Role Gating**: Full Owner/Manager/Cashier PIN switching and UI read-only enforcement for `CASHIER` accounts is scoped for Phase 3; Phase 2A operates using the active shop's primary `OWNER` session resolved at bootstrap.
- **Camera Barcode Scanning**: Triggering the live camera scanner inside `ProductFormScreen` is scoped for Phase 4; manual and USB/Bluetooth HID keyboard-wedge barcode input works immediately in `ProductsScreen` and `ProductFormScreen`.
- **Stock Adjustments**: Editing a product intentionally does not allow overwriting `current_stock_milli`; stock purchases and adjustments are recorded via the immutable stock ledger in Phase 3.

---

## 7. Files Created & Modified

### Created
- `lib/features/categories/domain/category_model.dart`
- `lib/features/categories/domain/category_repository.dart`
- `lib/features/categories/data/drift_category_repository.dart`
- `lib/features/categories/presentation/category_providers.dart`
- `lib/features/categories/presentation/categories_screen.dart`
- `lib/features/products/domain/product_model.dart`
- `lib/features/products/domain/product_repository.dart`
- `lib/features/products/data/drift_product_repository.dart`
- `lib/features/products/presentation/product_providers.dart`
- `lib/features/products/presentation/product_validation_messages.dart`
- `lib/features/products/presentation/products_screen.dart`
- `lib/features/products/presentation/product_detail_screen.dart`
- `lib/features/products/presentation/product_form_screen.dart`
- `test/features/product_and_category_repository_test.dart`
- `test/database/product_search_benchmark_5000_test.dart`
- `test/features/products_and_categories_widget_test.dart`
- `docs/PHASE_2A_REPORT.md`

### Modified
- `lib/core/database/tables/pos_tables.dart` (added nullable `sku` column + `idx_products_shop_sku`)
- `lib/core/database/essy_pos_database.dart` (`schemaVersion = 3`, `_migrateFrom2To3()`, `ShopFoundationSnapshot.activeUserId`)
- `lib/core/database/essy_pos_database.g.dart` (regenerated via `build_runner`)
- `lib/app/router/app_router.dart` (wired `/products`, `/products/new`, `/products/categories`, `/products/:productId`, `/products/:productId/edit`)
- `lib/app/localization/l10n/app_en.arb`, `app_si.arb`, `app_ta.arb` + generated `app_localizations*.dart`
- `test/database/database_foundation_and_migration_test.dart` (verified v3 index & `user_version == 3`)
- `test/features/navigation_theme_and_localization_test.dart` (verified real `ProductsScreen` route)
- `docs/MIGRATION_CHECKLIST.md`, `docs/DATABASE_SCHEMA.md`, `docs/TESTING_REPORT.md`, `README.md`
