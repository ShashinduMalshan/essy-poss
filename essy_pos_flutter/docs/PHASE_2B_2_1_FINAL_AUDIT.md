# Essy POS — Phase 2B-2.1 Final Reliability Audit

**Audit Scope**: Strict READ-ONLY reliability audit of the Phase 2B-2.1 offline checkout reliability patch in `essy_pos_flutter`.  
**Audit Date**: 2026-12-26  
**Project**: `essy_pos_flutter` (Schema v5, 17 tables, 44 named SQLite indexes)  
**Modifications Made**: None to source files, database schemas, or tests.

---

## 1. Verification Command Results

| Command | Exit Code | Result |
|---|---|---|
| `flutter --no-version-check analyze` | `0` | `No issues found! (ran in 1.0s)` |
| `flutter --no-version-check test --reporter expanded` | `0` | **53/53 passed** (`0` failed, `0` skipped, ~7s) |

---

## 2. Components Inspected

- `lib/core/database/tables/pos_tables.dart` (`CheckoutSessions`, `L628-L654`)
- `lib/core/database/essy_pos_database.dart` (`schemaVersion = 5`, `_migrateFrom4To5`, `L302-L321`)
- `lib/features/checkout/domain/checkout_repository.dart` (`L4-L26`)
- `lib/features/checkout/data/drift_checkout_repository.dart` (`_shopLocks`, `getOrCreateCheckoutSession`, `recoverCommittedCheckout`, `clearCheckoutSession`, conditional SQL `UPDATE products`, `_CheckoutAbortException`)
- `lib/features/checkout/presentation/checkout_providers.dart` (`CheckoutController`, `L92-L237`)
- `test/features/checkout_reliability_patch_test.dart` (`L1-L527`)
- `test/features/atomic_cash_checkout_test.dart`
- `test/database/database_foundation_and_migration_test.dart`

---

## 3. Edge-Case Verification Matrix (1–10)

