# Essy POS — Phase 3B-2A Integration Audit & Phase 3B-3 UI Design

**Date**: 2026-12-26  
**Project**: `essy_pos_flutter`  
**Audited Baseline Commit**: `5f95602`  
**Verified Baseline**: `flutter analyze`: **0 issues** (`1.2s`) | `flutter test`: **78/78 passed** (`12s`) | Schema: **v7**  
**Document Type**: Read-Only Integration Audit (Part A) & Phase 3B-3 UI/Navigation Specification (Part B) — Zero Production Code, Schema, or Dependency Changes Made.

---

## Executive Readiness Decision

## **READY FOR PHASE 3B-3** *(with 3 targeted wiring refinements folded into Phase 3B-3 Step 1)*

The Phase 3B-2A backend, Drift v7 schema, `AuthSessionController`, `InactivitySessionService`, off-isolate PBKDF2 (`Isolate.run`), and unconditional SEC-04 repository enforcement are solid and verified across `78/78` passing tests. No blocking architectural defects exist. The 5 integration findings below (1 expected Phase 3B-3 route guard gap, 1 medium in-memory controller reset on cashier switch, and 3 low-severity startup/activity wiring items) are cleanly addressed in Step 1 of the Phase 3B-3 implementation plan.

---

# Part A — Phase 3B-2A Final Integration Audit (Read-Only)

## 1. Integration Audit Matrix

| # | Audit Area | Status | Source Evidence | Key Finding / Notes |
|---|---|---|---|---|
| 1 | **App Startup & DB Initialization** | **PASS** *(2 low notes)* | `lib/main.dart`, `lib/app/app.dart`, `database_providers.dart`, `database_initializer.dart` | Non-blocking first frame; `DatabaseInitializer._inFlightInitialization` deduplicates concurrent init. See **INT-01** (production onboarding vs starter seed) and **INT-02** (duplicate bootstrap listeners). |
| 2 | **AuthSessionController Lifecycle** | **PASS** *(1 medium note)* | `lib/features/authentication/presentation/auth_providers.dart`, `checkout_providers.dart`, `inventory_providers.dart` | Strict 5-state machine (`initializing`, `unauthenticated`, `authenticated`, `locked`, `error`) and `authenticatedSessionContextProvider` gating. See **INT-03** (`CheckoutController` / `InventoryActionController` in-memory state reset on cashier switch). |
| 3 | **Provider Initialization & Disposal** | **PASS** | `database_providers.dart:16-20`, `auth_providers.dart:28-35`, `app_router.dart:184-188`, `app.dart:23-47` | `db.close`, `service.dispose`, `router.dispose`, and `_EssyPosAppState.dispose` (using cached `_inactivityService`) release all handles cleanly with zero pending timers across all 9 widget tests. |
| 4 | **InactivitySessionService Timer Lifecycle** | **PASS** *(1 low note)* | `lib/features/authentication/domain/inactivity_session_service.dart` | Single resettable one-shot `Timer` (no periodic polling), 15s SQLite write throttle, kiosk disable (`<= 0`), clean `stopTracking()`. See **INT-04** (global pointer/keyboard `Listener` hook for Phase 3B-3). |
| 5 | **App Background / Foreground Transitions** | **PASS** | `lib/app/app.dart:33-40` | `WidgetsBindingObserver.didChangeAppLifecycleState(resumed)` calls `checkInactivityNow()`. Phase 3B-3 should also persist `touchSessionActivity` on `paused` so OS background kills keep accurate timestamps. |
| 6 | **Session Expiration & Restoration** | **PASS** | `drift_auth_repository.dart:507-583`, `auth_providers.dart:139-195` | Atomically checks `shops`, `devices(id, shop_id)`, `users.is_active`, `shop_members.is_active`, `session_state`, and `inactivity_lock_seconds`. Stale `SecureCredentialStore` user ID alone cannot restore a session (`auth_session_management_3b2a_test.dart`). |
| 7 | **Rapid Repeated Authentication Attempts** | **PASS** | `drift_auth_repository.dart:34-55, 208-431` | Per-`userId` `_serializedUser` lock + atomic SQL `failed_pin_attempts + 1` + off-isolate `CredentialHasher.verifySecretAsync`. Phase 3B-3 PIN keypad should also disable input while `state.isBusy == true`. |
| 8 | **Cashier Switching During Unfinished Checkout** | **PASS** *(tied to INT-03)* | `auth_providers.dart:262-308`, `drift_checkout_repository.dart`, `auth_session_management_3b2a_test.dart` | SQLite `cart_draft_items` and `checkout_sessions` are strictly isolated by `(shop_id, cashier_id, device_id)`. Watching `authenticatedSessionContextProvider` in `CheckoutController.build()` will also clear stale in-memory `lastReceipt` across switches (**INT-03**). |
| 9 | **Protected Route Access During Initialization** | **NEEDS PHASE 3B-3** *(Expected)* | `lib/app/router/app_router.dart`, `product_providers.dart`, `category_providers.dart` | **INT-05**: No GoRouter `redirect` guard yet (intentionally deferred to Phase 3B-3); catalog read providers still read `shopId` from `shopFoundationBootstrapProvider` instead of `authenticatedSessionContextProvider`. |
| 10 | **Database Closure & Restart Behavior** | **PASS** | `auth_session_management_3b2a_test.dart`, `checkout_edge_cases_audit_test.dart` | Verified on real file-backed SQLite across cold close/reopen: `auth_sessions`, lockout counters, carts, and checkout recovery tokens persist accurately. |

