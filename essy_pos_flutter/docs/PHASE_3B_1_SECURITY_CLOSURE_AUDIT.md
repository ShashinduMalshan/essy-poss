# Essy POS — Phase 3B-1 Security Closure Audit

**Audit Scope**: Strict READ-ONLY security audit of Phase 3B-1 (`ddc0789`) in `essy_pos_flutter` to verify whether any protected repository operation can bypass authentication or RBAC.  
**Audit Date**: 2026-12-26  
**Baseline Verification**:
- `flutter --no-version-check analyze`: `0 issues` (`1.1s`)
- `flutter --no-version-check test --reporter expanded`: **69/69 passed** (`0` failed, `0` skipped, ~9s)  
**Modifications Made**: None to production code, database schemas, tests, or Git history.

---

## Decision

## **READY FOR PHASE 3B-2** *(Updated after Phase 3B-1.1 Security Hardening Patch)*

**Resolution Summary**: All confirmed **HIGH** (`SEC-01`, `SEC-02`, `SEC-03`), **MEDIUM** (`SEC-05`), and **LOW** (`SEC-06A`, `SEC-06B`) repository security findings have been resolved and verified in **Phase 3B-1.1** (`73/73` tests passing, `flutter analyze` `0` issues, Debug APK built; see `docs/PHASE_3B_1_1_SECURITY_HARDENING_REPORT.md`). Only `SEC-04` (`auth_sessions` active-session enforcement) remains intentionally scoped to Phase 3B-2 when `AuthSessionController` goes live.

---

## 1. Security Findings Register

| Finding ID | Status | Severity | File & Method | Exploitable | Summary |
|---|---|---|---|---|---|
| **SEC-01** | **FAIL** | **HIGH** | `lib/features/products/data/drift_product_repository.dart`: `updateProduct` (`L722-L737`), `setProductActiveStatus` (`L866-L886`) | **Yes** | Nullable `userId` silently skips authentication and `PosPermission.manageProducts`. |
| **SEC-02** | **FAIL** | **HIGH** | `lib/features/categories/data/drift_category_repository.dart`: `createCategory` (`L137-L152`), `updateCategory` (`L216-L231`), `setCategoryActiveStatus` (`L283-L298`), `deleteCategoryIfEmpty` (`L345-L360`) | **Yes** | Nullable `userId` silently skips authentication and `PosPermission.manageCategories` on all 4 write methods. |
| **SEC-03** | **FAIL** | **HIGH** | `lib/features/checkout/data/drift_checkout_repository.dart`: `getReceiptBySaleId` (`L741-L765`), `getReceiptByClientTransactionId` (`L768-L783`), `watchRecentReceipts` (`L785-L865`) | **Yes** | Nullable `requestingUserId` (and missing parameter on `getReceiptByClientTransactionId`) bypasses `viewAllShopSales`/`viewOwnSales`; `LIMIT` is applied before `cashier_id` filtering in Dart. |
| **SEC-04** | **NEEDS REVIEW** | **MEDIUM** | `lib/features/authentication/data/drift_auth_repository.dart`: `authorizeActorInTx` (`L451-L521`); `DriftCheckoutRepository`; `DriftInventoryRepository` | **Conditional (Repo Layer)** | Actor identity is supplied by caller and checked against `shop_members`, but not cross-checked against an active `auth_sessions(device_id)` row (`AUTHENTICATED` state). |
| **SEC-05** | **FAIL** | **MEDIUM** | `drift_product_repository.dart` (`L569, L731, L875`); `drift_category_repository.dart` (`L146, L225, L292, L354`) | **Low-Medium** | `authorizeActorInTx` is called with `requireDevice: false` (and empty `deviceId: ''` in categories), skipping device-to-shop ownership verification. |
| **SEC-06** | **NEEDS REVIEW** | **LOW** | `drift_auth_repository.dart`: `authenticateByPin` (`L175-L318`); `drift_cashier_repository.dart`: `updateCashier` (`L255-L266`) | **Low** | Concurrent `authenticateByPin` calls lack per-user serialization around pre-check/PBKDF2/increment; `updateCashier(isActive: false)` disables `users.is_active` globally instead of only when no other active memberships exist. |

---

## 2. Detailed Finding Analysis

### SEC-01 — Nullable `userId` Bypass on Product Update & Deactivation (`FAIL` / `HIGH`)
- **File & Methods**:
  - `lib/features/products/domain/product_model.dart` (`UpdateProductInput.userId`, `L223, L237`)
  - `lib/features/products/data/drift_product_repository.dart` (`updateProduct` `L722-L737`, `setProductActiveStatus` `L866-L886`)
- **Exact Security Weakness**: Both methods execute `if (input.userId != null)` / `if (userId != null)` before calling `DriftAuthRepository.authorizeActorInTx(..., permission: PosPermission.manageProducts)`. When `userId` is omitted (`null`), **no authentication or RBAC check runs** and the database update commits unconditionally.
- **Exploitable**: **Yes**. Existing UI callers (`ProductFormScreen`, `ProductDetailScreen`) and any caller omitting `userId` can edit prices or deactivate products without authorization.
- **Recommended Correction**: Make `userId` non-null `required` (or accept a required `AuthActorContext`) on `UpdateProductInput` and `setProductActiveStatus`, unconditionally calling `authorizeActorInTx` inside `_db.transaction(...)`.
- **Required Regression Test**: Assert `updateProduct` and `setProductActiveStatus` reject `CASHIER` and cross-shop actors with `unauthorized` and cannot be invoked without a verified actor.

