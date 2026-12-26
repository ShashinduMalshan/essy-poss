package lk.essypos.app.data.local.dao

import androidx.compose.runtime.Immutable
import androidx.room.ColumnInfo
import androidx.room.Dao
import androidx.room.Embedded
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Relation
import androidx.room.Transaction
import androidx.room.Update
import kotlinx.coroutines.flow.Flow
import lk.essypos.app.data.local.entity.CartDraftItemEntity
import lk.essypos.app.data.local.entity.CategoryEntity
import lk.essypos.app.data.local.entity.DeviceEntity
import lk.essypos.app.data.local.entity.PaymentEntity
import lk.essypos.app.data.local.entity.ProductEntity
import lk.essypos.app.data.local.entity.SaleEntity
import lk.essypos.app.data.local.entity.SaleItemEntity
import lk.essypos.app.data.local.entity.SaleRefundEntity
import lk.essypos.app.data.local.entity.SaleRefundItemEntity
import lk.essypos.app.data.local.entity.ShopEntity
import lk.essypos.app.data.local.entity.ShopMemberEntity
import lk.essypos.app.data.local.entity.StockMovementEntity
import lk.essypos.app.data.local.entity.SyncEventEntity
import lk.essypos.app.data.local.entity.UserEntity
import lk.essypos.app.domain.model.SyncStatus
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.domain.model.UserRole

data class ActiveMemberProjection(
    @ColumnInfo(name = "user_id") val userId: String,
    @ColumnInfo(name = "full_name") val fullName: String,
    @ColumnInfo(name = "role") val role: UserRole,
    @ColumnInfo(name = "pin_hash") val pinHash: String
)

data class CartDraftWithProductProjection(
    @ColumnInfo(name = "product_id") val productId: String,
    @ColumnInfo(name = "name") val name: String,
    @ColumnInfo(name = "selling_price_cents") val sellingPriceCents: Long,
    @ColumnInfo(name = "current_stock_milli") val currentStockMilli: Long,
    @ColumnInfo(name = "unit_type") val unitType: UnitType,
    @ColumnInfo(name = "quantity_milli") val quantityMilli: Long,
    @ColumnInfo(name = "added_order") val addedOrder: Long
)

@Immutable
data class SaleWithDetailsRelation(
    @Embedded val sale: SaleEntity,
    @Relation(
        parentColumn = "id",
        entityColumn = "sale_id"
    )
    val items: List<SaleItemEntity>,
    @Relation(
        parentColumn = "id",
        entityColumn = "original_sale_id"
    )
    val refunds: List<SaleRefundEntity> = emptyList()
)

@Immutable
data class DailySummaryProjection(
    @ColumnInfo(name = "transaction_count") val transactionCount: Int,
    @ColumnInfo(name = "gross_revenue_cents") val grossRevenueCents: Long,
    @ColumnInfo(name = "total_discount_cents") val totalDiscountCents: Long,
    @ColumnInfo(name = "total_refunded_cents") val totalRefundedCents: Long = 0L,
    @ColumnInfo(name = "total_cash_received_cents") val totalCashReceivedCents: Long
) {
    val netRevenueCents: Long
        get() = (grossRevenueCents - totalRefundedCents).coerceAtLeast(0L)
}

data class RefundedItemQuantityProjection(
    @ColumnInfo(name = "original_sale_item_id") val originalSaleItemId: String,
    @ColumnInfo(name = "total_refunded_milli") val totalRefundedMilli: Long,
    @ColumnInfo(name = "total_refunded_cents") val totalRefundedCents: Long
)

@Immutable
data class StockMovementWithProductProjection(
    @ColumnInfo(name = "id") val id: String,
    @ColumnInfo(name = "product_name") val productName: String,
    @ColumnInfo(name = "unit_type") val unitType: UnitType,
    @ColumnInfo(name = "movement_type") val movementType: lk.essypos.app.domain.model.StockMovementType,
    @ColumnInfo(name = "quantity_delta_milli") val quantityDeltaMilli: Long,
    @ColumnInfo(name = "balance_after_milli") val balanceAfterMilli: Long,
    @ColumnInfo(name = "created_at_epoch_ms") val createdAtEpochMs: Long,
    @ColumnInfo(name = "note") val note: String?
)

@Dao
interface ShopDao {
    @Query("SELECT * FROM shops LIMIT 1")
    suspend fun getPrimaryShop(): ShopEntity?

    @Query("SELECT * FROM shops LIMIT 1")
    fun observePrimaryShop(): Flow<ShopEntity?>

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertShop(shop: ShopEntity)

    @Query("UPDATE shops SET next_sale_sequence = next_sale_sequence + 1, updated_at_epoch_ms = :nowEpochMs WHERE id = :shopId")
    suspend fun incrementSaleSequence(shopId: String, nowEpochMs: Long)