## 2. Detailed Integration Findings to Resolve in Phase 3B-3 Step 1

- **INT-05 (HIGH — Planned Phase 3B-3 Core Requirement)**: `app_router.dart` currently starts directly at `/sell` without an auth `redirect` guard, and `filteredProductsProvider`, `productDetailProvider`, `allShopCategoriesProvider`, and `activeShopCategoriesProvider` read `shopId` from `shopFoundationBootstrapProvider`.
  - **Fix**: Add reactive GoRouter `redirect` + `refreshListenable` bound to `authSessionControllerProvider` (routing `initializing` → `/splash`, `onboardingRequired` → `/onboarding`, `unauthenticated` → `/login`, `locked` → `/lock`, `authenticated` → `/sell`) AND switch the 4 catalog read providers to read `shopId` from `authenticatedSessionContextProvider`.
- **INT-03 (MEDIUM)**: `CheckoutController.build()` and `InventoryActionController.build()` do not watch `authenticatedSessionContextProvider`, so switching from Cashier A to Cashier B leaves Cashier A's in-memory `lastReceipt` / `clientTransactionId` / `pendingOperationId` in memory until the next action.
  - **Fix**: Watch `authenticatedSessionContextProvider?.userId` inside `CheckoutController.build()` and `InventoryActionController.build()` so cashier switches, lock, and logout cleanly reset in-memory controller state without touching SQLite carts or `checkout_sessions`.
- **INT-01 (LOW)**: `DatabaseInitializer` auto-seeds a demo shop on an empty DB.
  - **Fix**: Introduce an onboarding bootstrap mode (`setup_completed == 0` or empty `shops` → `AuthSessionStatus.onboardingRequired`) while preserving `DatabaseInitializer` for existing tests and offering an optional "Try Sample Sri Lankan Kade" action on `OnboardingScreen` if desired.
- **INT-02 (LOW)**: Both `EssyPosApp.build()` and `AuthSessionController.build()` listen to `shopFoundationBootstrapProvider`.
  - **Fix**: Consolidate initialization listening strictly in `AuthSessionController` with an in-flight guard so startup triggers once cleanly.
- **INT-04 (LOW)**: No root touch/keyboard `Listener` feeds `recordUserActivity()` yet.
  - **Fix**: Wrap `AdaptivePosScaffold` in a translucent `Listener(onPointerDown: ...)` + keyboard hook calling `authSessionControllerProvider.notifier.recordUserActivity()` (already throttled to 15s SQLite writes).

---

# Part B — Phase 3B-3 UI & Session-Aware Navigation Design

## 1. Design Principles (Sri Lankan Kade Rush-Hour UX)