### SEC-02 — Nullable `userId` Bypass on All Category Mutations (`FAIL` / `HIGH`)
- **File & Methods**:
  - `lib/features/categories/domain/category_repository.dart` (`L20-L45`)
  - `lib/features/categories/data/drift_category_repository.dart` (`createCategory` `L137-L152`, `updateCategory` `L216-L231`, `setCategoryActiveStatus` `L283-L298`, `deleteCategoryIfEmpty` `L345-L360`)
- **Exact Security Weakness**: Every category write method wraps `authorizeActorInTx` in `if (userId != null)`. Passing `userId: null` skips authentication and `PosPermission.manageCategories` entirely.
- **Exploitable**: **Yes**. Any caller omitting `userId` (including current `CategoriesScreen`) creates, renames, deactivates, or deletes categories without RBAC enforcement.
- **Recommended Correction**: Require non-null `AuthActorContext` (or required `userId` + `deviceId`) on all 4 category write methods and enforce `PosPermission.manageCategories` unconditionally inside `_db.transaction(...)`.
- **Required Regression Test**: Assert `createCategory`, `updateCategory`, `setCategoryActiveStatus`, and `deleteCategoryIfEmpty` reject `CASHIER`, inactive users, and cross-shop users with `unauthorized`.

### SEC-03 — Nullable `requestingUserId` Bypass & Pre-Filter `LIMIT` on Sales History (`FAIL` / `HIGH`)
- **File & Methods**:
  - `lib/features/checkout/domain/checkout_repository.dart` (`L35-L58`)
  - `lib/features/checkout/data/drift_checkout_repository.dart` (`getReceiptBySaleId` `L741-L765`, `getReceiptByClientTransactionId` `L768-L783`, `watchRecentReceipts` `L785-L865`)
  - `lib/features/checkout/presentation/checkout_providers.dart` (`recentReceiptsProvider` `L41-L44`, `saleReceiptDetailProvider` `L53-L56`)
- **Exact Security Weakness**:
  1. When `requestingUserId == null`, `getReceiptBySaleId` and `watchRecentReceipts` skip RBAC and return **all shop sales** (and `recentReceiptsProvider` / `saleReceiptDetailProvider` currently pass `null`).
  2. `getReceiptByClientTransactionId` has no `requestingUserId` parameter and performs no role check at all.
  3. `watchRecentReceipts` executes `LIMIT ?2` on all shop sales in SQL *before* filtering by `cashier_id` in Dart (`L827-L845`), which can hide a `CASHIER`'s own older receipts when another cashier makes >50 sales.
- **Exploitable**: **Yes**. Omitting `requestingUserId` exposes every cashier's sales history without authorization.
- **Recommended Correction**: Require `requestingUserId` (or `AuthActorContext`) on all 3 receipt read methods, pass `ctx.cashierId` in `recentReceiptsProvider` / `saleReceiptDetailProvider`, and move `AND s.cashier_id = ?` into SQL *before* `LIMIT` for `CASHIER`.
- **Required Regression Test**: Assert `CASHIER` receives only their own receipts even when another cashier has >50 newer sales, and cannot read another cashier's receipt via `getReceiptBySaleId` or `getReceiptByClientTransactionId`.

### SEC-04 — Caller-Supplied Actor Not Cross-Checked Against Active `auth_sessions` (`NEEDS REVIEW` / `MEDIUM`)
- **File & Methods**: `DriftAuthRepository.authorizeActorInTx` (`L451-L521`), `DriftCheckoutRepository._validateAuthenticatedContextInTx`, `DriftInventoryRepository._validateContextInTx`.
- **Exact Security Weakness**: Repositories trust the caller-supplied `userId` after checking `users.is_active` and `shop_members.is_active`, without verifying that `auth_sessions(device_id)` is currently `AUTHENTICATED` for `(shopId, userId)`. A bug passing another user's ID (or acting while the device is `LOCKED`/`LOGGED_OUT`) would succeed at the repository layer.
- **Exploitable**: Conditional (requires caller-layer bug or spoofed `userId` argument; not directly exploitable through current locked UI widgets, but weak defense-in-depth).
- **Recommended Correction**: Once Phase 3B-2 wires `AuthSessionController`, add a live `auth_sessions` active-session guard (or require a session-backed actor token) inside `authorizeActorInTx`.
- **Required Regression Test**: Assert protected mutations are rejected when `auth_sessions(device_id)` is `LOCKED`, `LOGGED_OUT`, or bound to a different user.

