# Essy POS — Phase 2B-2.1 Reliability Patch Report

**Date**: 2026-12-26  
**Project**: `essy_pos_flutter`  
**Scope**: Focused offline checkout reliability patch resolving `DEF-01` (in-memory-only checkout session token) and `GAP-01` (conditional DB-level stock decrement & competing checkout concurrency tests).  
**Original Kotlin Reference Project**: Preserved 100% untouched.

---

## 1. Files Changed

### Source & Generated Database Code
- `lib/core/database/tables/pos_tables.dart` — Added 17th Drift table `CheckoutSessions` (`checkout_sessions`) with composite primary key `(shop_id, cashier_id, device_id)`, cascading FKs, and unique index `idx_checkout_sessions_client_tx`.
- `lib/core/database/essy_pos_database.dart` — Incremented `schemaVersion` from `4` to `5`, added `expectedTableNamesV5`, and implemented non-destructive `_migrateFrom4To5()`.
- `lib/core/database/essy_pos_database.g.dart` — Regenerated via `dart run build_runner build --delete-conflicting-outputs`.
- `lib/features/checkout/domain/checkout_repository.dart` — Added `getOrCreateCheckoutSession`, `recoverCommittedCheckout`, and `clearCheckoutSession` contract methods.
- `lib/features/checkout/data/drift_checkout_repository.dart` — Implemented persistent `checkout_sessions` lifecycle, shop-scoped `_shopLocks`, conditional SQL `UPDATE products ... WHERE id = ? AND shop_id = ? AND is_active = 1 AND current_stock_milli >= ?` with `affectedRows != 1` check and atomic transaction rollback via `_CheckoutAbortException`.
- `lib/features/checkout/presentation/checkout_providers.dart` — Updated `CheckoutController` to persist/load `clientTransactionId` from SQLite via `CheckoutRepository`, added `recoverPendingCheckout()`, and restricted session clearing/rotation strictly to post-commit resolution.

### Tests & Documentation
- `test/features/checkout_reliability_patch_test.dart` *(new)* — 5 comprehensive tests covering competing cashiers, conditional SQL guard rollback, file-backed DB reopen retry, post-restart receipt recovery, token stability & rotation, corrupt/blank session cleanup, and `v4 -> v5` migration.
- `test/database/database_foundation_and_migration_test.dart` — Updated expected table count to `17` (`expectedTableNamesV5`), added `idx_checkout_sessions_client_tx`, and updated upgraded `user_version` assertion to `5`.
- `test/features/product_and_category_repository_test.dart` — Updated legacy `v2` upgrade test `user_version` expectation to `5`.
- `test/features/persistent_cart_repository_test.dart` — Updated legacy `v3` upgrade test `user_version` expectation to `5`.
- `docs/PHASE_2B_2_FINAL_AUDIT.md` — Updated with Phase 2B-2.1 resolution status for `DEF-01` and `GAP-01`.
- `docs/PHASE_2B_2_1_RELIABILITY_PATCH_REPORT.md` *(this report)*.

---

## 2. Database Migration Details (`v4 -> v5`)

- **Schema Version**: `4 -> 5`
- **Migration Method**: `EssyPosDatabase._migrateFrom4To5()` in `lib/core/database/essy_pos_database.dart`
- **Table Added**: `checkout_sessions`
  - `shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE`
  - `cashier_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE`
  - `device_id TEXT NOT NULL REFERENCES devices(id) ON DELETE CASCADE`
  - `client_transaction_id TEXT NOT NULL`
  - `created_at_epoch_ms INTEGER NOT NULL`
  - `updated_at_epoch_ms INTEGER NOT NULL`
  - `PRIMARY KEY (shop_id, cashier_id, device_id)`
- **Index Added**: `CREATE UNIQUE INDEX IF NOT EXISTS "idx_checkout_sessions_client_tx" ON "checkout_sessions" ("client_transaction_id")`
- **Backward Compatibility**: Completely non-destructive (`CREATE TABLE IF NOT EXISTS` / `CREATE UNIQUE INDEX IF NOT EXISTS`). Existing `v1`, `v2`, `v3`, and `v4` databases upgrade cleanly to `v5` with zero data loss, verified by automated file-backed migration tests.

---

## 3. Persistent Checkout Recovery Design (`DEF-01`)

1. **Scoped Session Persistence**: `DriftCheckoutRepository.getOrCreateCheckoutSession` validates the authenticated `(shopId, cashierId, deviceId)` context inside SQLite and returns the existing non-empty `client_transaction_id` from `checkout_sessions`, minting and persisting a new UUID v4 only when no valid session exists. Corrupt/blank session rows are safely deleted and replaced.
2. **Stable Token Across Retryable Failures**: On `PosError` (e.g., `insufficientCash`, `insufficientStock`, `storageError`) or thrown exceptions, `CheckoutController.submitCashCheckout` does **not** clear `checkout_sessions`. Retrying the unfinished checkout—either in-process or after a cold app restart—reuses the exact same persisted `client_transaction_id`.
3. **Post-Commit Crash Recovery**: `completeCashSale` intentionally leaves `checkout_sessions` intact inside the commit transaction so that if the process terminates immediately after SQLite commit and before the UI receives the receipt, `CheckoutController.recoverPendingCheckout()` looks up the persisted `client_transaction_id` in `sales`, returns the original immutable `SaleReceipt` (`wasIdempotentReplay: true`) without creating a second sale, and clears the session only once recovery resolves.
4. **Safe Rotation on New Sales**: `CheckoutController` calls `clearCheckoutSession(context, expectedClientTransactionId: token)` only after `PosSuccess` (or successful recovery). Starting a genuinely new checkout mints a brand-new unique UUID v4.