- **Zero clutter, high contrast**: Reuse `EssyTheme` (**Kade Emerald** primary, **Harvest Amber** secondary, high-contrast Light-first + Dark theme, `tabularFigures` for PIN/money).
- **Large touch targets**: Minimum `48dp × 48dp` everywhere; **PIN keypad buttons `64dp × 56dp`** (phone) / **`72dp × 64dp`** (tablet/desktop) with 12dp spacing for effortless one-handed thumb entry.
- **Zero unnecessary animations**: Instant `NoTransitionPage` route transitions and lightweight state updates to stay smooth at 60 Hz on 2 GB RAM Android phones.
- **Responsive Phone & Tablet/Desktop**:
  - Phone (`< 600dp`): Centered single-column form/keypad (`maxWidth: 420dp`) with safe keyboard insets (`SingleChildScrollView`).
  - Tablet/Desktop (`>= 600dp`): Split two-column auth layout (shop branding + active cashier cards on left, numeric PIN pad on right) and full-width staff management table/cards.
- **Trilingual Localization**: Every label, button, role badge, and error message lives in `app_en.arb`, `app_si.arb`, and `app_ta.arb` — tested at `360dp` width and `1.3x` text scale without overflow.
- **100% Offline**: Zero network calls or external auth dependencies.

---

## 2. Route Map & Session-Aware Navigation Guard

### New Routes (`lib/app/router/app_router.dart`)
| Route Path | Screen | Allowed Auth States | Allowed Roles |
|---|---|---|---|
| `/splash` | `SessionBootstrapScreen` | `initializing`, `error` | Any |
| `/onboarding` | `OwnerOnboardingScreen` | `onboardingRequired` | Pre-auth |
| `/login` | `CashierLoginScreen` | `unauthenticated` | Pre-auth |
| `/lock` | `PinLockScreen` | `locked` | Pre-auth |
| `/sell` | `SellCartWorkspaceScreen` | `authenticated` | `OWNER`, `MANAGER`, `CASHIER` |
| `/products`, `/products/:id` | `ProductsScreen`, `ProductDetailScreen` | `authenticated` | `OWNER`, `MANAGER`, `CASHIER` |
| `/products/new`, `/products/:id/edit`, `/products/categories` | `ProductFormScreen`, `CategoriesScreen` | `authenticated` | `OWNER`, `MANAGER` (`manageProducts` / `manageCategories`) |
| `/stock`, `/stock/low-stock`, `/stock/history` | `InventoryOverviewScreen`, `LowStockScreen`, `StockMovementHistoryScreen` | `authenticated` | `OWNER`, `MANAGER`, `CASHIER` |
| `/stock/receive`, `/stock/adjust` | `ReceiveStockScreen`, `StockAdjustmentScreen` | `authenticated` | `OWNER`, `MANAGER` (`manageInventory`) |
| `/sales`, `/sales/receipt/:saleId` | `SalesReceiptsScreen`, `ReceiptDetailScreen` | `authenticated` | `OWNER`, `MANAGER`, `CASHIER` (SQL-scoped) |
| `/more` | `MoreSettingsScreen` | `authenticated` | `OWNER`, `MANAGER`, `CASHIER` |
| `/more/cashiers` | `CashiersManagementScreen` | `authenticated` | `OWNER` only (`manageCashiers`) |
| `/more/shop-settings` | `ShopSettingsScreen` | `authenticated` | `OWNER` only (`manageShopSettings`) |

### Navigation & State Transition Flow Diagram

```mermaid
flowchart TD
    Start["App Launch (/splash)"] --> Boot{"AuthSessionController<br/>initializeSession()"}
    Boot -- "initializing" --> Splash["/splash<br/>(Branded Loading Gate)"]
    Boot -- "error" --> ErrView["/splash Error State<br/>(Retry Local DB Button)"]
    Boot -- "onboardingRequired<br/>(No Shop / setup_completed=0)" --> Onboard["/onboarding<br/>(2-Step Shop + Owner PIN Setup)"]
    Onboard -- "registerOwnerAndShop() OK" --> Shell["Main POS Shell (/sell)"]
    Boot -- "unauthenticated<br/>(Missing / LOGGED_OUT / Invalid)" --> Login["/login<br/>(Select Cashier + PIN Keypad)"]
    Boot -- "locked<br/>(LOCKED / Idle Timeout)" --> Lock["/lock<br/>(Pre-selected Cashier + PIN Keypad<br/>+ Switch Cashier)"]
    Login -- "authenticateWithPin() OK" --> Recover["recoverPendingCheckout()"]
    Lock -- "unlockWithPin() OK" --> Recover
    Recover --> Shell
    Shell -- "Manual Lock /<br/>Inactivity Timeout" --> Lock
    Shell -- "Switch Cashier Modal<br/>(Target + PIN OK)" --> Recover
    Shell -- "Logout" --> Login
```

