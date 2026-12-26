# Essy POS — Phase 3B: Offline-First Authentication & RBAC Engineering Design

**Date**: 2026-12-26  
**Project**: `essy_pos_flutter`  
**Baseline Commit**: `cb7adb6` (`flutter analyze`: 0 issues, `flutter test`: 65/65 passed, Debug APK built)  
**Document Type**: Architecture & Implementation Plan (Inspection & Planning Only — Zero Code/Schema Changes Made)

---

## 1. Existing Architecture Findings

Direct inspection of the `essy_pos_flutter` codebase shows a strong, clean foundation that already anticipates multi-cashier RBAC:

| Area | Current State in Codebase | Phase 3B Gap |
|---|---|---|
| **Identity & Membership Schema** (`lib/core/database/tables/pos_tables.dart`) | `shops`, `users` (`phone_or_username` unique, `pin_hash`, `password_hash`, `is_active`), `shop_members` (`UNIQUE(shop_id, user_id)`, `role: OWNER/MANAGER/CASHIER`, `is_active`), and `devices` already exist at Schema v6. | No `failed_pin_attempts` / `pin_locked_until_epoch_ms` brute-force protection; no persisted `session_timeout_seconds` setting or `onboarding_completed` flag. |
| **Cart & Checkout Isolation** (`pos_tables.dart`, `cart_providers.dart`, `checkout_providers.dart`) | `cart_draft_items` (PK: `shop_id, cashier_id, device_id, product_id`) and `checkout_sessions` (PK: `shop_id, cashier_id, device_id`) are **already strictly scoped per cashier and device**. | `activeCartScopeProvider`, `authenticatedCheckoutContextProvider`, and `authenticatedInventoryContextProvider` currently derive `activeUserId` statically from `shopFoundationBootstrapProvider` instead of a live authenticated `AuthSessionState`. |
| **PIN Hashing** (`lib/core/security/credential_hasher.dart`) | Production-ready RFC 8018 `PBKDF2-HMAC-SHA256` (`32,000` iterations, 16-byte `Random.secure()` salt, 32-byte DK, constant-time equality, UTF-8 buffer zeroization, Kotlin wire-compatible). | Ready to reuse directly; PIN verification should run off the UI thread (`Isolate.run`) on 2 GB RAM devices so 32,000 iterations never drop frames. |
| **Secure Storage** (`lib/core/security/secure_credential_store.dart`) | `PlatformSecureCredentialStore` wraps `FlutterSecureStorage` with platform honesty (`Android Keystore`, `iOS/macOS Keychain`, `Windows DPAPI`, `Linux libsecret` + safe fallback) and already declares `activeCashierUserIdKey`. | Not yet wired into session persistence/recovery or logout flows. |
| **First-Launch Startup** (`lib/core/database/database_initializer.dart`, `lib/app/app.dart`) | `DatabaseInitializer` auto-seeds `"Sampath Grocery & Stores"` with demo PINs (`owner: 1234`, `cashier1: 0000`) and logs in the first active `OWNER` automatically. | No owner onboarding wizard for production first-time setup; no lock screen or PIN login gate on startup. |
| **Authorization / RBAC** (`drift_checkout_repository.dart`, `drift_inventory_repository.dart`, `drift_product_repository.dart`) | Checkout and Inventory repositories validate active `shops`, `devices`, `users`, and `shop_members` inside SQLite transactions. | No `PosPermission` policy enforcement (`OWNER` / `MANAGER` / `CASHIER` currently have identical repository access); Product & Category repositories do not yet validate caller role inside SQLite. |
| **Sales History** (`drift_checkout_repository.dart`, `sales_receipts_screen.dart`) | `sales` is indexed by `idx_sales_shop_cashier (shop_id, cashier_id, created_at_epoch_ms)`. | `watchRecentReceipts` returns all shop sales regardless of whether the logged-in user is `CASHIER` (who should only see permitted/own sales) vs `MANAGER`/`OWNER`. |

---

## 2. Proposed Architecture

Follow the existing feature-first Clean Architecture under `lib/features/authentication/` and `lib/features/cashiers/`:

