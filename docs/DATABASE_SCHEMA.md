# Essy POS — Database Schema Specification (Room / SQLite v2)

## 1. Core Database Rules
- **Schema Version**: **`2`** (exported to `app/schemas/lk.essypos.app.data.local.db.EssyPosDatabase/1.json` and `2.json`).
- **Migration Policy**: Explicit non-destructive `Migration` path (`MIGRATION_1_2`); `fallbackToDestructiveMigration` is strictly disabled so app updates never wipe shop records.
- **Engine**: Android Room over SQLite in **WAL (`Write-Ahead Logging`)** journal mode (`PRAGMA synchronous = NORMAL`, `PRAGMA temp_store = MEMORY`, `PRAGMA cache_size = -2000` [2 MB ceiling]).
- **Identifiers**: Client-generated `UUIDv4` strings (`TEXT NOT NULL PRIMARY KEY`) across all 16 business tables.
- **Monetary & Quantity Representation**: Exact `INTEGER` (`Long`) in **LKR cents** (`1 LKR = 100 cents`) and **milli-units** (`1 whole unit = 1000 milli-units`). Zero `Float` or `Double` columns.
- **Timestamps**: UTC epoch milliseconds (`INTEGER NOT NULL`) rendered in `Asia/Colombo`.
- **Deletion Policy**: Soft-deactivation (`products.is_active = 0`) with `ON DELETE RESTRICT` foreign keys on `sale_items`, `sale_refund_items`, and `stock_movements`.

---

## 2. Complete 16-Table Schema

1. **`shops`**: `id (PK)`, `name`, `address`, `phone`, `currency_code`, `timezone_id`, `next_sale_sequence`, `created_at_epoch_ms`, `updated_at_epoch_ms`.
2. **`users`**: `id (PK)`, `full_name`, `phone_or_username (UNIQUE)`, `pin_hash` (PBKDF2-HMAC-SHA256), `password_hash`, `is_active`, `created_at_epoch_ms`.
3. **`shop_members`**: `id (PK)`, `shop_id (FK)`, `user_id (FK)`, `role` (`OWNER` | `MANAGER` | `CASHIER`), `is_active`, `created_at_epoch_ms`. `UNIQUE(shop_id, user_id)`.
4. **`devices`**: `id (PK)`, `shop_id (FK)`, `device_name`, `device_code`, `last_synced_at_epoch_ms`, `registered_at_epoch_ms`.
5. **`categories`**: `id (PK)`, `shop_id (FK)`, `name`, `sort_order`, `is_active`, `created_at_epoch_ms`, `updated_at_epoch_ms`. `UNIQUE(shop_id, name)`.
6. **`products`**: `id (PK)`, `shop_id (FK)`, `category_id (FK)`, `name`, `name_search_key`, `barcode`, `selling_price_cents`, `cost_price_cents`, `current_stock_milli`, `min_stock_milli`, `unit_type`, `sales_count`, `last_sold_at_epoch_ms`, `is_active`, `created_at_epoch_ms`, `updated_at_epoch_ms`.
   - Indices: `idx_products_shop_active_name`, `UNIQUE idx_products_shop_barcode (shop_id, barcode)`, `idx_products_shop_category`, `idx_products_shop_frequent`.
7. **`customers`**: `id (PK)`, `shop_id (FK)`, `name`, `phone`, `notes`, `is_active`, `created_at_epoch_ms`, `updated_at_epoch_ms`.
8. **`sales`**: `id (PK)`, `shop_id (FK)`, `device_id (FK)`, `cashier_id (FK)`, `customer_id (FK)`, `sale_number`, `client_transaction_id (UNIQUE)`, `status` (`COMPLETED` | `PARTIALLY_REFUNDED` | `REFUNDED`), `subtotal_cents`, `discount_cents`, `total_cents`, `amount_paid_cents`, `change_given_cents`, `payment_method`, `sync_status`, `reversal_of_sale_id`, `created_at_epoch_ms`.
   - Indices: `UNIQUE idx_sales_client_tx`, `idx_sales_shop_date`, `idx_sales_shop_cashier`, `idx_sales_sync_status`.