### Role-Based Route Guard Enforcement
Inside GoRouter `redirect(context, state)`:
1. If `status == initializing || status == error` → force `/splash`.
2. If `status == onboardingRequired` → force `/onboarding`.
3. If `status == unauthenticated` → force `/login`.
4. If `status == locked` → force `/lock`.
5. If `status == authenticated`:
   - If currently on `/splash`, `/onboarding`, `/login`, or `/lock` → redirect to `/sell`.
   - If navigating to `/more/cashiers` and `!session.hasPermission(manageCashiers)` → redirect to `/more`.
   - If navigating to `/more/shop-settings` and `!session.hasPermission(manageShopSettings)` → redirect to `/more`.
   - If navigating to `/products/new`, `/products/*/edit` and `!session.hasPermission(manageProducts)` → redirect to `/products`.
   - If navigating to `/products/categories` and `!session.hasPermission(manageCategories)` → redirect to `/products`.
   - If navigating to `/stock/receive` or `/stock/adjust` and `!session.hasPermission(manageInventory)` → redirect to `/stock`.
6. **Defense-in-Depth**: UI buttons for restricted actions are also hidden/disabled via `hasPermissionProvider`, while SQLite repositories unconditionally enforce RBAC + SEC-04 regardless of navigation state.

---

## 3. Screen-by-Screen Specifications

### 3.1 Session Bootstrap Screen (`/splash`)
- Minimal branded Kade Emerald logo + `CircularProgressIndicator` while `AuthSessionStatus.initializing`.
- On `AuthSessionStatus.error`, displays a clear localized error card with a `48dp+` "Retry" button calling `initializeSession()`. Never displays any shop/catalog/sales data.

### 3.2 First-Time Shop Owner Onboarding (`/onboarding`)
Guided 2-step offline setup (no wall of fields):
- **Step 1 — Shop Information Setup**:
  - Shop Name *(required, 2–80 chars, e.g., "Sampath Grocery & Stores")*
  - Shop Address *(optional)*
  - Shop Phone *(optional)*
  - Counter Device Name *(default: `"Counter 1"`, code `"C1"`)*
  - Auto-Lock Timeout selector *(chips: `1 min`, `3 min`, `5 min` [default], `10 min`, `Never`)*
- **Step 2 — Owner Account & PIN Creation**:
  - Owner Full Name *(required)*
  - Username / Mobile *(required, normalized lowercase, unique)*
  - **Create 4–6 Digit PIN** (custom large numeric keypad + masked dot indicators, never echoed in logs)
  - **Confirm PIN** (must match exactly before enabling "Create Shop")
- **Submission**: Calls `AuthSessionController.completeOnboarding(OwnerOnboardingInput)` → `DriftAuthRepository.registerOwnerAndShop` (off-isolate PBKDF2 + atomic SQLite insert of shop, device, owner, membership, and `AUTHENTICATED` session) → redirects to `/sell`.

### 3.3 Cashier Login Screen (`/login`)
- **Shop Header**: Displays shop name, counter code (`C1`), and offline-ready badge.
- **Cashier Selector Grid/List**: Loads active staff via `authRepository.listActiveShopCashiers(shopId)` (never exposes `pinHash`). Each card (`minHeight: 64dp`) shows avatar initials, full name, and localized role chip (`Owner` / `Manager` / `Cashier`).
- **Numeric PIN Keypad** (`ReusablePinPadWidget`):
  - `0–9` digits (`64dp × 56dp`), Backspace, and Clear/Submit (`4–6` digits).
  - Supports hardware keyboard digit entry + Enter on desktop/tablet.
  - Shows masked PIN dots (4–6 slots), inline error banner for `invalidPin`, live countdown banner for `pinLockedOut` (30s / 120s), and disables input while `state.isBusy == true`.
  - Never accepts role or user identity from arbitrary text input — only verified `ActiveShopCashierProfile.userId` + PIN.

