package lk.essypos.app.data.local.entity

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey
import lk.essypos.app.domain.model.PaymentMethod
import lk.essypos.app.domain.model.SaleStatus
import lk.essypos.app.domain.model.StockMovementType
import lk.essypos.app.domain.model.SyncEntityType
import lk.essypos.app.domain.model.SyncOperation
import lk.essypos.app.domain.model.SyncStatus
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.domain.model.UserRole

@Entity(tableName = "shops")
data class ShopEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "name") val name: String,
    @ColumnInfo(name = "address") val address: String?,
    @ColumnInfo(name = "phone") val phone: String?,
    @ColumnInfo(name = "currency_code") val currencyCode: String = "LKR",
    @ColumnInfo(name = "timezone_id") val timezoneId: String = "Asia/Colombo",
    @ColumnInfo(name = "next_sale_sequence") val nextSaleSequence: Long = 1L,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long,
    @ColumnInfo(name = "updated_at_epoch_ms") val updatedAtEpochMs: Long
)

@Entity(
    tableName = "users",
    indices = [Index(value = ["phone_or_username"], unique = true)]
)
data class UserEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "full_name") val fullName: String,
    @ColumnInfo(name = "phone_or_username") val phoneOrUsername: String,
    @ColumnInfo(name = "pin_hash") val pinHash: String,
    @ColumnInfo(name = "password_hash") val passwordHash: String?,
    @ColumnInfo(name = "is_active") val isActive: Boolean = true,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long
)

@Entity(
    tableName = "shop_members",
    foreignKeys = [
        ForeignKey(
            entity = ShopEntity::class,
            parentColumns = ["id"],
            childColumns = ["shop_id"],
            onDelete = ForeignKey.CASCADE
        ),
        ForeignKey(
            entity = UserEntity::class,
            parentColumns = ["id"],
            childColumns = ["user_id"],
            onDelete = ForeignKey.RESTRICT
        )
    ],
    indices = [
        Index(value = ["shop_id", "user_id"], unique = true),
        Index(value = ["user_id"]),
        Index(value = ["shop_id", "role"])
    ]
)
data class ShopMemberEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "user_id") val userId: String,
    @ColumnInfo(name = "role") val role: UserRole,
    @ColumnInfo(name = "is_active") val isActive: Boolean = true,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long
)

@Entity(
    tableName = "devices",
    foreignKeys = [
        ForeignKey(
            entity = ShopEntity::class,
            parentColumns = ["id"],
            childColumns = ["shop_id"],
            onDelete = ForeignKey.CASCADE
        )
    ],
    indices = [Index(value = ["shop_id"])]
)
data class DeviceEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "device_name") val deviceName: String,
    @ColumnInfo(name = "device_code") val deviceCode: String,
    @ColumnInfo(name = "last_synced_at_epoch_ms") val lastSyncedAtEpochMs: Long?,
    @ColumnInfo(name = "registered_at_epoch_ms") val registeredAtEpochMs: Long
)

@Entity(
    tableName = "categories",
    foreignKeys = [
        ForeignKey(
            entity = ShopEntity::class,
            parentColumns = ["id"],
            childColumns = ["shop_id"],
            onDelete = ForeignKey.CASCADE
        )
    ],
    indices = [
        Index(value = ["shop_id", "name"], unique = true),
        Index(value = ["shop_id", "is_active", "sort_order"])
    ]
)
data class CategoryEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "name") val name: String,
    @ColumnInfo(name = "sort_order") val sortOrder: Int = 0,
    @ColumnInfo(name = "is_active") val isActive: Boolean = true,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long,
    @ColumnInfo(name = "updated_at_epoch_ms") val updatedAtEpochMs: Long
)