    @Query("SELECT * FROM devices WHERE shop_id = :shopId LIMIT 1")
    suspend fun getPrimaryDevice(shopId: String): DeviceEntity?

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertDevice(device: DeviceEntity)
}

@Dao
interface UserDao {
    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertUser(user: UserEntity)

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertShopMember(member: ShopMemberEntity)

    @Query(
        """
        SELECT u.id AS user_id, u.full_name AS full_name, sm.role AS role, u.pin_hash AS pin_hash
        FROM shop_members sm
        INNER JOIN users u ON u.id = sm.user_id
        WHERE sm.shop_id = :shopId AND sm.is_active = 1 AND u.is_active = 1
        ORDER BY CASE sm.role WHEN 'OWNER' THEN 0 WHEN 'MANAGER' THEN 1 ELSE 2 END, u.full_name ASC
        """
    )
    fun observeActiveShopMembers(shopId: String): Flow<List<ActiveMemberProjection>>

    @Query(
        """
        SELECT u.id AS user_id, u.full_name AS full_name, sm.role AS role, u.pin_hash AS pin_hash
        FROM shop_members sm
        INNER JOIN users u ON u.id = sm.user_id
        WHERE sm.shop_id = :shopId AND sm.is_active = 1 AND u.is_active = 1
        ORDER BY CASE sm.role WHEN 'OWNER' THEN 0 WHEN 'MANAGER' THEN 1 ELSE 2 END, u.full_name ASC
        """
    )
    suspend fun getActiveShopMembers(shopId: String): List<ActiveMemberProjection>
}

@Dao
interface ProductDao {
    @Query("SELECT * FROM categories WHERE shop_id = :shopId AND is_active = 1 ORDER BY sort_order ASC, name ASC")
    fun observeCategories(shopId: String): Flow<List<CategoryEntity>>

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertCategories(categories: List<CategoryEntity>)

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertCategory(category: CategoryEntity)

    /**
     * Fast B-Tree index path when search box is empty (90% of rush-hour billing taps):
     * Uses idx_products_shop_frequent or idx_products_shop_category directly with zero OR-branch overhead.
     */
    @Query(
        """
        SELECT * FROM products
        WHERE shop_id = :shopId
          AND is_active = 1
          AND (:categoryId IS NULL OR category_id = :categoryId)
        ORDER BY
          CASE WHEN :preferFrequent = 1 THEN sales_count ELSE 0 END DESC,
          CASE WHEN :preferFrequent = 1 THEN COALESCE(last_sold_at_epoch_ms, 0) ELSE 0 END DESC,
          name_search_key ASC
        LIMIT :limit
        """
    )
    fun observeProductsFiltered(
        shopId: String,
        categoryId: String?,
        preferFrequent: Int,
        limit: Int = 80
    ): Flow<List<ProductEntity>>

    /**
     * Pure B-Tree index lookup on idx_products_shop_barcode (shop_id, barcode) for numeric barcode queries:
     * O(log N) lookup even across 10,000+ products with zero substring scan.
     */
    @Query(
        """
        SELECT * FROM products
        WHERE shop_id = :shopId
          AND is_active = 1
          AND (:categoryId IS NULL OR category_id = :categoryId)
          AND barcode >= :barcodeLowerBound AND barcode < :barcodeUpperBound
        ORDER BY
          CASE WHEN barcode = :rawQuery THEN 0 ELSE 1 END ASC,
          barcode ASC
        LIMIT :limit
        """
    )
    fun observeProductsByBarcodePrefix(
        shopId: String,
        categoryId: String?,
        rawQuery: String,
        barcodeLowerBound: String,
        barcodeUpperBound: String,
        limit: Int = 80
    ): Flow<List<ProductEntity>>

    /**
     * Bounded name search query for rush-hour text search on 2 GB RAM devices.
     */
    @Query(
        """
        SELECT * FROM products
        WHERE shop_id = :shopId
          AND is_active = 1
          AND (:categoryId IS NULL OR category_id = :categoryId)
          AND name_search_key LIKE :substringPattern
        ORDER BY
          CASE WHEN name_search_key LIKE :prefixPattern THEN 0 ELSE 1 END ASC,
          CASE WHEN :preferFrequent = 1 THEN sales_count ELSE 0 END DESC,
          name_search_key ASC
        LIMIT :limit
        """
    )
    fun observeProductsByNameSearch(
        shopId: String,
        categoryId: String?,
        prefixPattern: String,
        substringPattern: String,
        preferFrequent: Int,
        limit: Int = 80
    ): Flow<List<ProductEntity>>