### 3.4 PIN Lock Screen (`/lock`)
- Appears immediately on manual lock, inactivity timeout, or app resume past `inactivity_lock_seconds`.
- **Pre-selects the locked cashier** (`state.lockedUser`) so rush-hour unlock takes just 4 taps + Enter (zero extra navigation).
- Includes a prominent **"Switch Cashier"** button (`48dp+`) that opens the active cashier list directly on the lock screen without requiring logout.
- Displays a reassuring localized badge: *"Unfinished cart saved safely"*.
- Calls `AuthSessionController.unlockWithPin(pin: ...)` or `switchCashier(targetUserId: ..., pin: ...)`.

### 3.5 Manual Application Locking & Fast Cashier Switcher (POS Shell + `/more`)
- **Quick Lock Action**: Accessible in 1 tap from the top bar / `NavigationRail` footer AND from the `/more` screen (`authSessionControllerProvider.notifier.lockSession()`).
- **Quick Switch Cashier Dialog**: Accessible from the active cashier pill in the shell header / `/more` screen:
  1. Shows active shop cashiers (excluding or highlighting current user).
  2. Prompts target cashier's PIN on `ReusablePinPadWidget`.
  3. Calls `AuthSessionController.switchCashier(targetUserId: ..., pin: ...)`.
  4. On success, closes dialog, resets in-memory `CheckoutController` / `InventoryActionController`, calls `recoverPendingCheckout()` for the newly active cashier, and shows a brief confirmation SnackBar (*"Switched to Nimali Silva"*).
  5. On failure, shows inline error inside the dialog while keeping the current cashier's session 100% intact.
- **Logout Action** (`/more`): Confirmation dialog clarifying that unfinished carts remain saved, then calls `authSessionControllerProvider.notifier.logout()`.

### 3.6 Cashier Management (`/more/cashiers` — `OWNER` Only)
- **Staff Directory List**: Loads via `CashierRepository.listShopCashiers(actor: session.toActorContext())`.
  - Shows full name, username, localized role chip, Active/Inactive status badge, and lockout indicator if `pinLockedUntilEpochMs > now`.
  - Floating / header **"Add Cashier"** button (`48dp+`).
- **Create Cashier Dialog / Sheet**:
  - Full Name *(required)*, Username/Phone *(required, unique)*, Role selector (`CASHIER` [default], `MANAGER`, `OWNER`), PIN (`4–6` digits) + Confirm PIN.
  - Calls `CashierRepository.createCashier(actor: session.toActorContext(), input: ...)`.
- **Edit Cashier / Role / Deactivate**:
  - Edit name, change role, or toggle active status (shop-scoped `shop_members.is_active` per SEC-06B).
  - Surfaces clear localized error if attempting to demote/deactivate the last active `OWNER` (`lastOwnerProtected`).
- **Reset Cashier PIN Dialog**:
  - New PIN (`4–6` digits) + Confirm PIN.
  - Calls `CashierRepository.resetCashierPin(...)` (hashes off-isolate, resets `failed_pin_attempts = 0` and clears any lockout).

### 3.7 Shop Settings & More Hub (`/more` & `/more/shop-settings`)
- Replaces `MoreFoundationPlaceholderScreen` with a clean, role-aware **More** hub:
  - Active Cashier card (name, role badge, **Switch Cashier**, **Lock Counter**, **Log Out**).
  - **Staff & Cashiers** tile *(visible only when `hasPermission(manageCashiers)`)* → `/more/cashiers`.
  - **Shop Settings** tile *(visible only when `hasPermission(manageShopSettings)`)* → `/more/shop-settings` (edit shop name, address, phone, and `inactivity_lock_seconds`).
  - Language selector (`English`, `සිංහල`, `தமிழ்`) and Theme toggle (`Light` / `Dark` / `System`).

---

## 4. Validation Rules & Accessibility

