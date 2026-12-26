# Essy POS Flutter — Phase 2B-1 Report: Persistent Cart Engineering

**Date**: 2026-12-26 (`Asia/Colombo`)  
**Scope**: Crash-resilient, offline-first persistent shopping cart (`cart_draft_items`), exact integer-cent & milli-unit calculations, live product availability & price-change handling, shop/cashier/device isolation, concurrency serialization, and low-end Material 3 Cart UI.  
**Excluded Per Scope**: Cash checkout, payment records, completed sales, stock movement modifications, and backend synchronization (reserved for Phase 2B-2+).  
**Original Kotlin Project (`../app`)**: Preserved 100% untouched.

---

## 1. Architecture

Implemented under the feature-first Clean Architecture in `lib/features/cart/`:
- **Domain (`lib/features/cart/domain/`)**:
  - `cart_model.dart`: Immutable `CartScope` (`shopId`, `cashierId`, `deviceId`), `CartItemAvailability`, `CartItemModel`, `CartSummary`, `CartErrorCode`, and `CartValidator`.
  - `cart_repository.dart`: Abstract `CartRepository` contract (`watchCart`, `getCart`, `addProduct`, `increaseQuantity`, `decreaseQuantity`, `setExactQuantity`, `confirmPriceChange`, `removeItem`, `clearCart`).
  - Zero `double` arithmetic: all line totals (`LkrMoney.lineTotalCents`), subtotals (`LkrMoney.safeAddCents`), and total milli-quantities use exact 64-bit integer / `BigInt` math with explicit overflow detection.
- **Data (`lib/features/cart/data/drift_cart_repository.dart`)**:
  - Backed by the existing `cart_draft_items` SQLite table (zero extra tables added).
  - Per-scope async serialization chain (`_serialized(scope, ...)`) prevents lost updates and duplicate-key races during rapid concurrent cashier taps.
  - Every write executes inside `_db.transaction(...)` and rolls back atomically if any validation or 64-bit overflow check fails.
- **Presentation (`lib/features/cart/presentation/`)**:
  - `cart_providers.dart`: `cartRepositoryProvider`, `activeCartScopeProvider`, `activeCartProvider` (reactive Drift stream), and `CartController`.
  - `cart_panel.dart`: Low-end optimized Material 3 cart panel with `>= 48dp` quantity controls, exact fractional/whole quantity dialog, unavailable-product warning banners, price-change confirmation banners, clear-cart confirmation dialog, and sticky subtotal footer.
  - `sell_cart_workspace_screen.dart`: Adaptive mobile (`< 600dp` 2-tab Catalog / Cart with sticky cart dock) and desktop (`>= 600dp` 58/42 two-panel) workspace wired to `/sell`.

---

## 2. Cart Persistence Strategy & Database Operations (Schema v4)

- **Non-Destructive Schema Upgrade (`v3 -> v4`)**:
  - Upgraded `cart_draft_items` without creating any extra tables:
    - Added `cashier_id TEXT NOT NULL DEFAULT ''`, `device_id TEXT NOT NULL DEFAULT ''`, and `unit_price_cents_snapshot INTEGER NOT NULL DEFAULT 0`.
    - Expanded primary key to `PRIMARY KEY (shop_id, cashier_id, device_id, product_id)` and added index `idx_cart_draft_scope_order (shop_id, cashier_id, device_id, added_order)`.
    - Migration `_migrateFrom3To4()` preserves any existing v3 `cart_draft_items` rows and backfills `unit_price_cents_snapshot` from `products.selling_price_cents`.
- **Crash, Force-Stop & Restart Survival**:
  - Every add, increment, decrement, exact quantity update, price confirmation, removal, and clear commits immediately to SQLite WAL storage before updating UI state.
  - Because `cart_draft_items` enforces `PRIMARY KEY (shop_id, cashier_id, device_id, product_id)`, duplicate rows for the same product in a cashier's cart are structurally impossible, while multiple cashiers in the same shop maintain 100% isolated carts.

---

## 3. Product Availability Handling