### SEC-05 — Device Ownership Check Skipped on Product & Category Mutations (`FAIL` / `MEDIUM`)
- **File & Methods**: `drift_product_repository.dart` (`L569, L731, L875`), `drift_category_repository.dart` (`L146, L225, L292, L354`).
- **Exact Security Weakness**: Both repositories invoke `authorizeActorInTx(..., requireDevice: false)`, and `DriftCategoryRepository` passes `deviceId: ''`, bypassing `devices(id, shop_id)` validation.
- **Exploitable**: Low-to-Medium (shop & user role are still validated when `userId` is passed, but unregistered/foreign devices are not rejected).
- **Recommended Correction**: Pass real `deviceId` via `AuthActorContext` and enforce `requireDevice: true` uniformly across all repositories.
- **Required Regression Test**: Assert product and category mutations reject an unregistered or foreign-shop `deviceId` with `deviceNotFound`.

### SEC-06 — PIN Brute-Force Concurrency & Multi-Shop User Deactivation (`NEEDS REVIEW` / `LOW`)
- **File & Methods**: `DriftAuthRepository.authenticateByPin` (`L175-L318`), `DriftCashierRepository.updateCashier` (`L255-L266`).
- **Exact Security Weakness**:
  1. `authenticateByPin` checks `pinLockedUntilEpochMs` in one transaction, runs PBKDF2 outside SQLite, then updates `failedPinAttempts` in a second transaction without per-`userId` serialization.
  2. `updateCashier(isActive: false)` sets `users.is_active = false` globally rather than only deactivating `shop_members.is_active` (or checking if other active shop memberships exist).
- **Exploitable**: Low (32,000-iteration PBKDF2 naturally throttles concurrent attempts; single-shop devices dominate).
- **Recommended Correction**: Add per-`userId` serialization lock in `DriftAuthRepository.authenticateByPin`, and only set `users.is_active = false` when zero active `shop_members` rows remain for that user.
- **Required Regression Test**: Concurrent 6-way wrong-PIN calls still trigger lockout on the 5th failure; deactivating a dual-shop user in Shop A preserves their Shop B membership.

---

## 3. Verification Matrix of Passed Controls

| Control Area | Status | Evidence |
|---|---|---|
| **PIN Hashing & Zero Plaintext Storage** | **PASS** | `CredentialHasher` (`PBKDF2-HMAC-SHA256`, 32,000 iterations, 16-byte CSPRNG salt, constant-time compare, buffer zeroization) verified in `lkr_money_time_and_security_test.dart` & `auth_rbac_and_cashiers_test.dart:56-90`. |
| **PIN Lockout & Restart Persistence** | **PASS** | Persisted in `users.failed_pin_attempts` & `users.pin_locked_until_epoch_ms` (`drift_auth_repository.dart:260-315`); verified in `auth_rbac_and_cashiers_test.dart:91-135`. |
| **Cashier Management & PIN Reset (`OWNER`-only)** | **PASS** | All 4 `DriftCashierRepository` methods require non-null `AuthActorContext` and enforce `PosPermission.manageCashiers` + shop isolation inside `_db.transaction(...)`; last-active-`OWNER` protection verified in `auth_rbac_and_cashiers_test.dart:176-254`. |
| **Shop Settings (`OWNER`-only)** | **PASS** | `DriftAuthRepository.updateShopSettings` requires non-null `AuthActorContext` and enforces `PosPermission.manageShopSettings` inside `_db.transaction(...)` (`auth_rbac_and_cashiers_test.dart:199-215`). |
| **Checkout & Inventory Write Authorization** | **PASS** | `DriftCheckoutRepository.completeCashSale` (`createSale`) and `DriftInventoryRepository.recordStockAdjustment` (`manageInventory`) both require non-null contexts and enforce active shop, device, user, membership, and `RolePermissionPolicy` inside the same SQLite transaction as the mutation (`auth_rbac_and_cashiers_test.dart:312-406`). |
| **Product Creation Authorization** | **PASS** | `DriftProductRepository.createProduct` requires non-null `input.userId` and enforces `PosPermission.manageProducts` inside `_db.transaction(...)` (`auth_rbac_and_cashiers_test.dart:264-281`). |
| **Session Persistence & Timeout Lock** | **PASS** | `auth_sessions` persisted in SQLite + `SecureCredentialStore` marker cleared on logout; 300s idle auto-lock across restart verified on file-backed SQLite (`auth_rbac_and_cashiers_test.dart:492-624`). |
| **Cross-Shop Isolation (Auth, Cashiers, Checkout, Inventory)** | **PASS** | Verified across `auth_rbac_and_cashiers_test.dart`, `checkout_edge_cases_audit_test.dart`, and `inventory_ledger_repository_test.dart`. |

---

## 4. Recommended Path Forward

Execute a focused **Phase 3B-1.1 Security Hardening Patch** before starting Phase 3B-2:
1. Close **SEC-01**, **SEC-02**, **SEC-03**, and **SEC-05** by removing nullable `userId` / `requestingUserId` bypasses and enforcing `requireDevice: true` with SQL-level `cashier_id` filtering before `LIMIT`.
2. Add regression tests for all 4 closed findings + per-`userId` PIN attempt serialization (**SEC-06**).
3. Plan **SEC-04** (`auth_sessions` active-session enforcement) as part of Phase 3B-2 when `AuthSessionController` goes live.