```text
lib/features/authentication/
  domain/
    auth_models.dart             # AuthSession, AuthStatus (onboardingRequired, locked, authenticated),
                                 # PosPermission, RolePermissionPolicy, PinVerificationResult
    auth_repository.dart         # Contract: registerOwnerAndShop, authenticateByPin, switchCashier,
                                 # lockSession, logoutSession, restoreSession, checkPermission
    auth_use_cases.dart          # CompleteOwnerOnboardingUseCase, AuthenticatePinUseCase,
                                 # SwitchCashierUseCase, AuthorizeActionUseCase
  data/
    drift_auth_repository.dart   # Atomic SQLite verification, PBKDF2 off-main-isolate check,
                                 # failed-attempt throttling, secure-storage session persistence
  presentation/
    auth_providers.dart          # authSessionControllerProvider (single source of truth),
                                 # currentAuthSessionProvider, hasPermissionProvider
    inactivity_lock_watcher.dart # AppLifecycle + pointer/keyboard idle timeout auto-lock wrapper
    onboarding_screen.dart       # First-time shop + Owner setup (shop name, owner name, 4–6 digit PIN)
    pin_lock_screen.dart         # Fast offline PIN keypad + cashier switcher (zero text clutter)

lib/features/cashiers/
  domain/
    cashier_models.dart          # CashierAccountModel, CreateCashierInput, UpdateCashierInput, ResetPinInput
    cashier_repository.dart      # Contract: listShopMembers, createCashier, updateRole/Status, resetPin
  data/
    drift_cashier_repository.dart # OWNER-authorized transactional CRUD, last-owner protection
  presentation/
    cashier_providers.dart
    cashiers_management_screen.dart # Owner-only staff directory, add/edit/deactivate/reset PIN
```

### Single Source of Truth for Authenticated Context
Replace static `shopFoundationBootstrapProvider` user resolution in downstream providers with `authSessionControllerProvider`:
- `activeCartScopeProvider` → reads `(session.shopId, session.userId, session.deviceId)` when `status == authenticated` (returns `null` when locked/logged out).
- `authenticatedCheckoutContextProvider` → reads `(session.shopId, session.deviceId, session.userId)` strictly from `AuthSession` (never from UI route/widget arguments).
- `authenticatedInventoryContextProvider` → reads `(session.shopId, session.deviceId, session.userId)` strictly from `AuthSession`.
- `SalesReceiptsScreen` / `recentReceiptsProvider` → passes `cashierIdFilter: session.hasPermission(viewAllShopSales) ? null : session.userId`.

**Compatibility Guarantee**: Because `cart_draft_items` and `checkout_sessions` are already keyed by `(shop_id, cashier_id, device_id)`, switching from Cashier A to Cashier B seamlessly preserves Cashier A's unfinished cart and any unresolved `checkout_sessions` row, while immediately loading Cashier B's own cart and pending checkout recovery!

---

## 3. Database Changes (Schema `v6 -> v7`, Strictly Backward-Compatible)

No existing tables are dropped or rewritten. Additive, non-destructive changes only:

1. **`users` table (additive columns)**:
   - `failed_pin_attempts INTEGER NOT NULL DEFAULT 0`
   - `pin_locked_until_epoch_ms INTEGER` (nullable; UTC epoch ms when temporary cooldown expires)
   - `pin_updated_at_epoch_ms INTEGER` (nullable; audit trail for PIN resets)
2. **`shops` table (additive columns)**:
   - `inactivity_lock_seconds INTEGER NOT NULL DEFAULT 300` (5-minute default counter auto-lock; configurable by `OWNER`, e.g., `60`, `180`, `300`, `600`, or `0` for disabled on dedicated kiosks)
   - `setup_completed INTEGER NOT NULL DEFAULT 1 CHECK (setup_completed IN (0, 1))` (existing migrated shops default to `1` so upgrades never trap existing shop owners in onboarding; brand-new installs without seed data start in onboarding mode)
3. **New table `auth_sessions` (local device session audit & recovery)**:
   - `device_id TEXT NOT NULL PRIMARY KEY REFERENCES devices(id) ON DELETE CASCADE`
   - `shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE`
   - `user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE`
   - `session_state TEXT NOT NULL` (`AUTHENTICATED` | `LOCKED` | `LOGGED_OUT`)
   - `last_activity_epoch_ms INTEGER NOT NULL`
   - `authenticated_at_epoch_ms INTEGER NOT NULL`
   - `updated_at_epoch_ms INTEGER NOT NULL`
   - Index: `idx_auth_sessions_shop_user (shop_id, user_id)`

> **Why `auth_sessions` + `SecureCredentialStore` together?**  
> `auth_sessions` in SQLite gives transactional consistency with `shops`/`users`/`shop_members` and survives Linux/desktop headless keyring unavailability, while `SecureCredentialStore` stores the active session marker (`activeCashierUserIdKey`) and future backend JWTs. Neither ever stores a plaintext PIN.

---

## 4. Authentication & Cashier-Switching Flow Diagrams

