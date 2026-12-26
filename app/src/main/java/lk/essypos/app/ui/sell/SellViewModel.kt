package lk.essypos.app.ui.sell

import androidx.compose.runtime.Immutable
import java.util.UUID
import javax.inject.Inject
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import lk.essypos.app.core.common.LkrMoney
import lk.essypos.app.domain.model.ActiveCashier
import lk.essypos.app.domain.model.CartLineItem
import lk.essypos.app.domain.model.CategorySummary
import lk.essypos.app.domain.model.CompletedSaleReceipt
import lk.essypos.app.domain.model.PosResult
import lk.essypos.app.domain.model.ProductItem
import lk.essypos.app.domain.repository.PosRepository
import lk.essypos.app.domain.usecase.CompleteCashSaleUseCase

@Immutable
data class QuickQuantityTarget(
    val productId: String,
    val productName: String,
    val unitLabel: String,
    val allowsDecimal: Boolean,
    val inputBuffer: String
)

@Immutable
data class CheckoutDialogState(
    val clientTransactionId: String,
    val cashInputRupeesText: String,
    val cashReceivedCents: Long,
    val isSubmitting: Boolean = false,
    val errorMessage: String? = null
)

@Immutable
data class SellUiState(
    val searchQuery: String = "",
    val selectedCategoryId: String? = null,
    val preferFrequent: Boolean = true,
    val categories: List<CategorySummary> = emptyList(),
    val products: List<ProductItem> = emptyList(),
    val cartItems: List<CartLineItem> = emptyList(),
    val cartQuantitiesByProductId: Map<String, Long> = emptyMap(),
    val subtotalCents: Long = 0L,
    val discountCents: Long = 0L,
    val totalCents: Long = 0L,
    val activeCashier: ActiveCashier? = null,
    val pendingSyncCount: Int = 0,
    val isMobileCartSheetOpen: Boolean = false,
    val isBarcodeEntryOpen: Boolean = false,
    val unmatchedScannedBarcode: String? = null,
    val isCreateFromScanOpen: Boolean = false,
    val isDiscountPadOpen: Boolean = false,
    val discountInputBuffer: String = "",
    val quickQuantityTarget: QuickQuantityTarget? = null,
    val checkoutState: CheckoutDialogState? = null,
    val completedReceipt: CompletedSaleReceipt? = null,
    val statusBannerMessage: String? = null
) {
    val totalDistinctItems: Int
        get() = cartItems.size

    val canCheckout: Boolean
        get() = cartItems.isNotEmpty() && totalCents >= 0L
}

