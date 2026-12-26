package lk.essypos.app.domain.repository

import kotlinx.coroutines.flow.Flow
import lk.essypos.app.data.local.dao.DailySummaryProjection
import lk.essypos.app.data.local.dao.SaleWithDetailsRelation
import lk.essypos.app.data.local.dao.StockMovementWithProductProjection
import lk.essypos.app.domain.model.ActiveCashier
import lk.essypos.app.domain.model.CartLineItem
import lk.essypos.app.domain.model.CategorySummary
import lk.essypos.app.domain.model.CompletedRefundSummary
import lk.essypos.app.domain.model.CompletedSaleReceipt
import lk.essypos.app.domain.model.PosResult
import lk.essypos.app.domain.model.ProductItem
import lk.essypos.app.domain.model.RefundLineRequest
import lk.essypos.app.domain.model.RefundableSaleItemInfo
import lk.essypos.app.domain.model.ShopContext
import lk.essypos.app.domain.model.StockMovementType
import lk.essypos.app.domain.model.UnitType

interface PosRepository {
    suspend fun getOrInitShopContext(): ShopContext
    fun observeShopCashiers(): Flow<List<ActiveCashier>>
    val activeCashier: Flow<ActiveCashier?>
    suspend fun switchCashierWithPin(userId: String, pin: CharArray): PosResult<ActiveCashier>

    fun observeCategories(): Flow<List<CategorySummary>>
    fun observeProductsForBilling(
        categoryId: String?,
        rawQuery: String,
        preferFrequent: Boolean
    ): Flow<List<ProductItem>>

    fun observeProductsForManagement(
        includeInactive: Boolean = true,
        rawQuery: String = ""
    ): Flow<List<ProductItem>>

    suspend fun findProductByBarcode(barcode: String): ProductItem?
    fun observeLowStockProducts(): Flow<List<ProductItem>>

    suspend fun addNewProduct(
        name: String,
        barcode: String?,
        categoryId: String?,
        sellingPriceCents: Long,
        costPriceCents: Long?,
        openingStockMilli: Long,
        minStockMilli: Long,
        unitType: UnitType
    ): PosResult<ProductItem>

    suspend fun updateExistingProduct(
        productId: String,
        name: String,
        barcode: String?,
        categoryId: String?,
        sellingPriceCents: Long,
        costPriceCents: Long?,
        minStockMilli: Long,
        unitType: UnitType
    ): PosResult<ProductItem>

    suspend fun setProductActiveStatus(
        productId: String,
        isActive: Boolean
    ): PosResult<ProductItem>

    suspend fun recordStockAdjustment(
        productId: String,
        movementType: StockMovementType,
        quantityDeltaMilli: Long,
        note: String?
    ): PosResult<Unit>

    // Crash-resilient active cart draft
    fun observeActiveCart(): Flow<List<CartLineItem>>
    suspend fun incrementCartProduct(productId: String, stepMilli: Long = 1_000L)
    suspend fun setCartProductQuantity(productId: String, quantityMilli: Long)
    suspend fun removeCartProduct(productId: String)
    suspend fun clearCart()

    // Atomic offline checkout
    suspend fun completeCashSale(
        clientTransactionId: String,
        discountCents: Long,
        cashReceivedCents: Long
    ): PosResult<CompletedSaleReceipt>

    // Safe Partial & Full Sale Refunds
    suspend fun getRefundableSaleItems(saleId: String): List<RefundableSaleItemInfo>

    suspend fun refundSale(
        originalSaleId: String,
        lineRequests: List<RefundLineRequest>,
        reason: String,
        returnToStock: Boolean = true
    ): PosResult<CompletedRefundSummary>

    // History, Reports & Sync Outbox
    fun observeRecentSales(limit: Int = 50, saleNumberQuery: String = ""): Flow<List<SaleWithDetailsRelation>>
    fun observeTodaySummary(): Flow<DailySummaryProjection>
    fun observeRecentStockMovements(limit: Int = 60): Flow<List<StockMovementWithProductProjection>>
    fun observePendingSyncCount(): Flow<Int>
}