- **Never Silently Deletes Cart Items on Product Deactivation**:
  - Updated `DriftProductRepository.setProductActiveStatus` so deactivating a product leaves existing `cart_draft_items` rows intact.
- **Live SQLite Revalidation**:
  - `watchCart` and `getCart` always `INNER JOIN products` fresh from SQLite rather than trusting cached product metadata.
  - When `is_active == 0`, the cart item is flagged `CartItemAvailability.productInactive`:
    - Displays a high-contrast `UNAVAILABLE` banner explaining that the product was deactivated and cannot be sold.
    - Disables quantity increment/edit controls while keeping the `Remove` button active.
    - Sets `CartSummary.isReadyForCheckout == false` until the cashier removes the unavailable item.

---

## 4. Price-Change Handling & Financial Determinism

- When an item enters the cart, its exact `selling_price_cents` is stored in `cart_draft_items.unit_price_cents_snapshot`.
- On every read, the repository compares `unit_price_cents_snapshot` against live `products.selling_price_cents`:
  - If they differ (`item.hasPriceChanged == true`), the cart's `lineTotalCents` and `subtotalCents` remain deterministically anchored to `snapshotUnitPriceCents` (never silently altering the total, even if the cashier increases quantity).
  - The UI shows a warning banner displaying both previous and current prices (`Price changed: Rs. X -> Rs. Y`) with an explicit **Apply New Price** button (`confirmPriceChange`), and blocks checkout (`isReadyForCheckout == false`) until confirmed or removed.

---

## 5. Verification & Test Results

| Check | Command | Result |
| :--- | :--- | :--- |
| Dependency Resolution | `flutter pub get` | **Passed** |
| Drift v4 Code Generation | `dart run build_runner build --delete-conflicting-outputs` | **Passed** |
| Localization Generation | `flutter gen-l10n` (`en`, `si`, `ta`) | **Passed** |
| Static Analysis | `flutter analyze` | **Passed (`0` issues)** |
| Automated Tests | `flutter test --reporter expanded` | **Passed (`40 / 40` passing, `0` failed)** |
| Android Debug Build | `flutter build apk --debug` | **Built cleanly** (`build/app/outputs/flutter-apk/app-debug.apk`) |

### New Phase 2B-1 Test Coverage (`10` new tests, all 30 prior tests preserved)
- `test/features/persistent_cart_repository_test.dart` (`8` tests covering all 14 required scenarios):
  1. Adding products, duplicate prevention, increment/decrement, exact fractional quantities (`0.75 kg`, `0.333 kg`), removal, and clear.
  2. Invalid, zero, negative, non-decimal-unit fractional (`PCS`), `maxQuantityMilli`, single-line 64-bit overflow, and multi-item subtotal overflow rollback.
  3. Product deactivation while in cart (preserved as `productInactive`, increment blocked, checkout blocked, explicit removal works).
  4. Catalog price change while in cart (previous vs current price detected, total unchanged until explicit `confirmPriceChange`).
  5. Shop, cashier, and device isolation (two cashiers in Shop A + Shop B).
  6. 10-way concurrent `addProduct` serialization with zero lost updates.
  7. Cold file-backed SQLite reconnection & simulated Riverpod application restart recovery.
  8. Non-destructive `v3 -> v4` migration preserving existing cart drafts and backfilling price snapshots.
- `test/features/persistent_cart_widget_test.dart` (`2` tests):
  - Full UI flow (add, `>= 48dp` controls, fractional exact quantity dialog, live price-change confirmation, live deactivation warning, clear-cart confirmation dialog).
  - Sinhala (`si`) and Tamil (`ta`) `1.3x` text-scale rendering on `360 x 640` mobile viewport with zero `RenderFlex` overflow.

---

## 6. Known Limitations

- **Checkout & Payment**: Intentionally excluded from Phase 2B-1 (`CartPanel` shows an offline-saved readiness banner; cash payment, discounts, atomic sale persistence, and stock deductions land in Phase 2B-2).
- **Cashier Switching UI**: Cart isolation by `cashierId` is implemented and tested at the database/repository level; runtime cashier PIN switching UI lands in Phase 3.
