# Essy POS — Phase 3B-3 Final Integration & Security Audit

**Audit Type**: Strict READ-ONLY Integration & Security Audit  
**Audit Date**: 2026-12-26  
**Audited Commit**: `1f16126` (`HEAD -> main, origin/main`, clean working tree)  
**Verified Baseline**:
- `flutter --no-version-check analyze`: **0 issues** (`1.1s`)
- `flutter --no-version-check test`: **90/90 passed** (`0` failed, `0` skipped, `17s`)
- Drift Schema: **v7** (unchanged) | Kotlin Reference Project: **Untouched**
**Production Code / Schema / Test Modifications Made**: **None** (strictly read-only).

---

## Executive Decision

## **NOT READY FOR PRODUCTION FRESH INSTALL** *(1 HIGH + 1 MEDIUM + 1 LOW findings require a focused Phase 3B-3.1 closure patch before starting Phase 3C)*

All cryptographic, RBAC, SEC-04 repository enforcement, lockout concurrency, GoRouter role-guard, and cart/checkout isolation controls **PASS**. However, direct code tracing uncovered **1 HIGH-severity integration defect (`AUDIT-01`)** where an unmocked fresh installation auto-seeds the demo shop (`setup_completed = 1`, `AUTHENTICATED`) instead of routing to `/onboarding`, plus **1 MEDIUM UX/routing defect (`AUDIT-02`)** where saving shop settings triggers a transient `/splash -> /sell` redirect flash, and **1 LOW async transition race (`AUDIT-03`)**.

---

## 1. Findings Register

| Finding ID | Severity | Status | File & Method | Summary |
|---|---|---|---|---|
| **AUDIT-01** | **HIGH** | **FAIL** | `database_providers.dart:34-45`, `database_initializer.dart:50-57, 103-173`, `auth_providers.dart:117-168` | Production fresh install calls `shopFoundationBootstrapProvider` -> `DatabaseInitializer.ensureInitialized()`, auto-seeding `"Sampath Grocery & Stores"` (`setup_completed = 1`, `AUTHENTICATED`) and bypassing `/onboarding`. |
| **AUDIT-02** | **MEDIUM** | **FAIL** | `shop_settings_providers.dart:89-93`, `auth_providers.dart:202-207`, `app_router.dart:86-90` | `ShopSettingsController.saveSettings` calls `initializeSession()`, transiently setting `AuthSessionStatus.initializing` (`clearSession: true`), which triggers GoRouter to bounce `/more/shop-settings -> /splash -> /sell`. |
| **AUDIT-03** | **LOW** | **NEEDS REVIEW** | `auth_providers.dart:177-292, 324-475` | `AuthSessionController` lacks a monotonic transition epoch counter across `initializeSession`, `authenticateWithPin`, `switchCashier`, `lockSession`, and `logout`; a slow in-flight PBKDF2 completion could overwrite a newer `LOCKED`/`LOGGED_OUT` in-memory state. |

---

## 2. Detailed Finding Analysis

### AUDIT-01 — Fresh Installation Auto-Seeds Demo Shop Instead of Routing to `/onboarding` (`FAIL` / `HIGH`)
- **Code Path**:
  1. `EssyPosApp.build` (`lib/app/app.dart:49`) watches `appRouterProvider`.
  2. `appRouterProvider` (`lib/app/router/app_router.dart:312`) eagerly reads `authSessionControllerProvider`.
  3. `AuthSessionController.build` (`lib/features/authentication/presentation/auth_providers.dart:117-166`) listens to and reads `shopFoundationBootstrapProvider`.
  4. `shopFoundationBootstrapProvider` (`lib/core/database/database_providers.dart:34-45`) unconditionally calls `DatabaseInitializer.ensureInitialized()`, which seeds `"Sampath Grocery & Stores"` with `setupCompleted: true` and `seedAuthenticatedSession: true`.
- **Impact**: On an actual empty Android/desktop installation (without test overrides), the user is logged straight into the demo shop (`/sell`) and never sees `OwnerOnboardingScreen` (`/onboarding`).
- **Recommended Fix**: Decouple production startup from `DatabaseInitializer` auto-seeding: `AuthSessionController.initializeSession()` should inspect `essyPosDatabaseProvider.getPrimaryShop()` directly on startup, transitioning empty DBs to `AuthSessionStatus.onboardingRequired` → `/onboarding` (while keeping `DatabaseInitializer` opt-in for demo/test fixtures).

### AUDIT-02 — Saving Shop Settings Triggers Transient `/splash -> /sell` Redirect (`FAIL` / `MEDIUM`)
- **Code Path**: `ShopSettingsController.saveSettings` (`lib/features/settings/presentation/shop_settings_providers.dart:89-93`) invokes `authSessionControllerProvider.notifier.initializeSession(...)`, which unconditionally sets `status = AuthSessionStatus.initializing` and `clearSession: true` (`auth_providers.dart:202-207`). `_AuthRouterRefreshNotifier` triggers GoRouter `redirect`, ejecting the owner from `/more/shop-settings` to `/splash` and then `/sell`.
- **Recommended Fix**: Add `AuthSessionController.refreshActiveSessionMetadata()` to reload `shopName` and `inactivityLockSeconds` and restart `InactivitySessionService` in place without leaving `AuthSessionStatus.authenticated`.