@HiltViewModel
@OptIn(ExperimentalCoroutinesApi::class)
class SellViewModel @Inject constructor(
    private val repository: PosRepository,
    private val completeCashSaleUseCase: CompleteCashSaleUseCase
) : ViewModel() {

    private data class FilterQuery(
        val searchQuery: String = "",
        val selectedCategoryId: String? = null,
        val preferFrequent: Boolean = true
    )

    private data class TransientOverlayState(
        val discountCents: Long = 0L,
        val isMobileCartSheetOpen: Boolean = false,
        val isBarcodeEntryOpen: Boolean = false,
        val unmatchedScannedBarcode: String? = null,
        val isCreateFromScanOpen: Boolean = false,
        val isDiscountPadOpen: Boolean = false,
        val discountInputBuffer: String = "",
        val quickQuantityTarget: QuickQuantityTarget? = null,
        val checkoutState: CheckoutDialogState? = null,
        val completedReceipt: CompletedSaleReceipt? = null,
        val statusBannerMessage: String? = null
    )

    private val filterFlow = MutableStateFlow(FilterQuery())
    private val overlayFlow = MutableStateFlow(TransientOverlayState())

    private val productsFlow = filterFlow.flatMapLatest { filter ->
        repository.observeProductsForBilling(
            categoryId = filter.selectedCategoryId,
            rawQuery = filter.searchQuery,
            preferFrequent = filter.preferFrequent
        )
    }

    private val catalogBundleFlow = combine(
        filterFlow,
        repository.observeCategories(),
        productsFlow
    ) { filter, categories, products ->
        Triple(filter, categories, products)
    }

    private val sessionBundleFlow = combine(
        repository.observeActiveCart(),
        repository.activeCashier,
        repository.observePendingSyncCount()
    ) { cart, cashier, pendingSync ->
        Triple(cart, cashier, pendingSync)
    }

    val uiState: StateFlow<SellUiState> = combine(
        catalogBundleFlow,
        sessionBundleFlow,
        overlayFlow
    ) { (filter, categories, products), (cartItems, cashier, pendingSync), overlay ->
        val subtotal = cartItems.sumOf { it.lineTotalCents }
        val clampedDiscount = overlay.discountCents.coerceIn(0L, subtotal)
        val total = (subtotal - clampedDiscount).coerceAtLeast(0L)
        val qtyMap = if (cartItems.isEmpty()) {
            emptyMap()
        } else {
            cartItems.associate { it.productId to it.quantityMilli }
        }

        SellUiState(
            searchQuery = filter.searchQuery,
            selectedCategoryId = filter.selectedCategoryId,
            preferFrequent = filter.preferFrequent,
            categories = categories,
            products = products,
            cartItems = cartItems,
            cartQuantitiesByProductId = qtyMap,
            subtotalCents = subtotal,
            discountCents = clampedDiscount,
            totalCents = total,
            activeCashier = cashier,
            pendingSyncCount = pendingSync,
            isMobileCartSheetOpen = overlay.isMobileCartSheetOpen && cartItems.isNotEmpty(),
            isBarcodeEntryOpen = overlay.isBarcodeEntryOpen,
            unmatchedScannedBarcode = overlay.unmatchedScannedBarcode,
            isCreateFromScanOpen = overlay.isCreateFromScanOpen,
            isDiscountPadOpen = overlay.isDiscountPadOpen,
            discountInputBuffer = overlay.discountInputBuffer,
            quickQuantityTarget = overlay.quickQuantityTarget,
            checkoutState = overlay.checkoutState,
            completedReceipt = overlay.completedReceipt,
            statusBannerMessage = overlay.statusBannerMessage
        )
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5_000),
        initialValue = SellUiState()
    )

    fun onSearchQueryChanged(query: String) {
        filterFlow.update { it.copy(searchQuery = query) }
    }

    fun onClearSearch() {
        filterFlow.update { it.copy(searchQuery = "") }
    }

    fun onSelectFrequentFilter() {
        filterFlow.update { it.copy(selectedCategoryId = null, preferFrequent = true) }
    }

    fun onSelectAllProductsFilter() {
        filterFlow.update { it.copy(selectedCategoryId = null, preferFrequent = false) }
    }

    fun onSelectCategory(categoryId: String) {
        filterFlow.update { current ->
            val nextCategory = if (current.selectedCategoryId == categoryId) null else categoryId
            current.copy(selectedCategoryId = nextCategory, preferFrequent = false)
        }
    }

    fun onProductTapped(product: ProductItem) {
        if (product.isOutOfStock) {
            showBanner("${product.name} is out of stock.")
            return
        }
        val currentInCart = uiState.value.cartQuantitiesByProductId[product.id] ?: 0L
        val nextQty = currentInCart + LkrMoney.MILLI_UNITS_PER_WHOLE
        if (nextQty > product.currentStockMilli) {
            showBanner(
                "Only ${LkrMoney.formatQuantity(product.currentStockMilli)} ${product.unitType.displayLabel} left for ${product.name}."
            )
            return
        }
        viewModelScope.launch {
            repository.incrementCartProduct(product.id, LkrMoney.MILLI_UNITS_PER_WHOLE)
        }
    }

    fun onIncrementCartItem(item: CartLineItem) {
        val nextQty = item.quantityMilli + LkrMoney.MILLI_UNITS_PER_WHOLE
        if (nextQty > item.currentStockMilli) {
            showBanner(
                "Only ${LkrMoney.formatQuantity(item.currentStockMilli)} ${item.unitType.displayLabel} in stock."
            )
            return
        }
        viewModelScope.launch {
            repository.incrementCartProduct(item.productId, LkrMoney.MILLI_UNITS_PER_WHOLE)
        }
    }

    fun onDecrementCartItem(item: CartLineItem) {
        viewModelScope.launch {
            repository.incrementCartProduct(item.productId, -LkrMoney.MILLI_UNITS_PER_WHOLE)
        }
    }

    fun onRemoveCartItem(productId: String) {
        viewModelScope.launch {
            repository.removeCartProduct(productId)
        }
    }

    fun onClearCart() {
        viewModelScope.launch {
            repository.clearCart()
            overlayFlow.update {
                it.copy(discountCents = 0L, isMobileCartSheetOpen = false)
            }
        }
    }

    fun onToggleMobileCartSheet(open: Boolean) {
        overlayFlow.update { it.copy(isMobileCartSheetOpen = open) }
    }

    // Barcode Quick Scan / Code Entry
    fun onOpenBarcodeScanner() {
        overlayFlow.update { it.copy(isBarcodeEntryOpen = true, statusBannerMessage = null) }
    }

    fun onDismissBarcodeScanner() {
        overlayFlow.update { it.copy(isBarcodeEntryOpen = false) }
    }

    fun onBarcodeSubmitted(barcode: String) {
        val cleaned = barcode.trim()
        if (cleaned.isEmpty()) return
        viewModelScope.launch {
            val match = repository.findProductByBarcode(cleaned)
            if (match == null) {
                overlayFlow.update {
                    it.copy(
                        isBarcodeEntryOpen = false,
                        unmatchedScannedBarcode = cleaned,
                        isCreateFromScanOpen = false
                    )
                }
            } else {
                overlayFlow.update {
                    it.copy(
                        isBarcodeEntryOpen = false,
                        unmatchedScannedBarcode = null,
                        isCreateFromScanOpen = false
                    )
                }
                onProductTapped(match)
            }
        }
    }

    fun onStartCreateProductFromScan() {
        val canManageProducts = uiState.value.activeCashier?.role?.let {
            it == lk.essypos.app.domain.model.UserRole.OWNER || it == lk.essypos.app.domain.model.UserRole.MANAGER
        } ?: true
        if (!canManageProducts) {
            overlayFlow.update {
                it.copy(
                    unmatchedScannedBarcode = null,
                    statusBannerMessage = "Only Owner or Manager can create new products."
                )
            }
            return
        }
        overlayFlow.update { it.copy(isCreateFromScanOpen = true) }
    }

    fun onDismissUnmatchedBarcode() {
        overlayFlow.update {
            it.copy(unmatchedScannedBarcode = null, isCreateFromScanOpen = false)
        }
    }

    fun onSaveProductFromScan(
        name: String,
        barcode: String,
        categoryId: String?,
        priceText: String,
        openingStockText: String,
        unitType: lk.essypos.app.domain.model.UnitType
    ) {
        val priceCents = LkrMoney.parseToCentsOrNull(priceText)
        if (priceCents == null || priceCents <= 0L) {
            showBanner("Enter a valid selling price.")
            return
        }
        val openingMilli = if (openingStockText.isBlank()) {
            LkrMoney.MILLI_UNITS_PER_WHOLE
        } else {
            LkrMoney.parseQuantityToMilliOrNull(openingStockText) ?: 0L
        }
        viewModelScope.launch {
            when (
                val res = repository.addNewProduct(
                    name = name,
                    barcode = barcode,
                    categoryId = categoryId,
                    sellingPriceCents = priceCents,
                    costPriceCents = null,
                    openingStockMilli = openingMilli,
                    minStockMilli = 0L,
                    unitType = unitType
                )
            ) {
                is PosResult.Success -> {
                    overlayFlow.update {
                        it.copy(unmatchedScannedBarcode = null, isCreateFromScanOpen = false)
                    }
                    if (res.data.currentStockMilli > 0L) {
                        repository.incrementCartProduct(res.data.id, LkrMoney.MILLI_UNITS_PER_WHOLE)
                    }
                }
                is PosResult.Error -> showBanner(res.userMessage)
            }
        }
    }

    // Quick Quantity Keypad (e.g. changing 1 -> 5 or 0.75 kg without leaving Sell screen)
    fun onOpenQuickQuantity(item: CartLineItem) {
        overlayFlow.update {
            it.copy(
                quickQuantityTarget = QuickQuantityTarget(
                    productId = item.productId,
                    productName = item.name,
                    unitLabel = item.unitType.displayLabel,
                    allowsDecimal = item.unitType.allowsDecimal,
                    inputBuffer = ""
                )
            )
        }
    }

    fun onQuickQuantityKey(key: String) {
        overlayFlow.update { state ->
            val target = state.quickQuantityTarget ?: return@update state
            val updated = applyKeypadKey(
                current = target.inputBuffer,
                key = key,
                allowDecimal = target.allowsDecimal,
                maxDecimals = 3,
                maxLength = 7
            )
            state.copy(quickQuantityTarget = target.copy(inputBuffer = updated))
        }
    }

    fun onConfirmQuickQuantity() {
        val state = uiState.value
        val target = state.quickQuantityTarget ?: return
        val milli = LkrMoney.parseQuantityToMilliOrNull(target.inputBuffer)
        if (milli == null || milli <= 0L) {
            showBanner("Enter a valid quantity greater than 0.")
            return
        }
        val cartItem = state.cartItems.firstOrNull { it.productId == target.productId }
        if (cartItem != null && milli > cartItem.currentStockMilli) {
            showBanner(
                "Only ${LkrMoney.formatQuantity(cartItem.currentStockMilli)} ${target.unitLabel} available."
            )
            return
        }
        viewModelScope.launch {
            repository.setCartProductQuantity(target.productId, milli)
            overlayFlow.update { it.copy(quickQuantityTarget = null) }
        }
    }

    fun onDismissQuickQuantity() {
        overlayFlow.update { it.copy(quickQuantityTarget = null) }
    }

    // Bill Discount Keypad
    fun onOpenDiscountPad() {
        val currentDiscount = overlayFlow.value.discountCents
        val initialText = if (currentDiscount == 0L) "" else (currentDiscount / 100L).toString()
        overlayFlow.update { it.copy(isDiscountPadOpen = true, discountInputBuffer = initialText) }
    }

    fun onDiscountKey(key: String) {
        overlayFlow.update { state ->
            val next = applyKeypadKey(
                current = state.discountInputBuffer,
                key = key,
                allowDecimal = true,
                maxDecimals = 2,
                maxLength = 8
            )
            state.copy(discountInputBuffer = next)
        }
    }

    fun onConfirmDiscount() {
        val buffer = overlayFlow.value.discountInputBuffer
        val parsedCents = LkrMoney.parseToCentsOrNull(buffer) ?: 0L
        val maxSubtotal = uiState.value.subtotalCents
        val clamped = parsedCents.coerceIn(0L, maxSubtotal)
        overlayFlow.update {
            it.copy(discountCents = clamped, isDiscountPadOpen = false, discountInputBuffer = "")
        }
    }

    fun onDismissDiscountPad() {
        overlayFlow.update { it.copy(isDiscountPadOpen = false) }
    }

    // Cash Checkout Modal & Duplicate-Tap Protection
    fun onOpenCheckout() {
        val current = uiState.value
        if (!current.canCheckout) return
        // Generate ONE unique clientTransactionId for this checkout session so double taps are idempotent
        val txId = UUID.randomUUID().toString()
        val exactText = formatExactRupeesInput(current.totalCents)
        overlayFlow.update {
            it.copy(
                isMobileCartSheetOpen = false,
                checkoutState = CheckoutDialogState(
                    clientTransactionId = txId,
                    cashInputRupeesText = exactText,
                    cashReceivedCents = current.totalCents,
                    isSubmitting = false,
                    errorMessage = null
                )
            )
        }
    }

    fun onDismissCheckout() {
        overlayFlow.update { state ->
            if (state.checkoutState?.isSubmitting == true) {
                state // Do not dismiss mid-transaction write
            } else {
                state.copy(checkoutState = null)
            }
        }
    }

    fun onSelectExactCash() {
        val total = uiState.value.totalCents
        overlayFlow.update { state ->
            val checkout = state.checkoutState ?: return@update state
            if (checkout.isSubmitting) return@update state
            state.copy(
                checkoutState = checkout.copy(
                    cashInputRupeesText = formatExactRupeesInput(total),
                    cashReceivedCents = total,
                    errorMessage = null
                )
            )
        }
    }

    fun onSelectQuickDenomination(rupees: Long) {
        val cents = rupees * LkrMoney.CENTS_PER_RUPEE
        overlayFlow.update { state ->
            val checkout = state.checkoutState ?: return@update state
            if (checkout.isSubmitting) return@update state
            state.copy(
                checkoutState = checkout.copy(
                    cashInputRupeesText = rupees.toString(),
                    cashReceivedCents = cents,
                    errorMessage = null
                )
            )
        }
    }

    fun onCheckoutCashKey(key: String) {
        overlayFlow.update { state ->
            val checkout = state.checkoutState ?: return@update state
            if (checkout.isSubmitting) return@update state
            val updatedText = applyKeypadKey(
                current = checkout.cashInputRupeesText,
                key = key,
                allowDecimal = true,
                maxDecimals = 2,
                maxLength = 9
            )
            val parsedCents = LkrMoney.parseToCentsOrNull(updatedText) ?: 0L
            state.copy(
                checkoutState = checkout.copy(
                    cashInputRupeesText = updatedText,
                    cashReceivedCents = parsedCents,
                    errorMessage = null
                )
            )
        }
    }

    /**
     * Atomically transitions checkoutState.isSubmitting = true via compare-and-set update
     * BEFORE launching the coroutine, eliminating UI double-tap races.
     */
    fun onConfirmCashSale() {
        val totalDue = uiState.value.totalCents
        var capturedCheckout: CheckoutDialogState? = null
        val capturedDiscount = uiState.value.discountCents

        overlayFlow.update { state ->
            val checkout = state.checkoutState ?: return@update state
            if (checkout.isSubmitting) {
                return@update state
            }
            if (checkout.cashReceivedCents < totalDue) {
                val shortfall = LkrMoney.format(totalDue - checkout.cashReceivedCents)
                return@update state.copy(
                    checkoutState = checkout.copy(errorMessage = "Need $shortfall more to complete sale.")
                )
            }
            val submittingState = checkout.copy(isSubmitting = true, errorMessage = null)
            capturedCheckout = submittingState
            state.copy(checkoutState = submittingState)
        }

        val activeAttempt = capturedCheckout ?: return

        viewModelScope.launch {
            val result = completeCashSaleUseCase(
                clientTransactionId = activeAttempt.clientTransactionId,
                discountCents = capturedDiscount,
                cashReceivedCents = activeAttempt.cashReceivedCents
            )
            when (result) {
                is PosResult.Success -> {
                    overlayFlow.update {
                        it.copy(
                            discountCents = 0L,
                            checkoutState = null,
                            completedReceipt = result.data,
                            statusBannerMessage = null
                        )
                    }
                }
                is PosResult.Error -> {
                    overlayFlow.update { state ->
                        val currentCheckout = state.checkoutState
                        state.copy(
                            checkoutState = currentCheckout?.copy(
                                isSubmitting = false,
                                errorMessage = result.userMessage
                            )
                        )
                    }
                }
            }
        }
    }

    fun onStartNextCustomer() {
        overlayFlow.update { it.copy(completedReceipt = null, statusBannerMessage = null) }
    }

    fun onDismissStatusBanner() {
        overlayFlow.update { it.copy(statusBannerMessage = null) }
    }

    private fun showBanner(message: String) {
        overlayFlow.update { it.copy(statusBannerMessage = message) }
    }

    private fun formatExactRupeesInput(cents: Long): String {
        return if (cents % 100L == 0L) {
            (cents / 100L).toString()
        } else {
            LkrMoney.format(cents, includePrefix = false).replace(",", "")
        }
    }

    private fun applyKeypadKey(
        current: String,
        key: String,
        allowDecimal: Boolean,
        maxDecimals: Int,
        maxLength: Int
    ): String {
        return when (key) {
            "CLEAR" -> ""
            "BACKSPACE" -> if (current.isNotEmpty()) current.dropLast(1) else ""
            "." -> {
                if (!allowDecimal || current.contains('.')) current
                else if (current.isEmpty()) "0."
                else "$current."
            }
            else -> {
                if (current.length >= maxLength) return current
                val dotIndex = current.indexOf('.')
                if (dotIndex >= 0 && current.length - dotIndex - 1 >= maxDecimals) {
                    return current
                }
                if (current == "0" && key != ".") key else current + key
            }
        }
    }
}