    @Query("SELECT * FROM products WHERE shop_id = :shopId AND is_active = 1 AND barcode = :barcode LIMIT 1")
    suspend fun findByExactBarcode(shopId: String, barcode: String): ProductEntity?

    @Query("SELECT * FROM products WHERE id IN (:productIds)")
    suspend fun getProductsByIds(productIds: List<String>): List<ProductEntity>

    @Query("SELECT * FROM products WHERE id = :productId LIMIT 1")
    suspend fun getProductById(productId: String): ProductEntity?

    @Query(
        """
        SELECT COUNT(*) FROM products
        WHERE shop_id = :shopId AND barcode = :barcode AND (:excludeId IS NULL OR id != :excludeId)
        """
    )
    suspend fun countByBarcode(shopId: String, barcode: String, excludeId: String? = null): Int

    @Query(
        """
        SELECT * FROM products
        WHERE shop_id = :shopId AND is_active = 1 AND current_stock_milli <= min_stock_milli
        ORDER BY current_stock_milli ASC
        LIMIT :limit
        """
    )
    fun observeLowStockProducts(shopId: String, limit: Int = 50): Flow<List<ProductEntity>>

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertProduct(product: ProductEntity)

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertProducts(products: List<ProductEntity>)

    @Update
    suspend fun updateProduct(product: ProductEntity)

    @Query(
        """
        UPDATE products
        SET current_stock_milli = current_stock_milli + :deltaMilli,
            sales_count = sales_count + :salesCountIncrement,
            last_sold_at_epoch_ms = COALESCE(:soldAtEpochMs, last_sold_at_epoch_ms),
            updated_at_epoch_ms = :updatedAtEpochMs
        WHERE id = :productId
        """
    )
    suspend fun applyStockAndSaleStatsDelta(
        productId: String,
        deltaMilli: Long,
        salesCountIncrement: Long,
        soldAtEpochMs: Long?,
        updatedAtEpochMs: Long
    )

    @Query("SELECT COUNT(*) FROM sale_items WHERE product_id = :productId")
    suspend fun countHistoricalSaleReferences(productId: String): Int

    @Query("UPDATE products SET is_active = :isActive, updated_at_epoch_ms = :nowEpochMs WHERE id = :productId")
    suspend fun setProductActiveStatus(productId: String, isActive: Boolean, nowEpochMs: Long)

    @Query("UPDATE products SET is_active = 0, updated_at_epoch_ms = :nowEpochMs WHERE id = :productId")
    suspend fun deactivateProduct(productId: String, nowEpochMs: Long)

    @Query(
        """
        SELECT * FROM products
        WHERE shop_id = :shopId
          AND (:includeInactive = 1 OR is_active = 1)
          AND (
                :searchQuery = ''
                OR barcode = :rawQuery
                OR name_search_key LIKE :substringPattern
              )
        ORDER BY is_active DESC, name_search_key ASC
        LIMIT :limit
        """
    )
    fun observeProductsForManagement(
        shopId: String,
        includeInactive: Int,
        rawQuery: String,
        searchQuery: String,
        substringPattern: String,
        limit: Int = 250
    ): Flow<List<ProductEntity>>
}

@Dao
interface CartDraftDao {
    @Query(
        """
        SELECT c.product_id AS product_id,
               p.name AS name,
               p.selling_price_cents AS selling_price_cents,
               p.current_stock_milli AS current_stock_milli,
               p.unit_type AS unit_type,
               c.quantity_milli AS quantity_milli,
               c.added_order AS added_order
        FROM cart_draft_items c
        INNER JOIN products p ON p.id = c.product_id
        WHERE c.shop_id = :shopId AND p.is_active = 1
        ORDER BY c.added_order ASC
        """
    )
    fun observeCartDraft(shopId: String): Flow<List<CartDraftWithProductProjection>>

    @Query("SELECT * FROM cart_draft_items WHERE shop_id = :shopId AND product_id = :productId LIMIT 1")
    suspend fun getDraftItem(shopId: String, productId: String): CartDraftItemEntity?

    @Query("SELECT COALESCE(MAX(added_order), 0) FROM cart_draft_items WHERE shop_id = :shopId")
    suspend fun getMaxOrder(shopId: String): Long

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertDraftItem(item: CartDraftItemEntity)

    @Query("DELETE FROM cart_draft_items WHERE shop_id = :shopId AND product_id = :productId")
    suspend fun deleteDraftItem(shopId: String, productId: String)

    @Query("DELETE FROM cart_draft_items WHERE shop_id = :shopId")
    suspend fun clearDraft(shopId: String)
}

