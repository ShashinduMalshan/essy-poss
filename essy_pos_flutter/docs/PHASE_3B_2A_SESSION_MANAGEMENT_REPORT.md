# Essy POS — Phase 3B-2A: Authentication Session Management Report

**Date**: 2026-12-26  
**Project**: `essy_pos_flutter`  
**Database Schema**: Drift v7 (no schema migration required)  
**Scope**: Centralized Riverpod `AuthSessionController`, validated startup session restoration, unconditional repository-level `auth_sessions` enforcement (**SEC-04 resolved**), off-main-isolate PBKDF2 PIN verification (`Isolate.run`), throttled inactivity auto-locking (`InactivitySessionService`), and atomic cashier switching with cart/checkout-recovery preservation.  
**Strict Boundaries Preserved**: No Phase 3B-3 UI (login/lock screens) or GoRouter guards added, no Phase 3C work, no added dependencies, no schema changes, original Kotlin reference project untouched.

---

## 1. Architecture Changes

- **Trusted Session Context Abstraction** (`lib/features/authentication/domain/auth_models.dart`):
  - Added `AuthSessionStatus` (`initializing`, `unauthenticated`, `authenticated`, `locked`, `error`) and `AuthErrorCode.sessionNotAuthenticated`.
  - Added `AuthenticatedSessionContext` — an immutable validated context (`shopId`, `shopName`, `userId`, `userFullName`, `phoneOrUsername`, `deviceId`, `role`, `authenticatedAtEpochMs`, `lastActivityEpochMs`, `inactivityLockSeconds`) constructible strictly via `AuthenticatedSessionContext.fromVerifiedSession(AuthSessionModel)` when `session.isAuthenticated == true`.
- **Centralized `AuthSessionController`** (`lib/features/authentication/presentation/auth_providers.dart`):
  - Exposes `authSessionControllerProvider`, `authenticatedSessionContextProvider` (non-null **only** when `status == AuthSessionStatus.authenticated`), and `hasPermissionProvider`.
  - Rewired all downstream providers and screens to derive actor identity exclusively from `authenticatedSessionContextProvider` instead of static `shopFoundationBootstrapProvider`:
    - `activeCartScopeProvider` (`cart_providers.dart`)
    - `authenticatedCheckoutContextProvider` (`checkout_providers.dart`)
    - `authenticatedInventoryContextProvider` (`inventory_providers.dart`)
    - `ProductFormScreen`, `ProductDetailScreen`, `CategoriesScreen`
- **Throttled Inactivity Manager** (`lib/features/authentication/domain/inactivity_session_service.dart`):
  - Uses the shop's persisted `shops.inactivity_lock_seconds` (default `300` seconds; `0` disables auto-lock).
  - Schedules a single resettable one-shot `Timer` (no periodic polling) and throttles SQLite `last_activity_epoch_ms` persistence to once per 15 seconds (`defaultPersistThrottleMs = 15000`) to avoid flash write amplification on low-end Android phones.
  - Wired into `EssyPosApp` (`WidgetsBindingObserver`) to check inactivity on `AppLifecycleState.resumed` and cleanly stop timers on `dispose()`.
- **Off-Main-Isolate PBKDF2** (`lib/core/security/credential_hasher.dart`):
  - Added `CredentialHasher.hashSecretAsync` and `CredentialHasher.verifySecretAsync` using `Isolate.run(...)`, keeping the exact Kotlin-compatible `32000:<base64UrlNoPad(salt16)>:<base64UrlNoPad(dk32)>` format without blocking UI rendering on 60 Hz / 2 GB RAM devices.

---

## 2. Session Lifecycle

1. **Startup Restoration (`initializeSession`)**:
   - Reads `auth_sessions` for the local `(shopId, deviceId)` inside a SQLite transaction (`DriftAuthRepository.restoreSession`).
   - Verifies: `shops` exists, `devices(id, shop_id)` ownership matches, `users.is_active == 1`, `shop_members(shop_id, user_id).is_active == 1`, `session_state == AUTHENTICATED`, and elapsed idle time is within `inactivity_lock_seconds`.
   - Never restores from a cached `SecureCredentialStore` user ID alone.
   - Maps missing / invalid / `LOGGED_OUT` rows to `AuthSessionStatus.unauthenticated`, `LOCKED` or timed-out rows to `AuthSessionStatus.locked` (persisting `LOCKED` in SQLite), and valid rows to `AuthSessionStatus.authenticated`.
