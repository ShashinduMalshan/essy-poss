package lk.essypos.app.domain.model

import androidx.compose.runtime.Immutable

@Immutable
data class ShopContext(
    val shopId: String,
    val shopName: String,
    val deviceId: String,
    val deviceCode: String,
    val lastSyncedAtEpochMs: Long?
)

@Immutable
data class ActiveCashier(
    val userId: String,
    val fullName: String,
    val role: UserRole
)

@Immutable
data class CategorySummary(
    val id: String,
    val name: String
)

@Immutable
data class ProductItem(
    val id: String,
    val name: String,
    val barcode: String?,
    val categoryId: String?,
    val sellingPriceCents: Long,
    val costPriceCents: Long?,
    val currentStockMilli: Long,
    val minStockMilli: Long,
    val unitType: UnitType,
    val isActive: Boolean = true
) {
    val isLowStock: Boolean
        get() = isActive && currentStockMilli in 1..minStockMilli

    val isOutOfStock: Boolean
        get() = isActive && currentStockMilli <= 0L
}

@Immutable
data class RefundLineRequest(
    val originalSaleItemId: String,
    val quantityToRefundMilli: Long
)

@Immutable
data class RefundableSaleItemInfo(
    val saleItemId: String,
    val productId: String,
    val productName: String,
    val unitType: UnitType,
    val unitPriceCents: Long,
    val soldQuantityMilli: Long,
    val alreadyRefundedQuantityMilli: Long,
    val remainingRefundableQuantityMilli: Long,
    val lineTotalCents: Long,
    val alreadyRefundedCents: Long
)

@Immutable
data class CompletedRefundSummary(
    val refundId: String,
    val refundNumber: String,
    val originalSaleId: String,
    val originalSaleNumber: String,
    val totalRefundCents: Long,
    val updatedSaleStatus: SaleStatus
)

@Immutable
data class CartLineItem(
    val productId: String,
    val name: String,
    val unitPriceCents: Long,
    val currentStockMilli: Long,
    val unitType: UnitType,
    val quantityMilli: Long,
    val lineTotalCents: Long
)

@Immutable
data class CompletedSaleReceipt(
    val saleId: String,
    val saleNumber: String,
    val cashierName: String,
    val createdAtEpochMs: Long,
    val itemCount: Int,
    val subtotalCents: Long,
    val discountCents: Long,
    val totalCents: Long,
    val cashReceivedCents: Long,
    val changeGivenCents: Long,
    val syncStatus: SyncStatus
)

sealed interface PosResult<out T> {
    data class Success<T>(val data: T) : PosResult<T>
    data class Error(val userMessage: String) : PosResult<Nothing>
}
