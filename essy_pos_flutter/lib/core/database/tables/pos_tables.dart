import 'package:drift/drift.dart';
import 'package:essy_pos_flutter/core/constants/pos_enums.dart';

// ============================================================================
// 1. shops
// ============================================================================
@DataClassName('ShopRow')
class Shops extends Table {
  @override
  String get tableName => 'shops';

  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  TextColumn get address => text().named('address').nullable()();
  TextColumn get phone => text().named('phone').nullable()();
  TextColumn get currencyCode =>
      text().named('currency_code').withDefault(const Constant('LKR'))();
  TextColumn get timezoneId =>
      text().named('timezone_id').withDefault(const Constant('Asia/Colombo'))();
  IntColumn get nextSaleSequence =>
      integer().named('next_sale_sequence').withDefault(const Constant(1))();
  IntColumn get inactivityLockSeconds => integer()
      .named('inactivity_lock_seconds')
      .withDefault(const Constant(300))();
  BoolColumn get setupCompleted =>
      boolean().named('setup_completed').withDefault(const Constant(true))();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();
  IntColumn get updatedAtEpochMs => integer().named('updated_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 2. users
// ============================================================================
@DataClassName('UserRow')
@TableIndex(
  name: 'index_users_phone_or_username',
  columns: {#phoneOrUsername},
  unique: true,
)
class Users extends Table {
  @override
  String get tableName => 'users';

  TextColumn get id => text().named('id')();
  TextColumn get fullName => text().named('full_name')();
  TextColumn get phoneOrUsername => text().named('phone_or_username')();
  TextColumn get pinHash => text().named('pin_hash')();
  TextColumn get passwordHash => text().named('password_hash').nullable()();
  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();
  IntColumn get failedPinAttempts =>
      integer().named('failed_pin_attempts').withDefault(const Constant(0))();
  IntColumn get pinLockedUntilEpochMs =>
      integer().named('pin_locked_until_epoch_ms').nullable()();
  IntColumn get pinUpdatedAtEpochMs =>
      integer().named('pin_updated_at_epoch_ms').nullable()();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 3. shop_members
// ============================================================================
@DataClassName('ShopMemberRow')
@TableIndex(
  name: 'index_shop_members_shop_id_user_id',
  columns: {#shopId, #userId},
  unique: true,
)
@TableIndex(
  name: 'index_shop_members_user_id',
  columns: {#userId},
)
@TableIndex(
  name: 'index_shop_members_shop_id_role',
  columns: {#shopId, #role},
)
class ShopMembers extends Table {
  @override
  String get tableName => 'shop_members';

  TextColumn get id => text().named('id')();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get userId => text()
      .named('user_id')
      .references(Users, #id, onDelete: KeyAction.restrict)();
  TextColumn get role => textEnum<UserRole>().named('role')();
  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();
  IntColumn get failedPinAttempts =>
      integer().named('failed_pin_attempts').withDefault(const Constant(0))();
  IntColumn get pinLockedUntilEpochMs =>
      integer().named('pin_locked_until_epoch_ms').nullable()();
  IntColumn get pinUpdatedAtEpochMs =>
      integer().named('pin_updated_at_epoch_ms').nullable()();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 4. devices
// ============================================================================
@DataClassName('DeviceRow')
@TableIndex(
  name: 'index_devices_shop_id',
  columns: {#shopId},
)
class Devices extends Table {
  @override
  String get tableName => 'devices';

  TextColumn get id => text().named('id')();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get deviceName => text().named('device_name')();
  TextColumn get deviceCode => text().named('device_code')();
  IntColumn get lastSyncedAtEpochMs =>
      integer().named('last_synced_at_epoch_ms').nullable()();
  IntColumn get registeredAtEpochMs =>
      integer().named('registered_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 5. categories
// ============================================================================
@DataClassName('CategoryRow')
@TableIndex(
  name: 'index_categories_shop_id_name',
  columns: {#shopId, #name},
  unique: true,
)
@TableIndex(
  name: 'index_categories_shop_id_is_active_sort_order',
  columns: {#shopId, #isActive, #sortOrder},
)
class Categories extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text().named('id')();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().named('name')();
  IntColumn get sortOrder =>
      integer().named('sort_order').withDefault(const Constant(0))();
  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();
  IntColumn get failedPinAttempts =>
      integer().named('failed_pin_attempts').withDefault(const Constant(0))();
  IntColumn get pinLockedUntilEpochMs =>
      integer().named('pin_locked_until_epoch_ms').nullable()();
  IntColumn get pinUpdatedAtEpochMs =>
      integer().named('pin_updated_at_epoch_ms').nullable()();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();
  IntColumn get updatedAtEpochMs => integer().named('updated_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 6. products
// ============================================================================
@DataClassName('ProductRow')
@TableIndex(
  name: 'idx_products_shop_active_name',
  columns: {#shopId, #isActive, #nameSearchKey},
)
@TableIndex(
  name: 'idx_products_shop_barcode',
  columns: {#shopId, #barcode},
  unique: true,
)
@TableIndex(
  name: 'idx_products_shop_sku',
  columns: {#shopId, #sku},
  unique: true,
)
@TableIndex(
  name: 'idx_products_shop_category',
  columns: {#shopId, #isActive, #categoryId},
)
@TableIndex(
  name: 'idx_products_shop_frequent',
  columns: {#shopId, #isActive, #salesCount, #lastSoldAtEpochMs},
)
@TableIndex(
  name: 'idx_products_shop_active_stock',
  columns: {#shopId, #isActive, #currentStockMilli},
)
@TableIndex(
  name: 'index_products_category_id',
  columns: {#categoryId},
)
class Products extends Table {
  @override
  String get tableName => 'products';

  TextColumn get id => text().named('id')();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get categoryId => text()
      .named('category_id')
      .nullable()
      .references(Categories, #id, onDelete: KeyAction.setNull)();
  TextColumn get name => text().named('name')();
  TextColumn get nameSearchKey => text().named('name_search_key')();
  TextColumn get sku => text().named('sku').nullable()();
  TextColumn get barcode => text().named('barcode').nullable()();
  TextColumn get imageUrl => text().named('image_url').nullable()();
  IntColumn get sellingPriceCents => integer().named('selling_price_cents')();
  IntColumn get costPriceCents =>
      integer().named('cost_price_cents').nullable()();
  IntColumn get currentStockMilli => integer().named('current_stock_milli')();
  IntColumn get minStockMilli => integer().named('min_stock_milli')();
  TextColumn get unitType => textEnum<UnitType>()
      .named('unit_type')
      .withDefault(const Constant('PCS'))();
  IntColumn get salesCount =>
      integer().named('sales_count').withDefault(const Constant(0))();
  IntColumn get lastSoldAtEpochMs =>
      integer().named('last_sold_at_epoch_ms').nullable()();
  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();
  IntColumn get failedPinAttempts =>
      integer().named('failed_pin_attempts').withDefault(const Constant(0))();
  IntColumn get pinLockedUntilEpochMs =>
      integer().named('pin_locked_until_epoch_ms').nullable()();
  IntColumn get pinUpdatedAtEpochMs =>
      integer().named('pin_updated_at_epoch_ms').nullable()();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();
  IntColumn get updatedAtEpochMs => integer().named('updated_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 7. customers
// ============================================================================
@DataClassName('CustomerRow')
@TableIndex(
  name: 'index_customers_shop_id_name',
  columns: {#shopId, #name},
)
@TableIndex(
  name: 'index_customers_shop_id_phone',
  columns: {#shopId, #phone},
)
class Customers extends Table {
  @override
  String get tableName => 'customers';

  TextColumn get id => text().named('id')();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().named('name')();
  TextColumn get phone => text().named('phone').nullable()();
  TextColumn get notes => text().named('notes').nullable()();
  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();
  IntColumn get failedPinAttempts =>
      integer().named('failed_pin_attempts').withDefault(const Constant(0))();
  IntColumn get pinLockedUntilEpochMs =>
      integer().named('pin_locked_until_epoch_ms').nullable()();
  IntColumn get pinUpdatedAtEpochMs =>
      integer().named('pin_updated_at_epoch_ms').nullable()();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();
  IntColumn get updatedAtEpochMs => integer().named('updated_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 8. sales
// ============================================================================
@DataClassName('SaleRow')
@TableIndex(
  name: 'idx_sales_client_tx',
  columns: {#clientTransactionId},
  unique: true,
)
@TableIndex(
  name: 'idx_sales_shop_date',
  columns: {#shopId, #createdAtEpochMs},
)
@TableIndex(
  name: 'idx_sales_shop_cashier',
  columns: {#shopId, #cashierId, #createdAtEpochMs},
)
@TableIndex(
  name: 'idx_sales_sync_status',
  columns: {#syncStatus, #createdAtEpochMs},
)
@TableIndex(
  name: 'index_sales_device_id',
  columns: {#deviceId},
)
@TableIndex(
  name: 'index_sales_cashier_id',
  columns: {#cashierId},
)
@TableIndex(
  name: 'index_sales_customer_id',
  columns: {#customerId},
)
class Sales extends Table {
  @override
  String get tableName => 'sales';

  TextColumn get id => text().named('id')();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.restrict)();
  TextColumn get deviceId => text()
      .named('device_id')
      .references(Devices, #id, onDelete: KeyAction.restrict)();
  TextColumn get cashierId => text()
      .named('cashier_id')
      .references(Users, #id, onDelete: KeyAction.restrict)();
  TextColumn get customerId => text()
      .named('customer_id')
      .nullable()
      .references(Customers, #id, onDelete: KeyAction.setNull)();
  TextColumn get saleNumber => text().named('sale_number')();
  TextColumn get clientTransactionId => text().named('client_transaction_id')();
  TextColumn get status => textEnum<SaleStatus>()
      .named('status')
      .withDefault(const Constant('COMPLETED'))();
  IntColumn get subtotalCents => integer().named('subtotal_cents')();
  IntColumn get discountCents => integer().named('discount_cents')();
  IntColumn get totalCents => integer().named('total_cents')();
  IntColumn get amountPaidCents => integer().named('amount_paid_cents')();
  IntColumn get changeGivenCents => integer().named('change_given_cents')();
  TextColumn get paymentMethod => textEnum<PaymentMethod>()
      .named('payment_method')
      .withDefault(const Constant('CASH'))();
  TextColumn get syncStatus => textEnum<SyncStatus>()
      .named('sync_status')
      .withDefault(const Constant('PENDING'))();
  TextColumn get reversalOfSaleId =>
      text().named('reversal_of_sale_id').nullable()();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 9. sale_items
// ============================================================================
@DataClassName('SaleItemRow')
@TableIndex(
  name: 'index_sale_items_sale_id',
  columns: {#saleId},
)
@TableIndex(
  name: 'index_sale_items_product_id',
  columns: {#productId},
)
class SaleItems extends Table {
  @override
  String get tableName => 'sale_items';

  TextColumn get id => text().named('id')();
  TextColumn get saleId => text()
      .named('sale_id')
      .references(Sales, #id, onDelete: KeyAction.cascade)();
  TextColumn get productId => text()
      .named('product_id')
      .references(Products, #id, onDelete: KeyAction.restrict)();
  TextColumn get productNameSnapshot => text().named('product_name_snapshot')();
  TextColumn get unitTypeSnapshot =>
      textEnum<UnitType>().named('unit_type_snapshot')();
  IntColumn get unitPriceCentsSnapshot =>
      integer().named('unit_price_cents_snapshot')();
  IntColumn get unitCostCentsSnapshot =>
      integer().named('unit_cost_cents_snapshot').nullable()();
  IntColumn get quantityMilli => integer().named('quantity_milli')();
  IntColumn get lineDiscountCents =>
      integer().named('line_discount_cents').withDefault(const Constant(0))();
  IntColumn get lineTotalCents => integer().named('line_total_cents')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 10. sale_refunds (Added in Room/Drift Schema v2)
// ============================================================================
@DataClassName('SaleRefundRow')
@TableIndex(
  name: 'index_sale_refunds_original_sale_id',
  columns: {#originalSaleId},
)
@TableIndex(
  name: 'index_sale_refunds_shop_id_created_at_epoch_ms',
  columns: {#shopId, #createdAtEpochMs},
)
@TableIndex(
  name: 'index_sale_refunds_device_id',
  columns: {#deviceId},
)
@TableIndex(
  name: 'index_sale_refunds_cashier_id',
  columns: {#cashierId},
)
class SaleRefunds extends Table {
  @override
  String get tableName => 'sale_refunds';

  TextColumn get id => text().named('id')();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.restrict)();
  TextColumn get originalSaleId => text()
      .named('original_sale_id')
      .references(Sales, #id, onDelete: KeyAction.restrict)();
  TextColumn get deviceId => text()
      .named('device_id')
      .references(Devices, #id, onDelete: KeyAction.restrict)();
  TextColumn get cashierId => text()
      .named('cashier_id')
      .references(Users, #id, onDelete: KeyAction.restrict)();
  TextColumn get refundNumber => text().named('refund_number')();
  TextColumn get reason => text().named('reason')();
  IntColumn get totalRefundCents => integer().named('total_refund_cents')();
  BoolColumn get returnToStock =>
      boolean().named('return_to_stock').withDefault(const Constant(true))();
  TextColumn get syncStatus => textEnum<SyncStatus>()
      .named('sync_status')
      .withDefault(const Constant('PENDING'))();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 11. sale_refund_items (Added in Room/Drift Schema v2)
// ============================================================================
@DataClassName('SaleRefundItemRow')
@TableIndex(
  name: 'index_sale_refund_items_refund_id',
  columns: {#refundId},
)
@TableIndex(
  name: 'index_sale_refund_items_original_sale_item_id',
  columns: {#originalSaleItemId},
)
@TableIndex(
  name: 'index_sale_refund_items_product_id',
  columns: {#productId},
)
class SaleRefundItems extends Table {
  @override
  String get tableName => 'sale_refund_items';

  TextColumn get id => text().named('id')();
  TextColumn get refundId => text()
      .named('refund_id')
      .references(SaleRefunds, #id, onDelete: KeyAction.cascade)();
  TextColumn get originalSaleItemId => text()
      .named('original_sale_item_id')
      .references(SaleItems, #id, onDelete: KeyAction.restrict)();
  TextColumn get productId => text()
      .named('product_id')
      .references(Products, #id, onDelete: KeyAction.restrict)();
  IntColumn get quantityRefundedMilli =>
      integer().named('quantity_refunded_milli')();
  IntColumn get refundAmountCents => integer().named('refund_amount_cents')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 12. payments
// ============================================================================
@DataClassName('PaymentRow')
@TableIndex(
  name: 'index_payments_sale_id',
  columns: {#saleId},
)
@TableIndex(
  name: 'index_payments_shop_id_created_at_epoch_ms',
  columns: {#shopId, #createdAtEpochMs},
)
class Payments extends Table {
  @override
  String get tableName => 'payments';

  TextColumn get id => text().named('id')();
  TextColumn get saleId => text()
      .named('sale_id')
      .references(Sales, #id, onDelete: KeyAction.cascade)();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.restrict)();
  TextColumn get method => textEnum<PaymentMethod>()
      .named('method')
      .withDefault(const Constant('CASH'))();
  IntColumn get amountTenderedCents =>
      integer().named('amount_tendered_cents')();
  IntColumn get changeGivenCents => integer().named('change_given_cents')();
  IntColumn get netAmountCents => integer().named('net_amount_cents')();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 13. stock_movements
// ============================================================================
@DataClassName('StockMovementRow')
@TableIndex(
  name: 'index_stock_movements_shop_id_product_id_created_at_epoch_ms',
  columns: {#shopId, #productId, #createdAtEpochMs},
)
@TableIndex(
  name: 'index_stock_movements_product_id',
  columns: {#productId},
)
@TableIndex(
  name: 'index_stock_movements_device_id',
  columns: {#deviceId},
)
@TableIndex(
  name: 'index_stock_movements_user_id',
  columns: {#userId},
)
@TableIndex(
  name: 'index_stock_movements_reference_id',
  columns: {#referenceId},
)
@TableIndex(
  name: 'index_stock_movements_sync_status',
  columns: {#syncStatus},
)
@TableIndex(
  name: 'idx_stock_movements_client_op',
  columns: {#clientOperationId},
  unique: true,
)
@TableIndex(
  name: 'idx_stock_movements_shop_business_ts',
  columns: {#shopId, #businessTimestampEpochMs},
)
class StockMovements extends Table {
  @override
  String get tableName => 'stock_movements';

  TextColumn get id => text().named('id')();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.restrict)();
  TextColumn get productId => text()
      .named('product_id')
      .references(Products, #id, onDelete: KeyAction.restrict)();
  TextColumn get deviceId => text()
      .named('device_id')
      .references(Devices, #id, onDelete: KeyAction.restrict)();
  TextColumn get userId => text()
      .named('user_id')
      .references(Users, #id, onDelete: KeyAction.restrict)();
  TextColumn get movementType =>
      textEnum<StockMovementType>().named('movement_type')();
  IntColumn get quantityDeltaMilli => integer().named('quantity_delta_milli')();
  IntColumn get balanceAfterMilli => integer().named('balance_after_milli')();
  TextColumn get referenceId => text().named('reference_id').nullable()();
  TextColumn get note => text().named('note').nullable()();
  TextColumn get clientOperationId =>
      text().named('client_operation_id').nullable()();
  IntColumn get businessTimestampEpochMs => integer()
      .named('business_timestamp_epoch_ms')
      .withDefault(const Constant(0))();
  TextColumn get syncStatus => textEnum<SyncStatus>()
      .named('sync_status')
      .withDefault(const Constant('PENDING'))();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ============================================================================
// 14. sync_events
// ============================================================================
@DataClassName('SyncEventRow')
@TableIndex(
  name: 'idx_sync_events_status_created',
  columns: {#syncStatus, #createdAtEpochMs},
)
@TableIndex(
  name: 'index_sync_events_shop_id',
  columns: {#shopId},
)
class SyncEvents extends Table {
  @override
  String get tableName => 'sync_events';

  TextColumn get eventId => text().named('event_id')();
  TextColumn get shopId => text().named('shop_id')();
  TextColumn get deviceId => text().named('device_id')();
  TextColumn get entityType =>
      textEnum<SyncEntityType>().named('entity_type')();
  TextColumn get entityId => text().named('entity_id')();
  TextColumn get operation => textEnum<SyncOperation>().named('operation')();
  TextColumn get payloadJson => text().named('payload_json')();
  TextColumn get syncStatus => textEnum<SyncStatus>()
      .named('sync_status')
      .withDefault(const Constant('PENDING'))();
  IntColumn get retryCount =>
      integer().named('retry_count').withDefault(const Constant(0))();
  TextColumn get lastError => text().named('last_error').nullable()();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();
  IntColumn get updatedAtEpochMs => integer().named('updated_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {eventId};
}

// ============================================================================
// 15. device_sync_cursors
// ============================================================================
@DataClassName('DeviceSyncCursorRow')
class DeviceSyncCursors extends Table {
  @override
  String get tableName => 'device_sync_cursors';

  TextColumn get shopId => text().named('shop_id')();
  TextColumn get streamName => text().named('stream_name')();
  TextColumn get serverCursor => text().named('server_cursor')();
  IntColumn get updatedAtEpochMs => integer().named('updated_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {shopId, streamName};
}

// ============================================================================
// 16. cart_draft_items (v4: scoped by shop/cashier/device + price snapshot)
// ============================================================================
@DataClassName('CartDraftItemRow')
@TableIndex(
  name: 'index_cart_draft_items_product_id',
  columns: {#productId},
)
@TableIndex(
  name: 'idx_cart_draft_scope_order',
  columns: {#shopId, #cashierId, #deviceId, #addedOrder},
)
class CartDraftItems extends Table {
  @override
  String get tableName => 'cart_draft_items';

  TextColumn get shopId => text().named('shop_id')();
  TextColumn get cashierId =>
      text().named('cashier_id').withDefault(const Constant(''))();
  TextColumn get deviceId =>
      text().named('device_id').withDefault(const Constant(''))();
  TextColumn get productId => text()
      .named('product_id')
      .references(Products, #id, onDelete: KeyAction.cascade)();
  IntColumn get quantityMilli => integer().named('quantity_milli')();
  IntColumn get unitPriceCentsSnapshot => integer()
      .named('unit_price_cents_snapshot')
      .withDefault(const Constant(0))();
  IntColumn get addedOrder => integer().named('added_order')();
  IntColumn get updatedAtEpochMs => integer().named('updated_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey =>
      {shopId, cashierId, deviceId, productId};
}

// ============================================================================
// 17. checkout_sessions (v5: persistent checkout recovery token per scope)
// ============================================================================
@DataClassName('CheckoutSessionRow')
@TableIndex(
  name: 'idx_checkout_sessions_client_tx',
  columns: {#clientTransactionId},
  unique: true,
)
class CheckoutSessions extends Table {
  @override
  String get tableName => 'checkout_sessions';

  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get cashierId => text()
      .named('cashier_id')
      .references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get deviceId => text()
      .named('device_id')
      .references(Devices, #id, onDelete: KeyAction.cascade)();
  TextColumn get clientTransactionId => text().named('client_transaction_id')();
  IntColumn get createdAtEpochMs => integer().named('created_at_epoch_ms')();
  IntColumn get updatedAtEpochMs => integer().named('updated_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {shopId, cashierId, deviceId};
}

// ============================================================================
// 18. auth_sessions (v7: local device authentication session state & recovery)
// ============================================================================
@DataClassName('AuthSessionRow')
@TableIndex(
  name: 'idx_auth_sessions_shop_user',
  columns: {#shopId, #userId},
)
class AuthSessions extends Table {
  @override
  String get tableName => 'auth_sessions';

  TextColumn get deviceId => text()
      .named('device_id')
      .references(Devices, #id, onDelete: KeyAction.cascade)();
  TextColumn get shopId => text()
      .named('shop_id')
      .references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get userId => text()
      .named('user_id')
      .references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get sessionState =>
      textEnum<AuthSessionState>().named('session_state')();
  IntColumn get lastActivityEpochMs =>
      integer().named('last_activity_epoch_ms')();
  IntColumn get authenticatedAtEpochMs =>
      integer().named('authenticated_at_epoch_ms')();
  IntColumn get updatedAtEpochMs => integer().named('updated_at_epoch_ms')();

  @override
  Set<Column<Object>> get primaryKey => {deviceId};
}
