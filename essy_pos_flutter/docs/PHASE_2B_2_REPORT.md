# Essy POS Flutter — Phase 2B-2 Report: Atomic Offline Cash Checkout

**Date**: 2026-12-26 (`Asia/Colombo`)  
**Scope**: Fully offline, single-transaction cash checkout, two-layer duplicate checkout protection, live stock-ledger & price revalidation, immutable sale/receipt snapshots, receipt reopening, and crash recovery.  
**Excluded Per Scope**: Cloud/multi-device synchronization, refunds, and Bluetooth/USB thermal printing (reserved for Phase 3–5).  
**Original Kotlin Project (`../app`)**: Preserved 100% untouched.

---

## 1. Atomic SQLite Transaction Design (`DriftCheckoutRepository`)

Implemented in `lib/features/checkout/data/drift_checkout_repository.dart`, executing every checkout inside a single `_db.transaction(...)` with zero floating-point math (`LkrMoney` 64-bit integer cents + milli-units):

1. **Authenticated Identity & Authorization Check**: Revalidates `shops`, `devices` (`device.shopId == context.shopId`), active `users`, and active `shop_members` directly against SQLite (never trusting arbitrary UI shop/cashier IDs).
2. **Idempotency Replay Check**: Queries `sales` by `client_transaction_id` inside the transaction; if already committed for this shop, returns the persisted immutable `SaleReceipt` (`wasIdempotentReplay: true`).
3. **Authoritative Cart & Live Product Revalidation**:
   - Reads `cart_draft_items` strictly for `(shop_id, cashier_id, device_id)`.
   - Re-reads live `products` rows for every item, verifying existence (`missingProduct`), active status (`inactiveProduct`), unchanged selling price vs `unit_price_cents_snapshot` (`priceChanged`), quantity limits (`invalidQuantity`), and `current_stock_milli >= quantity_milli` (`insufficientStock`).
4. **Payment & Overflow Validation**: Validates `discountCents`, `cashReceivedCents > 0`, `cashReceivedCents >= totalCents`, exact change due (`cashReceivedCents - totalCents`), and 64-bit integer overflow safety (`LkrMoney.safeAddCents` / `safeSubtractCents` / `lineTotalCents`).
5. **Atomic Multi-Table Commit**:
   - Generates `UUIDv4` `saleId` and sequential receipt number (`"${deviceCode}-${yyyyMMdd}-${seq.padLeft(4, '0')}"`), incrementing `shops.next_sale_sequence`.
   - Inserts `sales` (`status = COMPLETED`, `payment_method = CASH`, `sync_status = PENDING`).
   - Inserts `sale_items` with immutable `product_name_snapshot`, `unit_type_snapshot`, `unit_price_cents_snapshot`, and `unit_cost_cents_snapshot`.
   - Inserts `payments` (`PaymentMethod.CASH`, `amount_tendered_cents`, `change_given_cents`, `net_amount_cents`).
   - Deducts `products.current_stock_milli`, increments `sales_count` / `last_sold_at_epoch_ms`, and appends immutable `stock_movements` (`StockMovementType.SALE`, `quantity_delta_milli = -qty`, `balance_after_milli`, `reference_id = saleId`).
   - Inserts `sync_events` outbox record (`SyncEntityType.SALE`, `SyncOperation.CREATE`, `SyncStatus.PENDING`).
   - Clears **only** `(shop_id, cashier_id, device_id)` rows in `cart_draft_items` right before commit.
6. **Verified Rollback**: Tested via an injected `beforeCommitHook` failure right before commit—confirming zero `sales`, `sale_items`, `payments`, `SALE` `stock_movements`, unchanged product stock and `next_sale_sequence`, and 100% preserved `cart_draft_items`.

---

## 2. Two-Layer Duplicate Checkout Protection & Idempotency

1. **Layer 1 (In-Memory Guard)**:
   - `CheckoutController` maintains a synchronous `isSubmitting` flag that ignores rapid duplicate button taps while a checkout is in flight.
   - `DriftCheckoutRepository` serializes concurrent requests per `AuthenticatedCheckoutContext` via `_scopeLocks`.
   - `CheckoutController.ensureSessionToken()` mints one `UUIDv4` `clientTransactionId` per checkout attempt and **reuses the exact same token on retries** until a sale commits.
