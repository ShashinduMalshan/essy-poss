# Essy POS — Phase 3B-1 Implementation Report

**Date**: 2026-12-26  
**Project**: `essy_pos_flutter`  
**Scope**: Drift Schema v7 migration, Offline-First Authentication & Cashier repositories, Centralized `RolePermissionPolicy` RBAC enforcement inside SQLite repository transactions, and comprehensive automated tests.  
**Boundaries Preserved**: Zero UI/GoRouter screen modifications (Phase 3B-2 / 3B-3 untouched), zero Phase 3C work, zero added dependencies, original Kotlin project untouched.

---

## 1. Exact Database Migration Behavior (`v6 -> v7`)

Implemented in `EssyPosDatabase._migrateFrom6To7()` (`lib/core/database/essy_pos_database.dart`):
- **Schema Version**: `6 -> 7` (18 tables, 48 named SQLite indexes).
- **`users` table (additive columns, guarded by `PRAGMA table_info`)**:
  - `failed_pin_attempts INTEGER NOT NULL DEFAULT 0`
  - `pin_locked_until_epoch_ms INTEGER` (nullable UTC epoch ms cooldown)
  - `pin_updated_at_epoch_ms INTEGER` (nullable audit timestamp)
- **`shops` table (additive columns, guarded by `PRAGMA table_info`)**:
  - `inactivity_lock_seconds INTEGER NOT NULL DEFAULT 300`
  - `setup_completed INTEGER NOT NULL DEFAULT 1 CHECK (setup_completed IN (0, 1))`
- **New `auth_sessions` table**:
  - `device_id TEXT NOT NULL PRIMARY KEY REFERENCES devices(id) ON DELETE CASCADE`
  - `shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE`
  - `user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE`
  - `session_state TEXT NOT NULL` (`AUTHENTICATED`, `LOCKED`, `LOGGED_OUT`)
  - `last_activity_epoch_ms`, `authenticated_at_epoch_ms`, `updated_at_epoch_ms`
  - Index: `idx_auth_sessions_shop_user (shop_id, user_id)`
- **Data Preservation**: Completely non-destructive; verified on a real file-backed SQLite database (`legacy_v6.db`) preserving existing `shops`, `users`, `products`, `cart_draft_items`, and `checkout_sessions`.

---

## 2. Security & Repository-Level RBAC Enforcement Points

Centralized policy: `RolePermissionPolicy` (`lib/features/authentication/domain/auth_models.dart`), enforced inside SQLite transactions via `DriftAuthRepository.authorizeActorInTx` and per-repository checks (never UI-only):

| Domain / Operation | Required `PosPermission` | Allowed Roles | Enforcement Location |
|---|---|---|---|
| Offline PIN Auth & Cashier Switching | Active `users` + active `shop_members` | `OWNER`, `MANAGER`, `CASHIER` | `DriftAuthRepository.authenticateByPin` / `switchCashier` (`PBKDF2-HMAC-SHA256`, 32,000 iterations, 5-failure 30s / 10-failure 120s cooldown) |
| Cash Checkout | `createSale` | `OWNER`, `MANAGER`, `CASHIER` | `DriftCheckoutRepository.completeCashSale` & `_validateAuthenticatedContextInTx` |
| Sales History & Receipt Access | `viewAllShopSales` vs `viewOwnSales` | `OWNER`/`MANAGER` (all shop sales), `CASHIER` (own sales only) | `DriftCheckoutRepository.watchRecentReceipts` & `getReceiptBySaleId` (`requestingUserId`) |
| Product Create / Edit / Status | `manageProducts` | `OWNER`, `MANAGER` | `DriftProductRepository.createProduct`, `updateProduct`, `setProductActiveStatus` |
| Category Create / Edit / Status / Delete | `manageCategories` | `OWNER`, `MANAGER` | `DriftCategoryRepository.createCategory`, `updateCategory`, `setCategoryActiveStatus`, `deleteCategoryIfEmpty` |
| Inventory Receiving & Adjustments | `manageInventory` | `OWNER`, `MANAGER` | `DriftInventoryRepository._validateContextInTx` |
| Cashier Management & PIN Resets | `manageCashiers` + **Last-Owner Protection** | `OWNER` only | `DriftCashierRepository.listShopCashiers`, `createCashier`, `updateCashier`, `resetCashierPin` |
| Shop Settings (Name, Lock Timeout) | `manageShopSettings` | `OWNER` only | `DriftAuthRepository.updateShopSettings` |

