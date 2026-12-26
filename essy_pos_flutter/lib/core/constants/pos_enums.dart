/// Domain and SQLite wire-format enumerations for Essy POS.
///
/// Every enum preserves the exact `.name` string stored in SQLite by the
/// reference Kotlin Room v2 schema (`PosEnums.kt`) via Drift `textEnum<T>()`.
// ignore_for_file: constant_identifier_names
library;

enum UserRole {
  OWNER,
  MANAGER,
  CASHIER;

  static UserRole fromWire(String raw) => UserRole.values.byName(raw);
}

enum UnitType {
  PCS('pcs', false),
  PACK('pack', false),
  KG('kg', true),
  G('g', false),
  L('L', true),
  ML('mL', false);

  const UnitType(this.displayLabel, this.allowsDecimal);

  final String displayLabel;
  final bool allowsDecimal;

  static UnitType fromWire(String raw) => UnitType.values.byName(raw);
}

enum SaleStatus {
  COMPLETED,
  PARTIALLY_REFUNDED,
  REFUNDED;

  static SaleStatus fromWire(String raw) => SaleStatus.values.byName(raw);
}

enum PaymentMethod {
  CASH;

  static PaymentMethod fromWire(String raw) =>
      PaymentMethod.values.byName(raw);
}

enum StockMovementType {
  OPENING_STOCK,
  PURCHASE,
  PURCHASE_RECEIVED,
  SALE,
  CUSTOMER_RETURN,
  SALE_RETURN,
  DAMAGED,
  EXPIRED,
  MANUAL_ADJUSTMENT,
  MANUAL_ADJUSTMENT_IN,
  MANUAL_ADJUSTMENT_OUT;

  bool get isInflow => switch (this) {
        OPENING_STOCK ||
        PURCHASE ||
        PURCHASE_RECEIVED ||
        CUSTOMER_RETURN ||
        SALE_RETURN ||
        MANUAL_ADJUSTMENT_IN =>
          true,
        SALE || DAMAGED || EXPIRED || MANUAL_ADJUSTMENT_OUT => false,
        MANUAL_ADJUSTMENT => false,
      };

  static StockMovementType fromWire(String raw) =>
      StockMovementType.values.byName(raw);
}

enum SyncStatus {
  PENDING,
  SYNCING,
  SYNCED,
  FAILED,
  CONFLICT;

  static SyncStatus fromWire(String raw) => SyncStatus.values.byName(raw);
}

enum SyncEntityType {
  SHOP,
  PRODUCT,
  SALE,
  SALE_REFUND,
  STOCK_MOVEMENT;

  static SyncEntityType fromWire(String raw) =>
      SyncEntityType.values.byName(raw);
}

enum SyncOperation {
  CREATE,
  UPDATE,
  REVERSE;

  static SyncOperation fromWire(String raw) =>
      SyncOperation.values.byName(raw);
}

enum AuthSessionState {
  AUTHENTICATED,
  LOCKED,
  LOGGED_OUT;

  static AuthSessionState fromWire(String raw) =>
      AuthSessionState.values.byName(raw);
}