### 4.1 App Startup, Onboarding & Session Recovery
```mermaid
flowchart TD
    A["App Launch"] --> B{"Primary shop exists<br/>and setup_completed = 1?"}
    B -- No --> C["Owner Onboarding Screen<br/>(Shop Name, Owner Name, 4-6 Digit PIN)"]
    C --> D["Atomic TX: Insert Shop, Device,<br/>Owner User (PBKDF2), ShopMember (OWNER),<br/>AuthSession (AUTHENTICATED)"]
    D --> E["Main POS Shell (/sell)"]
    B -- Yes --> F{"Read auth_sessions<br/>for local device"}
    F -- "AUTHENTICATED &<br/>within timeout & active member" --> G["Restore Session -> Check<br/>recoverPendingCheckout()"]
    G --> E
    F -- "LOCKED / Expired /<br/>LOGGED_OUT / Missing" --> H["Offline PIN Lock Screen<br/>(Select Cashier + Enter PIN)"]
    H --> I{"PBKDF2 Verify +<br/>Active User & ShopMember?"}
    I -- No --> J["Increment failed_pin_attempts<br/>(Cooldown after 5 failures)"]
    J --> H
    I -- Yes --> K["Reset failures, Update auth_sessions,<br/>Check recoverPendingCheckout()"]
    K --> E
```

### 4.2 Fast Cashier Switching Without Losing Unfinished Carts
```mermaid
sequenceDiagram
    participant CA as Cashier A (Active)
    participant UI as POS Shell / Switch Dialog
    participant AC as AuthSessionController
    participant DB as SQLite (EssyPosDatabase)

    Note over CA,DB: Cashier A has 3 items in cart_draft_items(shop, cashierA, device)
    CA->>UI: Tap "Switch Cashier"
    UI->>UI: Select Cashier B & Enter Cashier B PIN
    UI->>AC: switchCashier(targetUserId: cashierB, pin)
    AC->>DB: Verify PBKDF2 PIN (off-UI isolate) + active shop_members(shop, cashierB)
    DB-->>AC: Valid (role: CASHIER)
    AC->>DB: Update auth_sessions(device -> userId: cashierB, AUTHENTICATED)
    Note over DB: cart_draft_items(shop, cashierA, device) untouched!<br/>checkout_sessions(shop, cashierA, device) untouched!
    AC-->>UI: Emit AuthSession(cashierB)
    UI->>DB: activeCartProvider auto-switches to CartScope(shop, cashierB, device)
    UI->>DB: checkoutController.recoverPendingCheckout() for Cashier B
    Note over UI,DB: When Cashier A switches back later, Cashier A's 3-item cart reappears intact!
```

---

## 5. Role-Permission Matrix (RBAC)

Enforced centrally in `RolePermissionPolicy` (`domain/auth_models.dart`) **AND** re-checked inside SQLite repository transactions (never UI-only):

