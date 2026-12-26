# Essy POS Flutter — Drift / SQLite Database Schema Specification (v2)

## 1. Verified Schema Parity Status (Phase 1 Implemented)
Implemented in `lib/core/database/tables/pos_tables.dart` and `lib/core/database/essy_pos_database.dart` (with generated code in `essy_pos_database.g.dart`, `schemaVersion = 2`) as a **100% structural and semantic match** to the audited Kotlin Room v2 schema (`../app/schemas/lk.essypos.app.data.local.db.EssyPosDatabase/2.json`).

- **16 Operational Tables Verified in `sqlite_master`**:
  1. `shops`
  2. `users`
  3. `shop_members`
  4. `devices`
  5. `categories`
  6. `products`
  7. `customers`
  8. `sales`
  9. `sale_items`
  10. `sale_refunds` *(added in v2)*
  11. `sale_refund_items` *(added in v2)*
  12. `payments`
  13. `stock_movements`
  14. `sync_events`
  15. `device_sync_cursors`
  16. `cart_draft_items`
- **SQLite Connection Pragmas (`beforeOpen`)**:
  - `PRAGMA foreign_keys = ON;` (verified active via unit tests; enforces `ON DELETE RESTRICT`, `ON DELETE CASCADE`, and `ON DELETE SET NULL`)
  - `PRAGMA journal_mode = WAL;` (enabled for file-backed databases)
  - `PRAGMA synchronous = NORMAL;`
  - `PRAGMA temp_store = MEMORY;`
  - `PRAGMA cache_size = -2000;` (~2 MB page cache ceiling for 2 GB RAM smartphones)
- **Exact Money, Quantity & Enum Wire Format**:
  - All `*_cents` columns store 64-bit signed `INTEGER` LKR cents (`100` = `Rs. 1.00`).
  - All `*_milli` columns store 64-bit signed `INTEGER` milli-units (`1000` = `1.000` whole unit).
  - All enum columns use Drift `textEnum<T>()`, storing exact Kotlin `.name` strings (`OWNER`, `MANAGER`, `CASHIER`, `PCS`, `PACK`, `KG`, `G`, `L`, `ML`, `COMPLETED`, `PARTIALLY_REFUNDED`, `REFUNDED`, `CASH`, `OPENING_STOCK`, `PURCHASE`, `SALE`, `CUSTOMER_RETURN`, `DAMAGED`, `MANUAL_ADJUSTMENT`, `PENDING`, `SYNCING`, `SYNCED`, `FAILED`, `CONFLICT`).

---

## 2. Complete Table, Foreign Key & Index Specification