9. **`sale_items`**: `id (PK)`, `sale_id (FK CASCADE)`, `product_id (FK RESTRICT)`, `product_name_snapshot`, `unit_type_snapshot`, `unit_price_cents_snapshot`, `unit_cost_cents_snapshot`, `quantity_milli`, `line_discount_cents`, `line_total_cents`.
10. **`sale_refunds`** *(Added in v2 via `MIGRATION_1_2`)*:
    | Column | SQLite Type | Constraints | Description |
    | :--- | :--- | :--- | :--- |
    | `id` | `TEXT` | `PRIMARY KEY NOT NULL` | Refund UUIDv4 |
    | `shop_id` | `TEXT` | `NOT NULL FK -> shops(id) RESTRICT` | Shop ID |
    | `original_sale_id` | `TEXT` | `NOT NULL FK -> sales(id) RESTRICT` | Original sale preserved in `sales` |
    | `device_id` | `TEXT` | `NOT NULL FK -> devices(id) RESTRICT` | Device recording refund |
    | `cashier_id` | `TEXT` | `NOT NULL FK -> users(id) RESTRICT` | Authorized Owner/Manager ID |
    | `refund_number` | `TEXT` | `NOT NULL` | Human-readable ref (`RF-C1-20261225-0001-1`) |
    | `reason` | `TEXT` | `NOT NULL` | Mandatory audit reason |
    | `total_refund_cents` | `INTEGER` | `NOT NULL` | Exact refunded cents |
    | `return_to_stock` | `INTEGER` | `NOT NULL` | `1` if returned to sellable inventory |
    | `sync_status` | `TEXT` | `NOT NULL` | `PENDING`, `SYNCING`, `SYNCED`, `FAILED`, `CONFLICT` |
    | `created_at_epoch_ms` | `INTEGER` | `NOT NULL` | Refund timestamp |
    - Indices: `INDEX(original_sale_id)`, `INDEX(shop_id, created_at_epoch_ms)`, `INDEX(device_id)`, `INDEX(cashier_id)`.
11. **`sale_refund_items`** *(Added in v2 via `MIGRATION_1_2`)*:
    | Column | SQLite Type | Constraints | Description |
    | :--- | :--- | :--- | :--- |
    | `id` | `TEXT` | `PRIMARY KEY NOT NULL` | Line UUIDv4 |
    | `refund_id` | `TEXT` | `NOT NULL FK -> sale_refunds(id) CASCADE` | Parent refund |
    | `original_sale_item_id`| `TEXT` | `NOT NULL FK -> sale_items(id) RESTRICT` | Original line item |
    | `product_id` | `TEXT` | `NOT NULL FK -> products(id) RESTRICT` | Product reference |
    | `quantity_refunded_milli`| `INTEGER` | `NOT NULL` | Refunded quantity in milli-units |
    | `refund_amount_cents` | `INTEGER` | `NOT NULL` | Refunded amount in cents |
    - Indices: `INDEX(refund_id)`, `INDEX(original_sale_item_id)`, `INDEX(product_id)`.
12. **`payments`**: `id (PK)`, `sale_id (FK CASCADE)`, `shop_id (FK RESTRICT)`, `method`, `amount_tendered_cents`, `change_given_cents`, `net_amount_cents`, `created_at_epoch_ms`.
13. **`stock_movements`**: `id (PK)`, `shop_id (FK)`, `product_id (FK RESTRICT)`, `device_id (FK)`, `user_id (FK)`, `movement_type` (`OPENING_STOCK` | `PURCHASE` | `SALE` | `CUSTOMER_RETURN` | `DAMAGED` | `MANUAL_ADJUSTMENT`), `quantity_delta_milli`, `balance_after_milli`, `reference_id`, `note`, `sync_status`, `created_at_epoch_ms`.
14. **`sync_events`**: `event_id (PK)`, `shop_id`, `device_id`, `entity_type` (`SHOP` | `PRODUCT` | `SALE` | `SALE_REFUND` | `STOCK_MOVEMENT`), `entity_id`, `operation` (`CREATE` | `UPDATE` | `REVERSE`), `payload_json`, `sync_status`, `retry_count`, `last_error`, `created_at_epoch_ms`, `updated_at_epoch_ms`.
15. **`device_sync_cursors`**: `(shop_id, stream_name) (PK)`, `server_cursor`, `updated_at_epoch_ms`.
16. **`cart_draft_items`**: `(shop_id, product_id) (PK)`, `quantity_milli`, `added_order`, `updated_at_epoch_ms`.