2. **Layer 2 (Database Idempotency)**:
   - SQLite `UNIQUE INDEX idx_sales_client_tx ON sales(client_transaction_id)` combined with the in-transaction replay lookup guarantees that even 6 simultaneous checkout calls or an uncertain post-commit retry creates **at most one sale** and deducts stock **exactly once**.

---

## 3. Stock Validation Strategy

- Inside the checkout transaction, each item's `quantity_milli` is checked against live `products.current_stock_milli`.
- Negative stock is never silently permitted: if `current_stock_milli < quantity_milli`, checkout aborts with `insufficientStock` and preserves the cart intact.
- Every committed sale writes an append-only `StockMovementType.SALE` row referencing `saleId`, preserving `SUM(stock_movements.quantity_delta_milli) == products.current_stock_milli` without ever mutating historical stock movements.

---

## 4. Receipt Architecture & Crash Recovery

- **Immutable Snapshot Receipts (`SaleReceipt` & `ReceiptLineItem`)**:
  - Built solely from persisted `sales`, `sale_items`, `shops`, and `users` rows—never reading live mutable `products.name` or `products.selling_price_cents`.
  - `ReceiptDetailScreen` (`/sales/receipt/:saleId`) and `SalesReceiptsScreen` (`/sales`) render shop name, receipt reference, `Asia/Colombo` date/time, cashier name, itemized quantities/unit prices/line totals, subtotal, total, cash received, change due, and outbox sync status.
  - Renaming or repricing a product after checkout never alters historical receipts.
- **Crash Recovery**:
  - Verified on a real file-backed WAL SQLite database: after checkout commits and the database + `ProviderContainer` close immediately, reopening fresh instances restores the completed receipt **exactly once** while keeping the cleared cart empty.

---

## 5. Verification & Test Results

| Check | Command | Result |
| :--- | :--- | :--- |
| Dependency Resolution | `flutter pub get` | **Passed** |
| Drift Code Generation | `dart run build_runner build --delete-conflicting-outputs` | **Passed** |
| Localization Generation | `flutter gen-l10n` (`en`, `si`, `ta`) | **Passed** |
| Static Analysis | `flutter analyze` | **Passed (`0` issues)** |
| Automated Tests | `flutter test --reporter expanded` | **Passed (`48 / 48` passing, `0` failed)** |
| Android Debug Build | `flutter build apk --debug` | **Built cleanly** (`build/app/outputs/flutter-apk/app-debug.apk`) |

### Phase 2B-2 Test Suites (`8` new test cases covering all 22 required scenarios)
- `test/features/atomic_cash_checkout_test.dart` (`7` tests):
  - Exact cash payment & overpayment (`Rs. 850.00` total, `Rs. 1,000.00` paid -> `Rs. 150.00` change), multi-item fractional checkout, stock ledger parity, cash payment record, and `PENDING` outbox JSON payload.
  - Empty cart, zero/negative cash, insufficient cash, insufficient stock, unconfirmed price change, inactive product, and missing product rejection with cart preserved.
  - Full SQLite transaction rollback on pre-commit failure (`beforeCommitHook`) with zero partial rows and intact cart.
  - 6-way concurrent checkout requests, idempotent retry, and `CheckoutController` Layer-1 duplicate-tap guard.
  - Immutable receipt snapshot integrity after product rename & price change.
  - Shop isolation, cashier authorization (cross-shop & inactive cashier rejection), and 64-bit integer overflow rejection.
  - File-backed crash recovery after commit (completed sale appears once, cart remains empty after restart).
- `test/features/cash_checkout_and_receipt_widget_test.dart` (`1` end-to-end widget test):
  - Adds 5× Munchee Cream Cracker (`Rs. 850.00`), opens `CashCheckoutDialog`, taps `Rs. 1,000.00`, verifies live `Rs. 150.00` change, completes checkout, verifies `ReceiptDetailScreen`, renames/reprices product, and reopens receipt from `/sales` confirming immutable snapshot.

---

## 6. Known Limitations

- **Discounts UI**: Repository and `CompleteCashSaleUseCase` support exact integer-cent `discountCents` (`0 <= discountCents <= subtotalCents`); an interactive bill-discount dialog can be added alongside Phase 3 operational screens.
- **Refunds & Daily Reports**: Intentionally deferred to Phase 3 per instructions.
- **Receipt Printing / Sharing**: Intentionally out of scope for Phase 2B-2.
