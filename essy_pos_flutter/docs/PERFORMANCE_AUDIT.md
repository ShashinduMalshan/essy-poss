# Essy POS Flutter — Performance Audit & Low-End Device Targets

## 1. Reference Baseline vs. Flutter Verification Rules
Per Section 16 of the migration specification, the Kotlin/Room host measurements (`2.19 MiB` R8 APK, `< 80 ms` 5-item atomic checkout, `<= 80` bounded search rows on 5,000 SKUs) serve as **reference baselines, not automatic Flutter guarantees**. Every Flutter milestone will measure actual Dart/Drift execution rather than assuming parity.

## 2. Low-End Android (`minSdk = 26`, 2 GB RAM) & Desktop Performance Design
1. **Bounded Catalog Queries**: Never load all 5,000+ products into Dart memory. Billing search queries enforce `LIMIT 80` backed by composite SQLite B-Tree indexes (`idx_products_shop_barcode`, `idx_products_shop_active_name`, `idx_products_shop_frequent`).
2. **Background Isolate SQLite**: Drift executes all queries and transactions in a dedicated background isolate (`NativeDatabase.createInBackground`), keeping the Flutter UI isolate free for 60 fps scrolling and touch handling.
3. **2 MB SQLite Cache Ceiling**: `PRAGMA cache_size = -2000` prevents unbounded native SQLite page-cache growth on 2 GB RAM phones.
4. **Granular Riverpod Rebuild Isolation**: `ListView.builder` with explicit item keys and `ref.watch(provider.select(...))` ensures typing in the search bar or incrementing one cart badge does not rebuild unrelated panels or the `TouchNumericKeypad`.
5. **Zero Heavy Visual Overhead**: No Lottie/blur shaders, no physics-heavy page transitions, and `--tree-shake-icons` + `--split-debug-info` enabled for compact release binaries.

## 3. Mandatory Benchmark Suite (To Be Measured & Recorded in Phase 7)
- [ ] **5,000-Product Seeded Catalog**: Measure steady-state indexed barcode prefix search (`O(log N)`), partial name search, and returned list bound (`<= 80` items).
- [ ] **SQLite `EXPLAIN QUERY PLAN`**: Verify `USING INDEX` on barcode lookup, frequent catalog query, sales history feed, and outbox batch query in Drift.
- [ ] **Atomic 5-Item Cash Checkout**: Measure full Drift transaction latency (`Sale` + `5 SaleItems` + `Payment` + `5 StockMovements` + `SyncEvent` + `CartDraft` clear).
- [ ] **6-Way Concurrent Checkout Race**: Verify 6 simultaneous checkout calls with identical `clientTransactionId` commit strictly 1 sale, 1 stock deduction, and 1 outbox event.
