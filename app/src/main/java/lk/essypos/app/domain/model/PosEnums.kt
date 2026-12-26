package lk.essypos.app.domain.model

enum class UserRole {
    OWNER,
    MANAGER,
    CASHIER
}

enum class UnitType(val displayLabel: String, val allowsDecimal: Boolean) {
    PCS("pcs", false),
    PACK("pack", false),
    KG("kg", true),
    G("g", false),
    L("L", true),
    ML("mL", false)
}

enum class SaleStatus {
    COMPLETED,
    PARTIALLY_REFUNDED,
    REFUNDED
}

enum class PaymentMethod {
    CASH
}

enum class StockMovementType {
    OPENING_STOCK,
    PURCHASE,
    SALE,
    CUSTOMER_RETURN,
    DAMAGED,
    MANUAL_ADJUSTMENT
}

enum class SyncStatus {
    PENDING,
    SYNCING,
    SYNCED,
    FAILED,
    CONFLICT
}

enum class SyncEntityType {
    SHOP,
    PRODUCT,
    SALE,
    SALE_REFUND,
    STOCK_MOVEMENT
}

enum class SyncOperation {
    CREATE,
    UPDATE,
    REVERSE
}