---

## 3. Verification Results

| Command | Exit Code | Result |
|---|---|---|
| `dart format` | `0` | Formatted all new/modified Phase 3B-1 Dart files |
| `dart run build_runner build --delete-conflicting-outputs` | `0` | 943 outputs generated cleanly (`24.1s`) |
| `flutter --no-version-check analyze` | `0` | `No issues found! (ran in 1.4s)` |
| `flutter --no-version-check test --reporter expanded` | `0` | **69/69 passed** (`0` failed, `0` skipped, ~10s) |
| `flutter --no-version-check build apk --debug` | `0` | `✓ Built build/app/outputs/flutter-apk/app-debug.apk` (`8.8s`) |

### New Phase 3B-1 Tests (`test/features/auth_rbac_and_cashiers_test.dart`, 4 comprehensive tests)
1. Owner onboarding with salted PBKDF2 hash (verified zero plaintext PIN), 4 wrong PINs (`invalidPin`), 5th failure 30s lockout (`pinLockedOut`), rejection of correct PIN during cooldown, and recovery + counter reset after cooldown.
2. Full `OWNER` / `MANAGER` / `CASHIER` RBAC matrix across cashiers, shop settings, last-owner protection, products, categories, inventory adjustments, checkout, and cashier-scoped sales history.
3. Cross-shop membership isolation + cashier switching preserving unfinished `cart_draft_items`.
4. Real file-backed `v6 -> v7` migration preserving existing cart drafts and `checkout_sessions`, plus inactivity auto-lock across restart and logout state transition.

---

## 4. Files Created / Modified

### Created
- `lib/features/authentication/domain/auth_models.dart`
- `lib/features/authentication/domain/auth_repository.dart`
- `lib/features/authentication/data/drift_auth_repository.dart`
- `lib/features/cashiers/domain/cashier_models.dart`
- `lib/features/cashiers/domain/cashier_repository.dart`
- `lib/features/cashiers/data/drift_cashier_repository.dart`
- `test/features/auth_rbac_and_cashiers_test.dart`
- `docs/PHASE_3B_1_IMPLEMENTATION_REPORT.md`

### Modified
- `lib/core/constants/pos_enums.dart` (`AuthSessionState`)
- `lib/core/database/tables/pos_tables.dart` (`Shops`, `Users`, `AuthSessions`)
- `lib/core/database/essy_pos_database.dart` (`schemaVersion = 7`, `expectedTableNamesV7`, `_migrateFrom6To7`)
- `lib/core/database/essy_pos_database.g.dart` (regenerated)
- `lib/features/checkout/domain/checkout_repository.dart` & `lib/features/checkout/data/drift_checkout_repository.dart`
- `lib/features/inventory/data/drift_inventory_repository.dart`
- `lib/features/products/domain/product_model.dart`, `product_repository.dart`, & `drift_product_repository.dart`
- `lib/features/categories/domain/category_repository.dart` & `drift_category_repository.dart`
- `test/database/database_foundation_and_migration_test.dart` (18 tables, `idx_auth_sessions_shop_user`, v7)
- `test/features/product_and_category_repository_test.dart` (v7 + Shop B owner membership fixture)
- `test/features/persistent_cart_repository_test.dart` (v7)
- `test/features/inventory_ledger_repository_test.dart` (v7)

---

## 5. Remaining Risks & Next Phase
- **Optional `userId` on Legacy Product/Category Update Signatures**: `UpdateProductInput.userId`, `setProductActiveStatus(userId: ...)`, and `CategoryRepository` `userId` parameters are currently optional to avoid breaking Phase 2A UI callers before Phase 3B-2 wires `AuthSessionController`. In **Phase 3B-2**, all UI/controller callers will pass the authenticated `userId` from `AuthSessionController`, after which `userId` can be made required.
- **PBKDF2 Off-Main-Isolate Dispatch**: Interactive PIN verification runs synchronously on the calling isolate in repositories; **Phase 3B-2** (`AuthSessionController`) will dispatch interactive login verification via `Isolate.run` where appropriate so low-end 60 Hz UI frames stay smooth.