2. **PIN Authentication & Unlock (`authenticateWithPin` / `unlockWithPin`)**:
   - Runs `CredentialHasher.verifySecretAsync` via `Isolate.run`, serialized per `userId` with atomic SQL `failed_pin_attempts + 1` lockout enforcement (`5` failures = 30s, `10` failures = 120s).
3. **Inactivity Locking (`lockSession` / `checkInactivityNow`) & Logout (`logout`)**:
   - Both set `authenticatedSessionContextProvider` to `null` immediately and update `auth_sessions` (`LOCKED` / `LOGGED_OUT`) while preserving unfinished `cart_draft_items` and `checkout_sessions`.
   - `logout` also removes `activeCashierUserIdKey` from `SecureCredentialStore`.
4. **Atomic Cashier Switching (`switchCashier`)**:
   - Verifies target cashier's PIN and active shop membership, atomically updates `auth_sessions(device_id)` to the target cashier, and preserves the previous cashier's `cart_draft_items` and `checkout_sessions`. Failed switches leave the current session intact.

---

## 3. Repository Enforcement Points (SEC-04 Resolution)

**SEC-04 Status: RESOLVED (PASS)**

`DriftAuthRepository.authorizeActorInTx` now unconditionally enforces inside the same SQLite transaction as every protected write (with `requireDevice` bypass removed permanently):
1. Active `shops` record.
2. Device ownership (`devices.id = deviceId AND devices.shop_id = shopId`).
3. Active `users` record (`is_active = 1`).
4. Active `shop_members` record (`shop_id`, `user_id`, `is_active = 1`).
5. Active `auth_sessions` record for `device_id` bound to `(shopId, userId)` with `session_state == 'AUTHENTICATED'` (rejects missing, `LOCKED`, `LOGGED_OUT`, or mismatched-user sessions with `sessionNotAuthenticated`).
6. Inactivity expiry check against `shops.inactivity_lock_seconds` (rejects expired sessions with `sessionExpired`).
7. `RolePermissionPolicy.allows(membership.role, permission)`.

| Repository | Enforced Operations |
|---|---|
| `DriftProductRepository` | `createProduct`, `updateProduct`, `setProductActiveStatus` (`manageProducts`) |
| `DriftCategoryRepository` | `createCategory`, `updateCategory`, `setCategoryActiveStatus`, `deleteCategoryIfEmpty` (`manageCategories`) |
| `DriftInventoryRepository` | `recordStockAdjustment` (`manageInventory`, delegated to `authorizeActorInTx`) |
| `DriftCheckoutRepository` | `getOrCreateCheckoutSession`, `completeCashSale` (`createSale`, delegated to `authorizeActorInTx`); `getReceiptBySaleId`, `getReceiptByClientTransactionId`, `watchRecentReceipts` (require live non-expired `AUTHENTICATED` `auth_sessions` row + `devices` ownership + SQL-level `cashier_id` filter) |
| `DriftCashierRepository` | `listShopCashiers`, `createCashier`, `updateCashier`, `resetCashierPin` (`manageCashiers`) |
| `DriftAuthRepository` | `verifyPermissionInDb`, `updateShopSettings` (`manageShopSettings`) |

---

## 4. Database Migration Details

- **No migration required**: Drift Schema **v7** (`18` tables, `48` named indexes) already contained `auth_sessions`, `users` lockout columns, and `shops.inactivity_lock_seconds`.
- `DatabaseInitializer` adds `seedAuthenticatedSession = true` (default) so starter-shop bootstrap seeds a valid `AUTHENTICATED` `auth_sessions` row for the starter owner on `C1`, while tests can pass `seedAuthenticatedSession: false` to test unauthenticated first-boot behavior.

---

## 5. Verification Results