| # | Edge Case Requirement | Status | Source Locations, SQL & Test Evidence |
|---|---|---|---|
| **1** | A completed checkout recovered after restart returns the original receipt | **PASS** | **Code**: `DriftCheckoutRepository.recoverCommittedCheckout` (`lib/features/checkout/data/drift_checkout_repository.dart:134-196`) looks up `checkout_sessions` for `(shop_id, cashier_id, device_id)`, queries `sales` by `(shop_id, client_transaction_id)`, and loads the immutable receipt via `_loadReceiptInTx`. `CheckoutController.recoverPendingCheckout` (`lib/features/checkout/presentation/checkout_providers.dart:131-153`) surfaces it and clears the resolved session. <br>**Test**: `test/features/checkout_reliability_patch_test.dart:259-380` (`persists transaction ID across retryable failures, recovers original receipt after simulated process restart, retries cleanly after DB reopen, and rotates ID for new sale`) closes `db1`, reopens `db2` with a new `ProviderContainer`, calls `recoverPendingCheckout()`, and asserts `wasIdempotentReplay == true`, exact `saleId`, `saleNumber`, `changeGivenCents == 16000`, and `sales.length == 1`. |
| **2** | After recovering checkout A, starting checkout B creates a different transaction ID | **PASS** | **Code**: `CheckoutController.recoverPendingCheckout` (`checkout_providers.dart:140-148`) invokes `clearCheckoutSession(context, expectedClientTransactionId: ...)` and resets `state.clientTransactionId = null`; subsequent `ensureSessionToken()` calls `getOrCreateCheckoutSession` (`drift_checkout_repository.dart:109-122`), inserting a fresh `_uuid.v4()`. <br>**Test**: `test/features/checkout_reliability_patch_test.dart:371-403` asserts `checkout_sessions` is empty after recovery, calls `controller2.ensureSessionToken()`, asserts `newToken != persistedToken`, completes checkout B, and asserts `receipt2.clientTransactionId == newToken` and `receipt2.saleId != committedSaleId`. |
| **3** | Clearing checkout A cannot clear another cashier's or device's session | **PASS** *(Verified in 2B-2.2)* | **Code**: `DriftCheckoutRepository.clearCheckoutSession` (`drift_checkout_repository.dart:199-223`) scopes SQLite deletion strictly to `shop_id = context.shopId AND cashier_id = context.cashierId AND device_id = context.deviceId` (plus optional `AND client_transaction_id = expectedClientTransactionId`). Composite PK on `checkout_sessions` is `(shop_id, cashier_id, device_id)`. <br>**Test**: `test/features/checkout_edge_cases_audit_test.dart:24-184` (`Test A: clearing Cashier A / Device A session preserves Cashier B, other devices, and Shop B sessions`) creates 4 sessions across Shop A/B, Cashiers A/B/C, and Devices A/B/C, clears Cashier A/Device A, and asserts all 3 other sessions remain intact. |
| **4** | Two independent cashiers competing for stock cannot oversell | **PASS** | **Code**: `DriftCheckoutRepository.completeCashSale` executes conditional SQL `UPDATE products SET current_stock_milli = current_stock_milli - ?1 ... WHERE id = ?3 AND shop_id = ?4 AND is_active = 1 AND current_stock_milli >= ?1` (`drift_checkout_repository.dart:612-642`) inside `_db.transaction(...)`, aborts if `affectedRows != 1`, and widens `_shopLocks` to `shopId` (`L48-L69`). <br>**Test**: `test/features/checkout_reliability_patch_test.dart:52-184` (`two competing independent cashiers racing for the final stock units...`) fires two concurrent checkouts with independent `AuthenticatedCheckoutContext`s, `CartScope`s, `DriftCheckoutRepository` instances, and `clientTransactionId`s for `4 kg` each against `5 kg` stock; verifies 1 success, 1 `insufficientStock` error, `1000` milli-units remaining (`>= 0`), ledger parity (`calculateLedgerBalanceMilli == 1000`), and loser cart preserved. |
| **5** | A failed conditional stock update rolls back every checkout write | **PASS** | **Code**: `drift_checkout_repository.dart:635-642` throws `_CheckoutAbortException` inside `_db.transaction(...)` when `affectedRows != 1`, forcing SQLite `ROLLBACK` before catching outside the transaction (`L765-L766`). <br>**Test**: `test/features/checkout_reliability_patch_test.dart:186-255` (`conditional SQL stock guard rolls back entire transaction if stock drops before UPDATE executes`) uses `beforeStockDecrementHook` after `shops.nextSaleSequence` increment and `sales` insert, and asserts `sales`, `sale_items`, `payments`, `SALE` `stock_movements`, and `SALE` `sync_events` are all empty, `nextSaleSequence == 1`, stock is unchanged, and cart is preserved. |
| **6** | A product belonging to another shop cannot be decremented | **PASS** *(Verified in 2B-2.2)* | **Code**: Both live product loading (`drift_checkout_repository.dart:437-443`: `t.shopId.equals(context.shopId) & t.id.isIn(productIds)`) and conditional stock decrement SQL (`L620-L623`: `WHERE id = ?3 AND shop_id = ?4 AND is_active = 1 AND current_stock_milli >= ?1`) strictly enforce `shop_id = context.shopId`. <br>**Test**: `test/features/checkout_edge_cases_audit_test.dart:186-325` (`Test B: cross-shop product in Shop A cart is rejected, Shop B stock is unchanged, and conditional SQL guard blocks cross-shop decrement`) injects a Shop B product into Shop A's `cart_draft_items`, verifies `missingProduct` rejection with zero side effects and unchanged Shop B stock, and directly verifies `affectedRows == 0` on the conditional SQL `UPDATE` with wrong `shop_id`. |
| **7** | An inactive product cannot be sold | **PASS** | **Code**: Enforced twice inside `_db.transaction(...)`: pre-write validation (`drift_checkout_repository.dart:459-464`, returning `inactiveProduct`) and conditional SQL predicate `AND is_active = 1` (`L622`). <br>**Test**: `test/features/atomic_cash_checkout_test.dart:283-298` (`rejects empty cart, zero/negative cash, insufficient cash, inactive product... while preserving cart`) deactivates an in-cart product and verifies rejection (`inactiveProduct`) with cart preserved. |
| **8** | A database restart does not lose an unresolved checkout session | **PASS** *(Verified in 2B-2.2)* | **Code**: `checkout_sessions` is persisted in SQLite (`pos_tables.dart:637-654`), and `CheckoutController.submitCashCheckout` (`checkout_providers.dart:212-231`) retains the `checkout_sessions` row on `PosError` or exception so `getOrCreateCheckoutSession` returns the same token after restart. <br>**Tests**: `test/features/checkout_edge_cases_audit_test.dart:327-438` (`Test C: unresolved checkout session survives file-backed DB restart, preserves cart & token, and completes cleanly on retry`) and `L440-L505` (`Test C (Empty-Cart Recovery): persisted unresolved session with empty cart recovers safely across restart`) close and reopen a real file-backed SQLite DB before commit, verify the exact original token and cart survive with zero duplicate sessions, and confirm clean retry/empty-cart handling. |
| **9** | A successful checkout cannot accidentally reuse its previous transaction ID | **PASS** | **Code**: `CheckoutController.submitCashCheckout` (`checkout_providers.dart:201-211`) clears `checkout_sessions` via `clearCheckoutSession` and resets `state.clientTransactionId = null` on `PosSuccess`; `sales.client_transaction_id` also enforces DB-level uniqueness (`idx_sales_client_tx`, `pos_tables.dart:249-253`). <br>**Test**: `test/features/checkout_reliability_patch_test.dart:396-409` asserts `checkout_sessions` is empty after a successful `CheckoutController.submitCashCheckout` and verifies the subsequent `ensureSessionToken()` returns a distinct `thirdToken` (`!= newToken`, `!= persistedToken`). |
| **10** | Schema v4 data remains intact after migration to v5 | **PASS** | **Code**: `EssyPosDatabase._migrateFrom4To5()` (`essy_pos_database.dart:305-321`) is strictly additive (`CREATE TABLE IF NOT EXISTS "checkout_sessions"` and `CREATE UNIQUE INDEX IF NOT EXISTS "idx_checkout_sessions_client_tx"`). <br>**Tests**: `test/features/checkout_reliability_patch_test.dart:464-525` (`backward-compatible v4 -> v5 migration...`) upgrades a file-backed v4 DB to v5 and verifies `checkout_sessions` creation plus preserved `cart_draft_items` and `products`; `test/database/database_foundation_and_migration_test.dart:500-565` verifies preserved legacy `sales` and `sale_items` through full upgrade to `user_version == 5`. |

---

## 4. Overall Verdict (Updated after Phase 2B-2.2)

- **Confirmed Defects (`FAIL`)**: **0**
- **Verified Passing (`PASS`)**: **10 / 10** (Edge cases 1–10 all verified directly by source inspection and automated tests; **57/57** tests passing, `flutter analyze` 0 issues, Android Debug APK built)
- **Remaining `NEEDS REVIEW`**: **0** (see `docs/PHASE_2B_2_2_FINAL_EDGE_CASE_REPORT.md`)