| Input / Control | Validation Rule | Error Handling |
|---|---|---|
| Shop Name / Owner Name / Cashier Name | Trimmed non-empty, max 80 chars | Inline localized message; submit blocked |
| Username / Phone | Trimmed non-empty, normalized lowercase, unique across `users` | `duplicateUsername` localized banner |
| PIN & Confirm PIN | `^\d{4,6}$` (`PinFormatValidator.isValidPin`), Confirm must match | Inline mismatch/format error; plaintext cleared immediately after submit |
| Lockout State | `5` failures → 30s, `10` failures → 120s (`PinLockoutPolicy`) | Localized countdown message; keypad stays clear |
| Accessibility | `Semantics` labels on every PIN digit, dot indicator ("2 of 4 digits entered"), role chip, and lock button; `>= 48dp` targets; `4.5:1` contrast; survives `1.3x` text scale at `360dp` width | Tested in English, Sinhala, and Tamil widget tests |

---

## 5. Phase 3B-3 Test Plan

1. **Navigation Guard & Startup Tests**:
   - `initializing` renders `/splash` (never `/sell`); `onboardingRequired` redirects to `/onboarding`; `unauthenticated` redirects to `/login`; `locked` redirects to `/lock`.
   - Direct deep-link to `/more/cashiers`, `/products/new`, `/stock/receive` by `CASHIER` is redirected away and blocked.
   - `filteredProductsProvider` / `allShopCategoriesProvider` emit nothing while locked/unauthenticated.
2. **Onboarding & Login Flow Widget Tests**:
   - Complete 2-step owner onboarding (shop info + PIN + confirm mismatch validation + success → `/sell`).
   - Cashier selection + PIN login + wrong PIN error + 5-attempt lockout banner + valid login.
3. **Lock, Unlock, Inactivity & Cashier Switching Widget Tests**:
   - Manual lock → `/lock` → unfinished cart preserved → unlock restores cart.
   - Inactivity timeout + pointer activity reset (`Listener` → `recordUserActivity`).
   - Switch Cashier A → Cashier B during unfinished cart/checkout → `CheckoutController` resets cleanly, Cashier B sees empty cart and only Cashier B's sales, switch back restores Cashier A's cart and checkout recovery.
4. **Cashier Management Widget Tests (`OWNER` Only)**:
   - Create cashier, edit role, deactivate/reactivate, reset PIN, and verify last-owner protection error banner.
5. **Trilingual & Low-End Layout Tests**:
   - Render `/onboarding`, `/login`, `/lock`, `/more`, and `/more/cashiers` in **English, Sinhala, and Tamil** at `360dp × 720dp` with `1.3x` text scale asserting `tester.takeException() == null` and zero pending timers.

---

## 6. Ordered Implementation Plan for Phase 3B-3

1. **Step 1 — Wiring Prerequisites (INT-01..INT-05)**:
   - Add `AuthSessionStatus.onboardingRequired` + `completeOnboarding(...)` in `AuthSessionController`; consolidate bootstrap listener (**INT-01**, **INT-02**).
   - Reset in-memory `CheckoutController` and `InventoryActionController` on `authenticatedSessionContextProvider?.userId` change (**INT-03**).
   - Switch the 4 catalog read providers to `authenticatedSessionContextProvider` and add GoRouter `refreshListenable` + `redirect` guard (**INT-05**).
   - Add translucent `Listener` in `AdaptivePosScaffold` for `recordUserActivity()` and `paused` activity flush (**INT-04**).
2. **Step 2 — Trilingual ARB Strings (`en`, `si`, `ta`)**:
   - Add all onboarding, login, lock, cashier switching, cashier management, shop settings, and error strings to `app_en.arb`, `app_si.arb`, `app_ta.arb` and run `flutter gen-l10n`.
3. **Step 3 — Reusable PIN Keypad & Auth Screens**:
   - Build `ReusablePinPadWidget`, `SessionBootstrapScreen`, `OwnerOnboardingScreen`, `CashierLoginScreen`, and `PinLockScreen`.
4. **Step 4 — Shell Quick-Lock/Switch, More Hub & Cashier Management**:
   - Build `SwitchCashierDialog`, `MoreSettingsScreen`, `CashiersManagementScreen`, `ShopSettingsScreen`, and role-aware button gating in `ProductsScreen` / `InventoryOverviewScreen`.
5. **Step 5 — Full Automated Test Suite, Verification & Report**:
   - Add all Phase 3B-3 widget/integration tests, run `dart format`, `flutter analyze`, `flutter test`, `flutter build apk --debug`, and write `docs/PHASE_3B_3_UI_REPORT.md`.