| Check | Result |
|---|---|
| `dart format` | Passed (`44` files checked, `15` formatted) |
| `flutter --no-version-check analyze` | **0 issues** (`2.1s`) |
| `flutter --no-version-check test` | **78/78 passed** (`0` failed, `0` skipped, `13s`) |
| `flutter --no-version-check build apk --debug` | **Succeeded** (`build/app/outputs/flutter-apk/app-debug.apk`, `8.4s`) |

### New Phase 3B-2A Test Coverage (`test/features/auth_session_management_3b2a_test.dart`)
1. Initial unauthenticated startup (including rejection of stale cached user ID without `auth_sessions`), valid restoration, locked/logged-out rejection, inactive user/membership rejection, and wrong-shop device rejection.
2. File-backed SQLite cold restart session persistence, non-blocking off-main-isolate PBKDF2 (`Isolate.run`), and 6-way concurrent wrong-PIN lockout serialization through `AuthSessionController`.
3. Throttled `recordUserActivity` persistence, 300s inactivity auto-lock preserving unfinished carts, wrong-PIN lock persistence, and valid PIN unlock restoration.
4. Atomic cashier switching preserving per-cashier carts, unresolved `checkout_sessions` recovery tokens, and cross-cashier sales/receipt isolation.
5. Full SEC-04 verification proving **all** protected repository operations (products, categories, inventory, checkout, receipts, cashiers, shop settings) reject missing, `LOCKED`, `LOGGED_OUT`, and expired sessions.

---

## 6. Modified / Created Files

### Created
- `lib/features/authentication/domain/inactivity_session_service.dart`
- `lib/features/authentication/presentation/auth_providers.dart`
- `test/features/auth_session_management_3b2a_test.dart`
- `docs/PHASE_3B_2A_SESSION_MANAGEMENT_REPORT.md`

### Modified
- `lib/app/app.dart`
- `lib/core/database/database_initializer.dart`
- `lib/core/security/credential_hasher.dart`
- `lib/features/authentication/domain/auth_models.dart`
- `lib/features/authentication/data/drift_auth_repository.dart`
- `lib/features/cashiers/data/drift_cashier_repository.dart`
- `lib/features/products/data/drift_product_repository.dart`
- `lib/features/products/presentation/product_form_screen.dart`
- `lib/features/products/presentation/product_detail_screen.dart`
- `lib/features/categories/data/drift_category_repository.dart`
- `lib/features/categories/presentation/categories_screen.dart`
- `lib/features/cart/presentation/cart_providers.dart`
- `lib/features/checkout/data/drift_checkout_repository.dart`
- `lib/features/checkout/presentation/checkout_providers.dart`
- `lib/features/inventory/data/drift_inventory_repository.dart`
- `lib/features/inventory/presentation/inventory_providers.dart`
- Test fixtures updated to seed authenticated device sessions for synthetic secondary shops/actors (no assertions weakened):
  - `test/features/atomic_cash_checkout_test.dart`
  - `test/features/auth_rbac_and_cashiers_test.dart`
  - `test/features/checkout_edge_cases_audit_test.dart`
  - `test/features/checkout_reliability_patch_test.dart`
  - `test/features/inventory_audit_verification_test.dart`
  - `test/features/inventory_ledger_repository_test.dart`
  - `test/features/persistent_cart_repository_test.dart`
  - `test/features/product_and_category_repository_test.dart`
  - `test/features/security_hardening_3b11_test.dart`

---

## 7. Remaining Risks (Scoped to Phase 3B-3)

- **UI Lock/Login Screens & GoRouter Redirect Guards**: Intentionally excluded from Phase 3B-2A; until Phase 3B-3 adds `OnboardingScreen`, `PinLockScreen`, `CashiersManagementScreen`, and GoRouter auth guards, unauthenticated/locked terminals rely on repository rejection and null authenticated providers rather than visual route redirection.
- **Global Pointer/Key Activity Listener**: `InactivitySessionService.recordActivity()` and `AuthSessionController.recordUserActivity()` are implemented and lifecycle-wired for app resume; Phase 3B-3 will attach a root `Listener` around the POS shell to forward pointer/keyboard events automatically.