### AUDIT-03 — Missing Transition Epoch Guard Across Concurrent Session Mutations (`NEEDS REVIEW` / `LOW`)
- **Code Path**: `AuthSessionController` (`auth_providers.dart:177-475`) deduplicates concurrent `initializeSession` calls via `_inFlightInit`, but does not guard against `lockSession()` or `logout()` occurring while an async `initializeSession()` or off-isolate `authenticateWithPin()` is in flight.
- **Recommended Fix**: Track `int _transitionEpoch = 0`, increment on every session state transition (`initializeSession`, `authenticateWithPin`, `switchCashier`, `lockSession`, `logout`), and discard stale async completions whose captured epoch no longer matches.

---

## 3. Section-by-Section Audit Verification Matrix

### Section 2 — Authentication & Onboarding Audit

| # | Requirement | Status | Source & Test Evidence |
|---|---|---|---|
| 1 | Fresh installation routes to onboarding | **FAIL** | Blocked by **AUDIT-01** (`shopFoundationBootstrapProvider` auto-seeds starter shop in production; only passes when provider is overridden in tests). |
| 2 | Owner and shop creation is atomic | **PASS** | `DriftAuthRepository.registerOwnerAndShop` (`drift_auth_repository.dart:99-190`) writes `shops`, `devices`, `users`, `shop_members`, and `auth_sessions` in one `_db.transaction(...)`; failure leaves zero partial rows (`onboarding_and_auth_ui_3b3_step2_test.dart`). |
| 3 | Setup completion occurs only after successful creation | **PASS** | `setupCompleted: true` is committed inside the same atomic transaction (`drift_auth_repository.dart:122`); verified on simulated DB failure (`onboarding_and_auth_ui_3b3_step2_test.dart`). |
| 4 | Application restart restores correct session state | **PASS** | File-backed SQLite cold close/reopen verified for `AUTHENTICATED`, `LOCKED`, and `LOGGED_OUT` (`auth_session_management_3b2a_test.dart`, `auth_rbac_and_cashiers_test.dart`). |
| 5 | No-shop and incomplete-setup states handled correctly | **PASS** | `AuthSessionController._initializeSessionInternal` (`auth_providers.dart:223-249`) & `DriftAuthRepository.restoreSession` (`drift_auth_repository.dart:551-557`) reject `shop == null` and `!shop.setupCompleted` (`auth_integration_and_routing_3b3_step1_test.dart`). |
| 6 | PINs never stored in plaintext | **PASS** | `OwnerOnboardingScreen`, `CashiersManagementScreen`, `DriftAuthRepository`, and `DriftCashierRepository` hash via `CredentialHasher.hashSecretAsync` and clear controllers after submit; zero plaintext PINs in SQLite or logs (`onboarding_and_auth_ui_3b3_step2_test.dart`, `auth_rbac_and_cashiers_test.dart`). |
| 7 | PIN hashing remains Kotlin-compatible | **PASS** | `CredentialHasher` (`32000:<base64UrlNoPad(salt16)>:<base64UrlNoPad(dk32)>`, `PBKDF2-HMAC-SHA256`, constant-time compare, `Isolate.run`) verified bit-for-bit against Kotlin test vectors (`lkr_money_time_and_security_test.dart`). |
| 8 | Incorrect PIN attempts trigger correct lockout | **PASS** | `PinLockoutPolicy` (`5` failures = 30s, `10` failures = 120s) persisted in `users.failed_pin_attempts` & `pin_locked_until_epoch_ms`; live UI countdown verified (`onboarding_and_auth_ui_3b3_step2_test.dart`, `auth_rbac_and_cashiers_test.dart`). |
| 9 | Concurrent PIN attempts cannot bypass lockout | **PASS** | Per-`userId` `_serializedUser` lock + atomic SQL `UPDATE users SET failed_pin_attempts = failed_pin_attempts + 1` verified with 6-way concurrent attacks on file-backed SQLite (`security_hardening_3b11_test.dart`, `auth_session_management_3b2a_test.dart`). |

### Section 3 — Session Lifecycle Audit