---

## 4. Conditional Stock Decrement Design (`GAP-01`)

Inside `DriftCheckoutRepository.completeCashSale`'s single `_db.transaction(...)`:

```sql
UPDATE products
SET
  current_stock_milli = current_stock_milli - ?1,
  sales_count = sales_count + 1,
  last_sold_at_epoch_ms = ?2,
  updated_at_epoch_ms = ?2
WHERE id = ?3
  AND shop_id = ?4
  AND is_active = 1
  AND current_stock_milli >= ?1
```

- Executed via `_db.customUpdate(..., updates: {_db.products}, updateKind: UpdateKind.update)` so Drift reactive streams remain in sync.
- Checks `if (affectedRows != 1)` and throws `_CheckoutAbortException(PosError(..., code: 'insufficientStock'))` inside `_db.transaction(...)`, causing SQLite to roll back the entire transaction (`shops.nextSaleSequence`, `sales`, `sale_items`, `payments`, `stock_movements`, `sync_events`, and any earlier product decrements) while preserving `cart_draft_items`.
- Reads the exact post-decrement `current_stock_milli` inside the same transaction to write `stock_movements.balance_after_milli`, guaranteeing strict parity between `products.current_stock_milli` and `SUM(stock_movements.quantity_delta_milli)`.
- Repository serialization `_shopLocks` is also widened to `shopId` (rather than per-cashier context) as an additional layer alongside SQLite's conditional guard.

---

## 5. Verification & Test Results

| Command | Exit Code | Result |
|---|---|---|
| `flutter --no-version-check pub get` | `0` | Dependencies resolved cleanly |
| `dart run build_runner build --delete-conflicting-outputs` | `0` | 48 outputs generated (`18.9s`) |
| `flutter --no-version-check analyze` | `0` | `No issues found! (ran in 2.9s)` |
| `flutter --no-version-check test --reporter expanded` | `0` | **53/53 passed** (`0` failed, `0` skipped, ~7s) |
| `flutter --no-version-check build apk --debug` | `0` | `✓ Built build/app/outputs/flutter-apk/app-debug.apk` (`9.2s`) |

### New Tests Added (`test/features/checkout_reliability_patch_test.dart`)
1. **Competing Independent Cashiers Racing for Final Stock**: Two distinct cashiers with independent `AuthenticatedCheckoutContext`s, `CartScope`s, `CheckoutRequest`s, and independent `DriftCheckoutRepository` instances race concurrently for `4 kg` each when only `5 kg` exist. Verifies exactly 1 succeeds, 1 fails with `insufficientStock`, remaining stock is `1.000 kg` (`>= 0`), `SUM(stock_movements) == 1000`, zero partial rows for the failed checkout, winner's cart cleared, loser's cart preserved.
2. **Conditional SQL Stock Guard Rollback**: Uses `beforeStockDecrementHook` to drop stock below the required quantity right before the conditional `UPDATE` executes. Verifies `affectedRows == 0` triggers full SQLite rollback (zero `sales`, `sale_items`, `payments`, `SALE` `stock_movements`, `SALE` `sync_events`, `nextSaleSequence == 1`, stock restored, cart intact).
3. **Persistent Recovery, File-Backed Reopen Retry, Token Stability & Rotation**: Verifies retryable failure (`insufficientCash`) preserves the persisted token, simulated crash after SQLite commit before session clear recovers the exact original immutable receipt on restart via `recoverPendingCheckout()` and via `completeCashSale()` retry after DB reopen without creating a duplicate sale, and starting a new sale rotates to a new unique UUID.
4. **Invalid / Blank Session Handling**: Injects corrupt/blank `checkout_sessions` rows and verifies both `recoverCommittedCheckout()` and `getOrCreateCheckoutSession()` clean up and recover safely.
5. **Backward-Compatible `v4 -> v5` Migration**: Downgrades a populated file-backed DB to schema `v4` (`PRAGMA user_version = 4`, no `checkout_sessions`), reopens with `EssyPosDatabase` (`schemaVersion = 5`), and verifies `checkout_sessions` is created while existing cart and product records remain intact.

---

## 6. Remaining Limitations

- Automatic UI navigation to `ReceiptDetailScreen` on app launch when `recoverPendingCheckout()` finds a post-crash committed sale is exposed cleanly on `CheckoutController.recoverPendingCheckout()` and tested end-to-end at the Riverpod/SQLite layer; wiring a dedicated startup banner/redirect into the main POS shell is deferred to Phase 3 (Operations & Session Management).
- Multi-device stock synchronization, refunds, and cloud sync remain intentionally outside Phase 2B-2.1 scope.