@Entity(
    tableName = "products",
    foreignKeys = [
        ForeignKey(
            entity = ShopEntity::class,
            parentColumns = ["id"],
            childColumns = ["shop_id"],
            onDelete = ForeignKey.CASCADE
        ),
        ForeignKey(
            entity = CategoryEntity::class,
            parentColumns = ["id"],
            childColumns = ["category_id"],
            onDelete = ForeignKey.SET_NULL
        )
    ],
    indices = [
        Index(name = "idx_products_shop_active_name", value = ["shop_id", "is_active", "name_search_key"]),
        Index(name = "idx_products_shop_barcode", value = ["shop_id", "barcode"], unique = true),
        Index(name = "idx_products_shop_category", value = ["shop_id", "is_active", "category_id"]),
        Index(name = "idx_products_shop_frequent", value = ["shop_id", "is_active", "sales_count", "last_sold_at_epoch_ms"]),
        Index(value = ["category_id"])
    ]
)
data class ProductEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "category_id") val categoryId: String?,
    @ColumnInfo(name = "name") val name: String,
    @ColumnInfo(name = "name_search_key") val nameSearchKey: String,
    @ColumnInfo(name = "barcode") val barcode: String?,
    @ColumnInfo(name = "selling_price_cents") val sellingPriceCents: Long,
    @ColumnInfo(name = "cost_price_cents") val costPriceCents: Long?,
    @ColumnInfo(name = "current_stock_milli") val currentStockMilli: Long,
    @ColumnInfo(name = "min_stock_milli") val minStockMilli: Long,
    @ColumnInfo(name = "unit_type") val unitType: UnitType = UnitType.PCS,
    @ColumnInfo(name = "sales_count") val salesCount: Long = 0L,
    @ColumnInfo(name = "last_sold_at_epoch_ms") val lastSoldAtEpochMs: Long? = null,
    @ColumnInfo(name = "is_active") val isActive: Boolean = true,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long,
    @ColumnInfo(name = "updated_at_epoch_ms") val updatedAtEpochMs: Long
)

@Entity(
    tableName = "customers",
    foreignKeys = [
        ForeignKey(
            entity = ShopEntity::class,
            parentColumns = ["id"],
            childColumns = ["shop_id"],
            onDelete = ForeignKey.CASCADE
        )
    ],
    indices = [
        Index(value = ["shop_id", "name"]),
        Index(value = ["shop_id", "phone"])
    ]
)
data class CustomerEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "name") val name: String,
    @ColumnInfo(name = "phone") val phone: String?,
    @ColumnInfo(name = "notes") val notes: String?,
    @ColumnInfo(name = "is_active") val isActive: Boolean = true,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long,
    @ColumnInfo(name = "updated_at_epoch_ms") val updatedAtEpochMs: Long
)

@Entity(
    tableName = "sales",
    foreignKeys = [
        ForeignKey(
            entity = ShopEntity::class,
            parentColumns = ["id"],
            childColumns = ["shop_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = DeviceEntity::class,
            parentColumns = ["id"],
            childColumns = ["device_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = UserEntity::class,
            parentColumns = ["id"],
            childColumns = ["cashier_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = CustomerEntity::class,
            parentColumns = ["id"],
            childColumns = ["customer_id"],
            onDelete = ForeignKey.SET_NULL
        )
    ],
    indices = [
        Index(name = "idx_sales_client_tx", value = ["client_transaction_id"], unique = true),
        Index(name = "idx_sales_shop_date", value = ["shop_id", "created_at_epoch_ms"]),
        Index(name = "idx_sales_shop_cashier", value = ["shop_id", "cashier_id", "created_at_epoch_ms"]),
        Index(name = "idx_sales_sync_status", value = ["sync_status", "created_at_epoch_ms"]),
        Index(value = ["device_id"]),
        Index(value = ["cashier_id"]),
        Index(value = ["customer_id"])
    ]
)
data class SaleEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "device_id") val deviceId: String,
    @ColumnInfo(name = "cashier_id") val cashierId: String,
    @ColumnInfo(name = "customer_id") val customerId: String?,
    @ColumnInfo(name = "sale_number") val saleNumber: String,
    @ColumnInfo(name = "client_transaction_id") val clientTransactionId: String,
    @ColumnInfo(name = "status") val status: SaleStatus = SaleStatus.COMPLETED,
    @ColumnInfo(name = "subtotal_cents") val subtotalCents: Long,
    @ColumnInfo(name = "discount_cents") val discountCents: Long,
    @ColumnInfo(name = "total_cents") val totalCents: Long,
    @ColumnInfo(name = "amount_paid_cents") val amountPaidCents: Long,
    @ColumnInfo(name = "change_given_cents") val changeGivenCents: Long,
    @ColumnInfo(name = "payment_method") val paymentMethod: PaymentMethod = PaymentMethod.CASH,
    @ColumnInfo(name = "sync_status") val syncStatus: SyncStatus = SyncStatus.PENDING,
    @ColumnInfo(name = "reversal_of_sale_id") val reversalOfSaleId: String? = null,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long
)

@Entity(
    tableName = "sale_items",
    foreignKeys = [
        ForeignKey(
            entity = SaleEntity::class,
            parentColumns = ["id"],
            childColumns = ["sale_id"],
            onDelete = ForeignKey.CASCADE
        ),
        ForeignKey(
            entity = ProductEntity::class,
            parentColumns = ["id"],
            childColumns = ["product_id"],
            onDelete = ForeignKey.RESTRICT
        )
    ],
    indices = [
        Index(value = ["sale_id"]),
        Index(value = ["product_id"])
    ]
)
data class SaleItemEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "sale_id") val saleId: String,
    @ColumnInfo(name = "product_id") val productId: String,
    @ColumnInfo(name = "product_name_snapshot") val productNameSnapshot: String,
    @ColumnInfo(name = "unit_type_snapshot") val unitTypeSnapshot: UnitType,
    @ColumnInfo(name = "unit_price_cents_snapshot") val unitPriceCentsSnapshot: Long,
    @ColumnInfo(name = "unit_cost_cents_snapshot") val unitCostCentsSnapshot: Long?,
    @ColumnInfo(name = "quantity_milli") val quantityMilli: Long,
    @ColumnInfo(name = "line_discount_cents") val lineDiscountCents: Long = 0L,
    @ColumnInfo(name = "line_total_cents") val lineTotalCents: Long
)