| `PosPermission` | `OWNER` | `MANAGER` | `CASHIER` | Repository Enforcement Point |
|---|:---:|:---:|:---:|---|
| `createSale` (Sell, Cart, Cash Checkout) | Yes | Yes | Yes | `DriftCheckoutRepository.completeCashSale` |
| `viewOwnSales` (Own Receipts) | Yes | Yes | Yes | `DriftCheckoutRepository.watchRecentReceipts` / `getReceiptBySaleId` |
| `viewAllShopSales` (All Cashiers' Receipts) | Yes | Yes | No | `DriftCheckoutRepository.watchRecentReceipts` (filtered by `cashier_id` for `CASHIER`) |
| `viewProducts` (Search & Browse Catalog) | Yes | Yes | Yes | `DriftProductRepository` |
| `manageProducts` (Create, Edit, Deactivate Products) | Yes | Yes | No | `DriftProductRepository.createProduct` / `updateProduct` / `setProductActiveStatus` |
| `manageCategories` (Create, Edit, Deactivate Categories) | Yes | Yes | No | `DriftCategoryRepository` |
| `viewInventory` (Overview, Low Stock, History) | Yes | Yes | Yes | `DriftInventoryRepository` |
| `manageInventory` (Receive Stock, Adjust, Damaged, Expired) | Yes | Yes | No | `DriftInventoryRepository.recordStockAdjustment` |
| `processRefund` *(Phase 3C)* | Yes | Yes | No | Future `DriftRefundRepository` |
| `viewBusinessReports` *(Phase 3C)* | Yes | Yes | No | Future `DriftReportRepository` |
| `manageCashiers` (Add/Edit/Deactivate Staff, Reset PIN) | Yes | No | No | `DriftCashierRepository` |
| `manageShopSettings` (Shop Profile, Lock Timeout, Backup/Restore) | Yes | No | No | `DriftAuthRepository` / Settings / Backup |

---

## 6. Security Considerations

1. **No Plaintext PINs**: PINs (4–6 numeric digits) are hashed immediately with `CredentialHasher.hashSecret` (`32,000`-iteration PBKDF2-HMAC-SHA256 + 16-byte CSPRNG salt). Plaintext PINs are never logged, persisted, or stored in Riverpod state.
2. **Brute-Force Throttling (Offline)**: After 5 consecutive failed PIN attempts for a user, set `pin_locked_until_epoch_ms = now + 30_000` (30s cooldown, escalating to 120s at 10 failures), checked inside SQLite so restarting the app cannot bypass the lockout.
3. **Never Trust UI-Supplied Identity or Role**:
   - UI screens never pass `shopId`, `userId`, `deviceId`, or `role` to write operations.
   - Every repository mutation re-reads `users.is_active` and `shop_members (shop_id, user_id, role, is_active)` inside the SQLite transaction and verifies `RolePermissionPolicy.allows(membership.role, requiredPermission)`.
   - Deactivating a cashier or demoting a manager takes effect **immediately** on their very next transaction even before UI refreshes.
4. **Last-Owner Protection**: `DriftCashierRepository` must forbid deactivating or demoting the last active `OWNER` of a shop inside a SQLite transaction, preventing permanent shop lockout.
5. **Cross-Shop Isolation**:
   - Every `auth_sessions`, `users`/`shop_members`, `sales`, `cart_draft_items`, `checkout_sessions`, `products`, and `stock_movements` query scopes strictly by `session.shopId`.
   - Switching cashiers only lists active `shop_members` of `session.shopId`.
6. **Session Timeout & Auto-Lock**:
   - `InactivityLockWatcher` wraps the root shell, listens to `AppLifecycleState` (background/resume) and user interactions, updates `last_activity_epoch_ms` throttled (e.g., every 15s to avoid SQLite write amplification on low-end flash storage), and transitions `auth_sessions.session_state` to `LOCKED` when idle exceeds `shops.inactivity_lock_seconds`.
   - Locking preserves all open carts (`cart_draft_items`) and pending `checkout_sessions`.
7. **Logout vs Lock**:
   - **Lock**: Keeps `lastUserId` pre-selected on the PIN screen for 1-tap rush-hour unlock; carts preserved.
   - **Logout**: Sets `auth_sessions.session_state = LOGGED_OUT`, clears `activeCashierUserIdKey` in `SecureCredentialStore`, clears in-memory auth state, and requires explicit cashier selection + PIN entry; unfinished carts remain safely persisted in `cart_draft_items` for when that cashier logs back in.
8. **Low-End Android Performance**:
   - Execute `CredentialHasher.verifySecret` inside `Isolate.run(...)` during interactive login/switching so 32,000 PBKDF2 iterations (~40–120 ms on low-end ARM cores) never block UI rendering.

---

## 7. Migration & Backward-Compatibility Strategy

1. **Schema `v6 -> v7` (`_migrateFrom6To7()`)**:
   - Inspect `PRAGMA table_info("users")` and `PRAGMA table_info("shops")` before `ALTER TABLE` (consistent with `_migrateFrom5To6()` resilience for partial test schemas).
   - Add `failed_pin_attempts`, `pin_locked_until_epoch_ms`, `pin_updated_at_epoch_ms` to `users`.
   - Add `inactivity_lock_seconds` (default `300`) and `setup_completed` (default `1`) to `shops`.
   - Create `auth_sessions` table + `idx_auth_sessions_shop_user`.
2. **Existing Tests & Seeded Data Compatibility**:
   - Existing `DatabaseInitializer` starter seed (`owner: 1234`, `cashier1: 0000`, `setup_completed = 1`) remains intact for dev/test bootstrap so all 65 existing tests continue passing without weakening assertions.
   - Production first-launch path can invoke `OnboardingScreen` when `shops` is empty (or `setup_completed == 0`), while test fixtures continue using `DatabaseInitializer.ensureInitialized()` with an authenticated `OWNER` session helper.
3. **Checkout & Inventory Compatibility**:
   - `DriftCheckoutRepository` continues checking `checkout_sessions` per `(shop_id, cashier_id, device_id)` and adds `RolePermissionPolicy.allows(membership.role, PosPermission.createSale)`.
   - `DriftInventoryRepository` adds `RolePermissionPolicy.allows(membership.role, PosPermission.manageInventory)` inside `_validateContextInTx`.
   - Existing `sales` and `stock_movements` records remain 100% untouched.

---

## 8. Test Strategy

| Category | Required Automated Tests |
|---|---|
| **Onboarding & PIN Auth** | Owner first-time setup (creates shop, device, PBKDF2 owner, active session); valid PIN login; wrong PIN rejection; 5-failure cooldown lockout & expiry recovery; plaintext PIN never stored in DB. |
| **RBAC Enforcement** | `OWNER` / `MANAGER` / `CASHIER` matrix tests at repository level: `CASHIER` can sell & view own receipts, blocked from `manageProducts`, `manageInventory`, `manageCashiers`, `viewAllShopSales`; `MANAGER` can manage products/inventory & view all sales, blocked from `manageCashiers` & `manageShopSettings`; `OWNER` allowed all; last-owner deactivation/demotion rejected. |
| **Cashier Switching & Cart/Checkout Preservation** | Cashier A adds items to cart -> switches to Cashier B -> Cashier B sees empty cart and completes a sale -> switches back to Cashier A -> Cashier A's original cart is intact and checks out cleanly; unresolved `checkout_sessions` preserved per cashier across switch and restart. |
| **Session Timeout, Lock, Logout & Recovery** | Idle timeout auto-locks app; app background/resume past timeout auto-locks; unlock restores session; logout clears active session and blocks protected mutations; file-backed DB restart restores valid unexpired session or shows lock screen if expired/locked. |
| **Cross-Shop Isolation** | Cashier from Shop B cannot authenticate into Shop A, cannot switch into Shop A, cannot read Shop A sales, and cannot mutate Shop A products/inventory. |
| **Migration & Regression** | Non-destructive `v6 -> v7` migration preserving all existing `users`, `shops`, `sales`, `stock_movements`, `cart_draft_items`, and `checkout_sessions`; all 65 existing tests remain passing; trilingual (`en`, `si`, `ta`) PIN/onboarding/cashier screens render without overflow at `360dp` / `1.3x` text scale. |

---

## 9. Ordered Implementation Phases

To keep each step small, testable, and auditable:

1. **Phase 3B-1 — Auth & RBAC Domain + Schema `v7` + Repositories**
   - Schema `v6 -> v7` migration (`users`, `shops`, `auth_sessions`) + Drift codegen.
   - `PosPermission`, `RolePermissionPolicy`, `AuthRepository`, `DriftAuthRepository`, `CashierRepository`, `DriftCashierRepository`.
   - Wire RBAC permission checks into `DriftProductRepository`, `DriftCategoryRepository`, `DriftInventoryRepository`, and `DriftCheckoutRepository` (including cashier-scoped sales history).
   - Full unit, migration, RBAC, lockout, and cross-shop isolation tests.
2. **Phase 3B-2 — Session Controller, Auto-Lock & Provider Integration**
   - `AuthSessionController` (`authSessionControllerProvider`) wired to `activeCartScopeProvider`, `authenticatedCheckoutContextProvider`, `authenticatedInventoryContextProvider`, and `recentReceiptsProvider`.
   - `InactivityLockWatcher` (lifecycle + idle timer) + `SecureCredentialStore` integration + post-login `recoverPendingCheckout()` hook.
   - Cashier switching with cart/checkout-session preservation and restart-recovery tests.
3. **Phase 3B-3 — Trilingual UI Screens & Navigation Guards**
   - `OnboardingScreen`, `PinLockScreen` (fast numeric keypad + cashier switcher), `CashiersManagementScreen`, and role-aware UI controls in `ProductsScreen`, `InventoryOverviewScreen`, `SalesReceiptsScreen`, and `More` tab.
   - GoRouter auth redirect guard (`onboarding` -> `lock` -> main shell).
   - End-to-end widget tests in English, Sinhala, and Tamil (`360dp`, `1.3x` text scale) + Debug APK verification.

---

## 10. Readiness Recommendation

**Recommendation: READY to begin Phase 3B-1.**

The codebase is in an ideal state to start Phase 3B-1 immediately:
- All 65 existing tests pass with `0` analyzer issues on commit `cb7adb6`.
- `CredentialHasher` (PBKDF2-HMAC-SHA256), `PlatformSecureCredentialStore`, `users`, `shop_members`, and per-cashier/device `cart_draft_items` + `checkout_sessions` are already in place and battle-tested.
- The `v6 -> v7` schema additions are strictly additive and non-destructive, ensuring full backward compatibility with Phases 1–3A.