@Dao
interface SaleDao {
    @Query("SELECT * FROM sales WHERE client_transaction_id = :clientTransactionId LIMIT 1")
    suspend fun findByClientTransactionId(clientTransactionId: String): SaleEntity?

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertSale(sale: SaleEntity)

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertSaleItems(items: List<SaleItemEntity>)

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertPayment(payment: PaymentEntity)

    @Transaction
    @Query(
        """
        SELECT * FROM sales
        WHERE shop_id = :shopId
          AND (:saleQuery = '' OR sale_number LIKE :salePattern)
        ORDER BY created_at_epoch_ms DESC
        LIMIT :limit
        """
    )
    fun observeRecentSalesWithItems(
        shopId: String,
        saleQuery: String = "",
        salePattern: String = "%",
        limit: Int = 50
    ): Flow<List<SaleWithDetailsRelation>>

    @Transaction
    @Query("SELECT * FROM sales WHERE id = :saleId LIMIT 1")
    suspend fun getSaleWithItemsById(saleId: String): SaleWithDetailsRelation?

    @Query("UPDATE sales SET status = :status WHERE id = :saleId")
    suspend fun updateSaleStatus(saleId: String, status: lk.essypos.app.domain.model.SaleStatus)

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertSaleRefund(refund: SaleRefundEntity)

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertSaleRefundItems(items: List<SaleRefundItemEntity>)

    @Query(
        """
        SELECT sri.original_sale_item_id AS original_sale_item_id,
               COALESCE(SUM(sri.quantity_refunded_milli), 0) AS total_refunded_milli,
               COALESCE(SUM(sri.refund_amount_cents), 0) AS total_refunded_cents
        FROM sale_refund_items sri
        INNER JOIN sale_refunds sr ON sr.id = sri.refund_id
        WHERE sr.original_sale_id = :originalSaleId
        GROUP BY sri.original_sale_item_id
        """
    )
    suspend fun getRefundedTotalsBySaleItem(originalSaleId: String): List<RefundedItemQuantityProjection>

    @Query(
        """
        SELECT COUNT(*) AS transaction_count,
               COALESCE(SUM(total_cents), 0) AS gross_revenue_cents,
               COALESCE(SUM(discount_cents), 0) AS total_discount_cents,
               COALESCE(
                   (SELECT SUM(sr.total_refund_cents)
                    FROM sale_refunds sr
                    WHERE sr.shop_id = :shopId AND sr.created_at_epoch_ms >= :sinceEpochMs),
                   0
               ) AS total_refunded_cents,
               COALESCE(SUM(total_cents), 0) - COALESCE(
                   (SELECT SUM(sr2.total_refund_cents)
                    FROM sale_refunds sr2
                    WHERE sr2.shop_id = :shopId AND sr2.created_at_epoch_ms >= :sinceEpochMs),
                   0
               ) AS total_cash_received_cents
        FROM sales
        WHERE shop_id = :shopId
          AND created_at_epoch_ms >= :sinceEpochMs
        """
    )
    fun observeDailySummary(shopId: String, sinceEpochMs: Long): Flow<DailySummaryProjection>
}

@Dao
interface StockMovementDao {
    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertMovement(movement: StockMovementEntity)

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertMovements(movements: List<StockMovementEntity>)

    @Query(
        """
        SELECT sm.id AS id,
               p.name AS product_name,
               p.unit_type AS unit_type,
               sm.movement_type AS movement_type,
               sm.quantity_delta_milli AS quantity_delta_milli,
               sm.balance_after_milli AS balance_after_milli,
               sm.created_at_epoch_ms AS created_at_epoch_ms,
               sm.note AS note
        FROM stock_movements sm
        INNER JOIN products p ON p.id = sm.product_id
        WHERE sm.shop_id = :shopId
        ORDER BY sm.created_at_epoch_ms DESC
        LIMIT :limit
        """
    )
    fun observeRecentMovements(shopId: String, limit: Int = 60): Flow<List<StockMovementWithProductProjection>>

    @Query("SELECT COALESCE(SUM(quantity_delta_milli), 0) FROM stock_movements WHERE product_id = :productId")
    suspend fun calculateLedgerBalanceMilli(productId: String): Long
}

@Dao
interface SyncEventDao {
    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insertSyncEvent(event: SyncEventEntity)

    @Query("SELECT COUNT(*) FROM sync_events WHERE shop_id = :shopId AND sync_status != :syncedStatus")
    fun observePendingCount(shopId: String, syncedStatus: SyncStatus = SyncStatus.SYNCED): Flow<Int>

    @Query("SELECT * FROM sync_events WHERE sync_status IN ('PENDING', 'FAILED') ORDER BY created_at_epoch_ms ASC LIMIT :limit")
    suspend fun getPendingOutboxBatch(limit: Int = 50): List<SyncEventEntity>
}