| # | Table | Primary Key | Foreign Keys (`ON DELETE`) | Named SQLite Indexes (`41` total) |
| :- | :--- | :--- | :--- | :--- |
| 1 | `shops` | `(id)` | — | — |
| 2 | `users` | `(id)` | — | `UNIQUE index_users_phone_or_username(phone_or_username)` |
| 3 | `shop_members` | `(id)` | `shop_id -> shops(id) CASCADE`<br>`user_id -> users(id) RESTRICT` | `UNIQUE index_shop_members_shop_id_user_id(shop_id, user_id)`<br>`index_shop_members_user_id(user_id)`<br>`index_shop_members_shop_id_role(shop_id, role)` |
| 4 | `devices` | `(id)` | `shop_id -> shops(id) CASCADE` | `index_devices_shop_id(shop_id)` |
| 5 | `categories` | `(id)` | `shop_id -> shops(id) CASCADE` | `UNIQUE index_categories_shop_id_name(shop_id, name)`<br>`index_categories_shop_id_is_active_sort_order(shop_id, is_active, sort_order)` |
| 6 | `products` | `(id)` | `shop_id -> shops(id) CASCADE`<br>`category_id -> categories(id) SET NULL` | `idx_products_shop_active_name(shop_id, is_active, name_search_key)`<br>`UNIQUE idx_products_shop_barcode(shop_id, barcode)`<br>`idx_products_shop_category(shop_id, is_active, category_id)`<br>`idx_products_shop_frequent(shop_id, is_active, sales_count, last_sold_at_epoch_ms)`<br>`index_products_category_id(category_id)` |
| 7 | `customers` | `(id)` | `shop_id -> shops(id) CASCADE` | `index_customers_shop_id_name(shop_id, name)`<br>`index_customers_shop_id_phone(shop_id, phone)` |
| 8 | `sales` | `(id)` | `shop_id -> shops(id) RESTRICT`<br>`device_id -> devices(id) RESTRICT`<br>`cashier_id -> users(id) RESTRICT`<br>`customer_id -> customers(id) SET NULL` | `UNIQUE idx_sales_client_tx(client_transaction_id)`<br>`idx_sales_shop_date(shop_id, created_at_epoch_ms)`<br>`idx_sales_shop_cashier(shop_id, cashier_id, created_at_epoch_ms)`<br>`idx_sales_sync_status(sync_status, created_at_epoch_ms)`<br>`index_sales_device_id(device_id)`<br>`index_sales_cashier_id(cashier_id)`<br>`index_sales_customer_id(customer_id)` |
| 9 | `sale_items` | `(id)` | `sale_id -> sales(id) CASCADE`<br>`product_id -> products(id) RESTRICT` | `index_sale_items_sale_id(sale_id)`<br>`index_sale_items_product_id(product_id)` |
| 10 | `sale_refunds` | `(id)` | `shop_id -> shops(id) RESTRICT`<br>`original_sale_id -> sales(id) RESTRICT`<br>`device_id -> devices(id) RESTRICT`<br>`cashier_id -> users(id) RESTRICT` | `index_sale_refunds_original_sale_id(original_sale_id)`<br>`index_sale_refunds_shop_id_created_at_epoch_ms(shop_id, created_at_epoch_ms)`<br>`index_sale_refunds_device_id(device_id)`<br>`index_sale_refunds_cashier_id(cashier_id)` |
| 11 | `sale_refund_items` | `(id)` | `refund_id -> sale_refunds(id) CASCADE`<br>`original_sale_item_id -> sale_items(id) RESTRICT`<br>`product_id -> products(id) RESTRICT` | `index_sale_refund_items_refund_id(refund_id)`<br>`index_sale_refund_items_original_sale_item_id(original_sale_item_id)`<br>`index_sale_refund_items_product_id(product_id)` |
| 12 | `payments` | `(id)` | `sale_id -> sales(id) CASCADE`<br>`shop_id -> shops(id) RESTRICT` | `index_payments_sale_id(sale_id)`<br>`index_payments_shop_id_created_at_epoch_ms(shop_id, created_at_epoch_ms)` |
| 13 | `stock_movements` | `(id)` | `shop_id -> shops(id) RESTRICT`<br>`product_id -> products(id) RESTRICT`<br>`device_id -> devices(id) RESTRICT`<br>`user_id -> users(id) RESTRICT` | `index_stock_movements_shop_id_product_id_created_at_epoch_ms(shop_id, product_id, created_at_epoch_ms)`<br>`index_stock_movements_product_id(product_id)`<br>`index_stock_movements_device_id(device_id)`<br>`index_stock_movements_user_id(user_id)`<br>`index_stock_movements_reference_id(reference_id)`<br>`index_stock_movements_sync_status(sync_status)` |
| 14 | `sync_events` | `(event_id)` | — | `idx_sync_events_status_created(sync_status, created_at_epoch_ms)`<br>`index_sync_events_shop_id(shop_id)` |
| 15 | `device_sync_cursors` | `(shop_id, stream_name)` | — | — |
| 16 | `cart_draft_items` | `(shop_id, product_id)` | `product_id -> products(id) CASCADE` | `index_cart_draft_items_product_id(product_id)` |

---

## 3. Verified `v1 -> v2` Schema Upgrade & Starter Shop Seeding
- **Non-Destructive `v1 -> v2` Upgrade**: `EssyPosDatabase._migrateFrom1To2()` upgrades any 14-table version 1 SQLite database (`PRAGMA user_version = 1`) by creating `sale_refunds`, `sale_refund_items`, and all 7 refund indexes while preserving 100% of existing shops, products, sales, and line items (verified in `test/database/database_foundation_and_migration_test.dart`).
- **First-Launch Sri Lankan Shop Initialization (`DatabaseInitializer`)**: Atomically seeds `"Sampath Grocery & Stores"` (`Galle Road, Panadura`, `LKR`, `Asia/Colombo`), device `C1`, Owner (`PIN 1234`) + Cashier (`PIN 0000`) PBKDF2 accounts, 6 categories, 15 starter Sri Lankan grocery SKUs, and 15 `OPENING_STOCK` ledger movements (`SUM(quantity_delta_milli) == current_stock_milli` verified for all 15 SKUs).