@Entity(
    tableName = "sale_refunds",
    foreignKeys = [
        ForeignKey(
            entity = SaleEntity::class,
            parentColumns = ["id"],
            childColumns = ["original_sale_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = ShopEntity::class,
            parentColumns = ["id"],
            childColumns = ["shop_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = DeviceEntity::class,
            parentColumns = ["id"],
            childColumns = ["device_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = UserEntity::class,
            parentColumns = ["id"],
            childColumns = ["cashier_id"],
            onDelete = ForeignKey.RESTRICT
        )
    ],
    indices = [
        Index(value = ["original_sale_id"]),
        Index(value = ["shop_id", "created_at_epoch_ms"]),
        Index(value = ["device_id"]),
        Index(value = ["cashier_id"])
    ]
)
data class SaleRefundEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "original_sale_id") val originalSaleId: String,
    @ColumnInfo(name = "device_id") val deviceId: String,
    @ColumnInfo(name = "cashier_id") val cashierId: String,
    @ColumnInfo(name = "refund_number") val refundNumber: String,
    @ColumnInfo(name = "reason") val reason: String,
    @ColumnInfo(name = "total_refund_cents") val totalRefundCents: Long,
    @ColumnInfo(name = "return_to_stock") val returnToStock: Boolean = true,
    @ColumnInfo(name = "sync_status") val syncStatus: SyncStatus = SyncStatus.PENDING,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long
)

@Entity(
    tableName = "sale_refund_items",
    foreignKeys = [
        ForeignKey(
            entity = SaleRefundEntity::class,
            parentColumns = ["id"],
            childColumns = ["refund_id"],
            onDelete = ForeignKey.CASCADE
        ),
        ForeignKey(
            entity = SaleItemEntity::class,
            parentColumns = ["id"],
            childColumns = ["original_sale_item_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = ProductEntity::class,
            parentColumns = ["id"],
            childColumns = ["product_id"],
            onDelete = ForeignKey.RESTRICT
        )
    ],
    indices = [
        Index(value = ["refund_id"]),
        Index(value = ["original_sale_item_id"]),
        Index(value = ["product_id"])
    ]
)
data class SaleRefundItemEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "refund_id") val refundId: String,
    @ColumnInfo(name = "original_sale_item_id") val originalSaleItemId: String,
    @ColumnInfo(name = "product_id") val productId: String,
    @ColumnInfo(name = "quantity_refunded_milli") val quantityRefundedMilli: Long,
    @ColumnInfo(name = "refund_amount_cents") val refundAmountCents: Long
)