| # | Requirement | Status | Source & Test Evidence |
|---|---|---|---|
| 1 | Startup session restoration | **PASS** | `DriftAuthRepository.restoreSession` (`drift_auth_repository.dart:507-583`) validates `shops`, `setup_completed`, `devices`, `users`, `shop_members`, `session_state`, and timeout. |
| 2 | Valid authenticated session | **PASS** | `AuthenticatedSessionContext.fromVerifiedSession` (`auth_models.dart:138-159`) & `authenticatedSessionContextProvider`. |
| 3 | Locked session | **PASS** | Sets `auth_sessions.session_state = LOCKED`, clears `authenticatedSessionContextProvider`, preserves carts & `checkout_sessions`, routes to `/lock`. |
| 4 | Logged-out session | **PASS** | Sets `auth_sessions.session_state = LOGGED_OUT`, deletes `activeCashierUserIdKey` from `SecureCredentialStore`, routes to `/login`, preserves carts. |
| 5 | Expired session | **PASS** | Checked in both `restoreSession`, `authorizeActorInTx`, `_resolveActiveMemberRole`, and `InactivitySessionService.checkInactivityNow`. |
| 6 | Inactivity timeout | **PASS** | Uses `shops.inactivity_lock_seconds` (default `300s`, `0` = disabled), 15s SQLite write throttle, single resettable one-shot `Timer`. |
| 7 | App background / foreground transitions | **PASS** | `_EssyPosAppState.didChangeAppLifecycleState` (`app.dart:33-42`) calls `persistActivityOnPause()` on `paused` and `checkInactivityNow()` on `resumed` (`auth_integration_and_routing_3b3_step1_test.dart`). |
| 8 | Timer cancellation and disposal | **PASS** | Cached `_inactivityService.stopTracking()` in `_EssyPosAppState.dispose`, `ref.onDispose(service.dispose)`, lockout timers cancelled in `CashierLoginScreen`/`PinLockScreen` `dispose()`; zero pending timers across all widget tests. |
| 9 | Cashier switching | **PASS** | Atomic `auth_sessions` switch + in-memory `CheckoutController` & `InventoryActionController` reset via `ref.watch(authenticatedSessionContextProvider.select(...))` while preserving SQLite carts & `checkout_sessions` (`auth_integration_and_routing_3b3_step1_test.dart`). |
| 10 | Device & shop ownership validation | **PASS** | Unconditionally enforced in `authorizeActorInTx` (`drift_auth_repository.dart:728-741`), `restoreSession`, and `_resolveActiveMemberRole`. |
| 11 | Session recovery after database restart | **PASS** | Verified on file-backed SQLite across close/reopen (`auth_session_management_3b2a_test.dart`, `cashier_management_and_shop_settings_3b3_step3_test.dart`). |
| 12 | Races between startup / login / lock / logout / switch | **NEEDS REVIEW** | See **AUDIT-02** (`ShopSettingsController` calling `initializeSession`) and **AUDIT-03** (missing `_transitionEpoch` guard). |

### Section 4 — Routing & Authorization Audit

| # | Requirement | Status | Source & Test Evidence |
|---|---|---|---|
| 1 | `/splash`, `/onboarding`, `/login`, `/lock` route guards | **PASS** | `resolveAuthRedirect` (`app_router.dart:78-126`) + `_AuthRouterRefreshNotifier` (`app_router.dart:301-328`). |
| 2 | Authenticated POS routes & catalog read guards | **PASS** | `activeCartScopeProvider`, `authenticatedCheckoutContextProvider`, `authenticatedInventoryContextProvider`, `filteredProductsProvider`, `productDetailProvider`, `allShopCategoriesProvider`, and `activeShopCategoriesProvider` all gate on `authenticatedSessionContextProvider`. |
| 3 | `/more/cashiers` & `/more/shop-settings` OWNER-only enforcement | **PASS** | Enforced in GoRouter (`app_router.dart:102-109`), More tab UI (`hasPermissionProvider`), AND SQLite transactions (`DriftCashierRepository`, `DriftAuthRepository.updateShopSettings`); verified for `OWNER`, `MANAGER`, and `CASHIER` (`cashier_management_and_shop_settings_3b3_step3_test.dart`). |
| 4 | Manual URL navigation blocked for unauthorized roles | **PASS** | `resolveAuthRedirect` redirects `CASHIER`/`MANAGER` away from `/more/cashiers`, `/more/shop-settings`, `/products/new`, `/products/*/edit`, `/products/categories`, `/stock/receive`, `/stock/adjust`. |
| 5 | Stale/cached user ID cannot establish authentication | **PASS** | Verified in `auth_session_management_3b2a_test.dart` (stale `SecureCredentialStore` `activeCashierUserIdKey` with no `auth_sessions` row remains `unauthenticated`). |
| 6 | Redirects do not loop | **PASS** | Exhaustively verified across all 8 auth/role states × 16 routes (1-hop fixed-point guarantee in `auth_integration_and_routing_3b3_step1_test.dart`). |

---

## 4. Recommended Next Step

Execute a focused **Phase 3B-3.1 Audit Closure Patch** addressing **AUDIT-01**, **AUDIT-02**, and **AUDIT-03** with regression tests before closing Phase 3B and starting Phase 3C.
