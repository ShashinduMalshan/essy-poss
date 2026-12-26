# Essy POS — Phase 3A: Inventory Ledger Foundation Report

**Date**: 2026-12-26  
**Project**: `essy_pos_flutter`  
**Scope**: Offline-first permanent inventory ledger, stock receiving & adjustment operations, indexed inventory queries, schema v6 migration, trilingual UI screens, and comprehensive automated tests.  
**Original Kotlin Reference Project**: Preserved 100% untouched.

---

## 1. Implemented Architecture & Features

### Movement Types (`lib/core/constants/pos_enums.dart`)
Extended `StockMovementType` while preserving full backward compatibility with existing Room/Drift wire values:
- `OPENING_STOCK` (inflow)
- `PURCHASE_RECEIVED` (inflow; legacy `PURCHASE` preserved)
- `MANUAL_ADJUSTMENT_IN` (inflow)
- `MANUAL_ADJUSTMENT_OUT` (outflow)
- `DAMAGED` (outflow)
- `EXPIRED` (outflow)
- `SALE` (outflow — unchanged in checkout)
- `SALE_RETURN` (forward-ready inflow for future refunds; legacy `CUSTOMER_RETURN` preserved)

### Schema Migration (`v5 -> v6`)
Implemented non-destructive `EssyPosDatabase._migrateFrom5To6()` (`lib/core/database/essy_pos_database.dart`):
- Added nullable `client_operation_id TEXT` to `stock_movements` + `CREATE UNIQUE INDEX idx_stock_movements_client_op ON stock_movements (client_operation_id)` for persistent duplicate-submission protection.
- Added `business_timestamp_epoch_ms INTEGER NOT NULL DEFAULT 0` to `stock_movements` and backfilled existing rows from `created_at_epoch_ms`.
- Added `idx_stock_movements_shop_business_ts` on `(shop_id, business_timestamp_epoch_ms)` for fast date-filtered movement history.
- Added `idx_products_shop_active_stock` on `(shop_id, is_active, current_stock_milli)` for fast low-stock and out-of-stock queries.

### Domain, Repository & Use Cases (`lib/features/inventory/`)
- **Models** (`domain/inventory_models.dart`): `InventoryOperationContext`, `StockAdjustmentRequest`, `StockMovementModel`, `StockAdjustmentResult`, `ProductStockItem`, `CategoryStockTotal`, `InventoryOverviewSummary`, `StockMovementFilter`, `InventoryValidator`.
- **Repository Contract** (`domain/inventory_repository.dart`): Strictly append-only — intentionally exposes zero edit/delete methods on `stock_movements`.
- **Use Cases** (`domain/inventory_use_cases.dart`): `ReceiveStockUseCase`, `AdjustStockUseCase`.
- **Drift Implementation** (`data/drift_inventory_repository.dart`):
  - Revalidates authenticated `(shopId, deviceId, userId)` and active `shop_members` inside `_db.transaction(...)`.
  - Checks `client_operation_id` inside the transaction for idempotent replay.
  - Enforces shop ownership, active status, unit-type decimal rules, and 64-bit integer overflow bounds.
  - Executes conditional SQL `UPDATE products ... WHERE id = ? AND shop_id = ? AND is_active = 1 [AND current_stock_milli >= ?]` checking `affectedRows == 1` and throwing `_InventoryAbortException` to roll back the entire transaction on failure.
  - Appends immutable `stock_movements` + `sync_events` (`STOCK_MOVEMENT` / `CREATE` / `PENDING`) atomically.
  - Provides bounded, indexed queries for product stock, low-stock, out-of-stock, filtered movement history (by product, type, and `Asia/Colombo` date range), category stock totals, and overview metrics using pure integer milli-units and integer LKR cents (`LkrMoney`).
- **Riverpod Providers & Controller** (`presentation/inventory_providers.dart`): Reactive stream providers + `InventoryActionController` with synchronous in-flight guard and stable `clientOperationId` across retries.

### Trilingual Material 3 UI (`en`, `si`, `ta`)
- `InventoryOverviewScreen` (`/stock`): Active SKUs, low-stock, out-of-stock, total retail valuation in LKR, quick actions, and Stock by Category list.
- `ReceiveStockScreen` (`/stock/receive`): Product selector, positive quantity validation, live projected stock preview, optional invoice/reference and note.
- `StockAdjustmentScreen` (`/stock/adjust`): Increase Stock, Reduce Stock, Damaged Goods, Expired Goods with live projected balance and insufficient-stock guard.
- `LowStockScreen` (`/stock/low-stock`): Low Stock / Out of Stock filter chips with direct restock action.
- `StockMovementHistoryScreen` (`/stock/history`): Bounded ledger history with `Asia/Colombo` date filters (`All`, `Today`, `Last 7 Days`) and movement-type chips.

---

## 2. Verification & Test Results

| Command | Exit Code | Result |
|---|---|---|
| `flutter --no-version-check pub get` | `0` | Resolved cleanly |
| `dart run build_runner build --delete-conflicting-outputs` | `0` | 150 outputs generated |
| `flutter --no-version-check gen-l10n` | `0` | Generated `en`, `si`, `ta` localizations |
| `flutter --no-version-check analyze` | `0` | `No issues found! (2.4s)` |
| `flutter --no-version-check test --reporter expanded` | `0` | **63/63 passed** (`0` failed, `0` skipped) |
| `flutter --no-version-check build apk --debug` | `0` | `✓ Built build/app/outputs/flutter-apk/app-debug.apk` |

### New Phase 3A Tests
- `test/features/inventory_ledger_repository_test.dart` (5 tests):
  1. Opening stock, purchase receiving, manual in/out, damaged, expired, low-stock, out-of-stock, date-filtered history, category totals, and ledger parity.
  2. Validation rejections: zero/negative qty, fractional qty on whole-unit product, insufficient stock, inactive product, and cross-shop isolation.
  3. 5-way concurrent duplicate operation protection, competing concurrent stock reductions (no overselling/negative stock), and atomic rollback before commit.
  4. Full checkout compatibility (`PURCHASE_RECEIVED` -> `SALE` -> `DAMAGED` matching `SUM(quantity_delta_milli)`).
  5. Non-destructive `v5 -> v6` migration and file-backed restart persistence + idempotency.
- `test/features/inventory_ui_widget_test.dart` (1 test): End-to-end navigation across all 5 inventory screens + Sinhala and Tamil layout verification on `360dp` width with zero overflow.

---

## 3. Scope Boundaries & Remaining Items
- Cashier management / PIN switching, sales refunds (`SALE_RETURN`), daily business dashboard, backup/restore, and cloud sync are intentionally outside Phase 3A and reserved for subsequent phases.