@Entity(
    tableName = "payments",
    foreignKeys = [
        ForeignKey(
            entity = SaleEntity::class,
            parentColumns = ["id"],
            childColumns = ["sale_id"],
            onDelete = ForeignKey.CASCADE
        ),
        ForeignKey(
            entity = ShopEntity::class,
            parentColumns = ["id"],
            childColumns = ["shop_id"],
            onDelete = ForeignKey.RESTRICT
        )
    ],
    indices = [
        Index(value = ["sale_id"]),
        Index(value = ["shop_id", "created_at_epoch_ms"])
    ]
)
data class PaymentEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "sale_id") val saleId: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "method") val method: PaymentMethod = PaymentMethod.CASH,
    @ColumnInfo(name = "amount_tendered_cents") val amountTenderedCents: Long,
    @ColumnInfo(name = "change_given_cents") val changeGivenCents: Long,
    @ColumnInfo(name = "net_amount_cents") val netAmountCents: Long,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long
)

@Entity(
    tableName = "stock_movements",
    foreignKeys = [
        ForeignKey(
            entity = ShopEntity::class,
            parentColumns = ["id"],
            childColumns = ["shop_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = ProductEntity::class,
            parentColumns = ["id"],
            childColumns = ["product_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = DeviceEntity::class,
            parentColumns = ["id"],
            childColumns = ["device_id"],
            onDelete = ForeignKey.RESTRICT
        ),
        ForeignKey(
            entity = UserEntity::class,
            parentColumns = ["id"],
            childColumns = ["user_id"],
            onDelete = ForeignKey.RESTRICT
        )
    ],
    indices = [
        Index(value = ["shop_id", "product_id", "created_at_epoch_ms"]),
        Index(value = ["product_id"]),
        Index(value = ["device_id"]),
        Index(value = ["user_id"]),
        Index(value = ["reference_id"]),
        Index(value = ["sync_status"])
    ]
)
data class StockMovementEntity(
    @PrimaryKey
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "product_id") val productId: String,
    @ColumnInfo(name = "device_id") val deviceId: String,
    @ColumnInfo(name = "user_id") val userId: String,
    @ColumnInfo(name = "movement_type") val movementType: StockMovementType,
    @ColumnInfo(name = "quantity_delta_milli") val quantityDeltaMilli: Long,
    @ColumnInfo(name = "balance_after_milli") val balanceAfterMilli: Long,
    @ColumnInfo(name = "reference_id") val referenceId: String?,
    @ColumnInfo(name = "note") val note: String?,
    @ColumnInfo(name = "sync_status") val syncStatus: SyncStatus = SyncStatus.PENDING,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long
)

@Entity(
    tableName = "sync_events",
    indices = [
        Index(name = "idx_sync_events_status_created", value = ["sync_status", "created_at_epoch_ms"]),
        Index(value = ["shop_id"])
    ]
)
data class SyncEventEntity(
    @PrimaryKey
    @ColumnInfo(name = "event_id") val eventId: String,
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "device_id") val deviceId: String,
    @ColumnInfo(name = "entity_type") val entityType: SyncEntityType,
    @ColumnInfo(name = "entity_id") val entityId: String,
    @ColumnInfo(name = "operation") val operation: SyncOperation,
    @ColumnInfo(name = "payload_json") val payloadJson: String,
    @ColumnInfo(name = "sync_status") val syncStatus: SyncStatus = SyncStatus.PENDING,
    @ColumnInfo(name = "retry_count") val retryCount: Int = 0,
    @ColumnInfo(name = "last_error") val lastError: String? = null,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long,
    @ColumnInfo(name = "updated_at_epoch_ms") val updatedAtEpochMs: Long
)

@Entity(
    tableName = "device_sync_cursors",
    primaryKeys = ["shop_id", "stream_name"]
)
data class DeviceSyncCursorEntity(
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "stream_name") val streamName: String,
    @ColumnInfo(name = "server_cursor") val serverCursor: String,
    @ColumnInfo(name = "updated_at_epoch_ms") val updatedAtEpochMs: Long
)

@Entity(
    tableName = "cart_draft_items",
    primaryKeys = ["shop_id", "product_id"],
    foreignKeys = [
        ForeignKey(
            entity = ProductEntity::class,
            parentColumns = ["id"],
            childColumns = ["product_id"],
            onDelete = ForeignKey.CASCADE
        )
    ],
    indices = [Index(value = ["product_id"])]
)
data class CartDraftItemEntity(
    @ColumnInfo(name = "shop_id") val shopId: String,
    @ColumnInfo(name = "product_id") val productId: String,
    @ColumnInfo(name = "quantity_milli") val quantityMilli: Long,
    @ColumnInfo(name = "added_order") val addedOrder: Long,
    @ColumnInfo(name = "updated_at_epoch_ms") val updatedAtEpochMs: Long
)
