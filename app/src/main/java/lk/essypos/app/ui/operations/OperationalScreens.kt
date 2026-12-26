package lk.essypos.app.ui.operations

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.Immutable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.ViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import lk.essypos.app.R
import lk.essypos.app.core.common.LkrMoney
import lk.essypos.app.core.common.TimeProvider
import lk.essypos.app.core.designsystem.EssyIcons
import lk.essypos.app.core.designsystem.LocalEssyColors
import lk.essypos.app.core.locale.AppLanguage
import lk.essypos.app.data.local.dao.DailySummaryProjection
import lk.essypos.app.data.local.dao.SaleWithDetailsRelation
import lk.essypos.app.data.local.dao.StockMovementWithProductProjection
import lk.essypos.app.domain.model.ActiveCashier
import lk.essypos.app.domain.model.CategorySummary
import lk.essypos.app.domain.model.PosResult
import lk.essypos.app.domain.model.ProductItem
import lk.essypos.app.domain.model.RefundLineRequest
import lk.essypos.app.domain.model.RefundableSaleItemInfo
import lk.essypos.app.domain.model.SaleStatus
import lk.essypos.app.domain.model.StockMovementType
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.domain.model.UserRole
import lk.essypos.app.domain.repository.PosRepository
import lk.essypos.app.ui.barcode.BarcodeScannerDialog

@Immutable
data class RefundDialogUiState(
    val saleId: String,
    val saleNumber: String,
    val items: List<RefundableSaleItemInfo>
)

@Immutable
data class OperationsUiState(
    val products: List<ProductItem> = emptyList(),
    val productSearchQuery: String = "",
    val showInactiveProducts: Boolean = true,
    val categories: List<CategorySummary> = emptyList(),
    val lowStockProducts: List<ProductItem> = emptyList(),
    val stockMovements: List<StockMovementWithProductProjection> = emptyList(),
    val recentSales: List<SaleWithDetailsRelation> = emptyList(),
    val saleSearchQuery: String = "",
    val todaySummary: DailySummaryProjection = DailySummaryProjection(0, 0L, 0L, 0L, 0L),
    val cashiers: List<ActiveCashier> = emptyList(),
    val activeCashier: ActiveCashier? = null,
    val pendingSyncCount: Int = 0,
    val activeRefundTarget: RefundDialogUiState? = null,
    val feedbackMessage: String? = null
) {
    val canManageCatalogAndStock: Boolean
        get() = activeCashier?.role == UserRole.OWNER || activeCashier?.role == UserRole.MANAGER

    val canPerformRefund: Boolean
        get() = activeCashier?.role == UserRole.OWNER || activeCashier?.role == UserRole.MANAGER

    val isOwner: Boolean
        get() = activeCashier?.role == UserRole.OWNER
}

@HiltViewModel
@OptIn(ExperimentalCoroutinesApi::class)
class OperationsViewModel @Inject constructor(
    private val repository: PosRepository,
    val timeProvider: TimeProvider
) : ViewModel() {

    private val productQueryFlow = MutableStateFlow("")
    private val showInactiveFlow = MutableStateFlow(true)
    private val saleQueryFlow = MutableStateFlow("")
    private val refundTargetFlow = MutableStateFlow<RefundDialogUiState?>(null)
    private val feedbackFlow = MutableStateFlow<String?>(null)

    private val managedProductsFlow = combine(productQueryFlow, showInactiveFlow) { query, includeInactive ->
        query to includeInactive
    }.flatMapLatest { (query, includeInactive) ->
        repository.observeProductsForManagement(includeInactive = includeInactive, rawQuery = query)
    }

    private val filteredSalesFlow = saleQueryFlow.flatMapLatest { saleQuery ->
        repository.observeRecentSales(limit = 60, saleNumberQuery = saleQuery)
    }

    private val groupA = combine(
        managedProductsFlow,
        productQueryFlow,
        showInactiveFlow,
        repository.observeCategories(),
        repository.observeLowStockProducts()
    ) { products, prodQuery, showInactive, categories, lowStock ->
        listOf(products, prodQuery, showInactive, categories, lowStock)
    }

    private val groupB = combine(
        repository.observeRecentStockMovements(),
        filteredSalesFlow,
        saleQueryFlow,
        repository.observeTodaySummary()
    ) { movements, sales, saleQuery, summary ->
        listOf(movements, sales, saleQuery, summary)
    }

    private val groupC = combine(
        repository.observeShopCashiers(),
        repository.activeCashier,
        repository.observePendingSyncCount(),
        refundTargetFlow,
        feedbackFlow
    ) { cashiers, active, pending, refundTarget, feedback ->
        listOf(cashiers, active, pending, refundTarget, feedback)
    }

    @Suppress("UNCHECKED_CAST")
    val uiState: StateFlow<OperationsUiState> = combine(groupA, groupB, groupC) { a, b, c ->
        OperationsUiState(
            products = a[0] as List<ProductItem>,
            productSearchQuery = a[1] as String,
            showInactiveProducts = a[2] as Boolean,
            categories = a[3] as List<CategorySummary>,
            lowStockProducts = a[4] as List<ProductItem>,
            stockMovements = b[0] as List<StockMovementWithProductProjection>,
            recentSales = b[1] as List<SaleWithDetailsRelation>,
            saleSearchQuery = b[2] as String,
            todaySummary = b[3] as DailySummaryProjection,
            cashiers = c[0] as List<ActiveCashier>,
            activeCashier = c[1] as ActiveCashier?,
            pendingSyncCount = c[2] as Int,
            activeRefundTarget = c[3] as RefundDialogUiState?,
            feedbackMessage = c[4] as String?
        )
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5_000),
        initialValue = OperationsUiState()
    )

    fun onProductSearchChanged(query: String) {
        productQueryFlow.value = query
    }

    fun onToggleShowInactive(show: Boolean) {
        showInactiveFlow.value = show
    }

    fun onSaleSearchChanged(query: String) {
        saleQueryFlow.value = query
    }

    fun addProduct(
        name: String,
        barcode: String,
        categoryId: String?,
        priceText: String,
        costText: String,
        stockText: String,
        minStockText: String,
        unitType: UnitType
    ) {
        val priceCents = LkrMoney.parseToCentsOrNull(priceText)
        if (priceCents == null || priceCents <= 0L) {
            feedbackFlow.value = "Enter a valid selling price (e.g. 250.00)."
            return
        }
        val costCents = if (costText.isBlank()) null else LkrMoney.parseToCentsOrNull(costText)
        val openingMilli = if (stockText.isBlank()) 0L else LkrMoney.parseQuantityToMilliOrNull(stockText) ?: -1L
        val minMilli = if (minStockText.isBlank()) 0L else LkrMoney.parseQuantityToMilliOrNull(minStockText) ?: 0L
        if (openingMilli < 0L) {
            feedbackFlow.value = "Enter a valid opening stock quantity."
            return
        }

        viewModelScope.launch {
            when (
                val res = repository.addNewProduct(
                    name = name,
                    barcode = barcode,
                    categoryId = categoryId,
                    sellingPriceCents = priceCents,
                    costPriceCents = costCents,
                    openingStockMilli = openingMilli,
                    minStockMilli = minMilli,
                    unitType = unitType
                )
            ) {
                is PosResult.Success -> feedbackFlow.value = "Saved ${res.data.name}."
                is PosResult.Error -> feedbackFlow.value = res.userMessage
            }
        }
    }

    fun updateProduct(
        productId: String,
        name: String,
        barcode: String,
        categoryId: String?,
        priceText: String,
        costText: String,
        minStockText: String,
        unitType: UnitType
    ) {
        val priceCents = LkrMoney.parseToCentsOrNull(priceText)
        if (priceCents == null || priceCents <= 0L) {
            feedbackFlow.value = "Enter a valid selling price (e.g. 250.00)."
            return
        }
        val costCents = if (costText.isBlank()) null else LkrMoney.parseToCentsOrNull(costText)
        val minMilli = if (minStockText.isBlank()) 0L else LkrMoney.parseQuantityToMilliOrNull(minStockText) ?: 0L

        viewModelScope.launch {
            when (
                val res = repository.updateExistingProduct(
                    productId = productId,
                    name = name,
                    barcode = barcode,
                    categoryId = categoryId,
                    sellingPriceCents = priceCents,
                    costPriceCents = costCents,
                    minStockMilli = minMilli,
                    unitType = unitType
                )
            ) {
                is PosResult.Success -> feedbackFlow.value = "Updated ${res.data.name}."
                is PosResult.Error -> feedbackFlow.value = res.userMessage
            }
        }
    }

    fun toggleProductActive(product: ProductItem) {
        viewModelScope.launch {
            when (val res = repository.setProductActiveStatus(product.id, !product.isActive)) {
                is PosResult.Success -> {
                    val statusWord = if (res.data.isActive) "activated" else "deactivated"
                    feedbackFlow.value = "${res.data.name} $statusWord."
                }
                is PosResult.Error -> feedbackFlow.value = res.userMessage
            }
        }
    }

    fun restockProduct(productId: String, addQtyText: String) {
        val deltaMilli = LkrMoney.parseQuantityToMilliOrNull(addQtyText)
        if (deltaMilli == null || deltaMilli <= 0L) {
            feedbackFlow.value = "Enter a positive purchase quantity."
            return
        }
        viewModelScope.launch {
            when (
                val res = repository.recordStockAdjustment(
                    productId = productId,
                    movementType = StockMovementType.PURCHASE,
                    quantityDeltaMilli = deltaMilli,
                    note = "Local restock"
                )
            ) {
                is PosResult.Success -> feedbackFlow.value = "Stock ledger updated."
                is PosResult.Error -> feedbackFlow.value = res.userMessage
            }
        }
    }

    fun openRefundDialog(saleId: String, saleNumber: String) {
        viewModelScope.launch {
            val items = repository.getRefundableSaleItems(saleId)
            if (items.none { it.remainingRefundableQuantityMilli > 0L }) {
                feedbackFlow.value = "All items in $saleNumber have already been refunded."
                return@launch
            }
            refundTargetFlow.value = RefundDialogUiState(
                saleId = saleId,
                saleNumber = saleNumber,
                items = items
            )
        }
    }

    fun dismissRefundDialog() {
        refundTargetFlow.value = null
    }

    fun submitRefund(
        saleId: String,
        lineRequests: List<RefundLineRequest>,
        reason: String,
        returnToStock: Boolean
    ) {
        viewModelScope.launch {
            when (
                val res = repository.refundSale(
                    originalSaleId = saleId,
                    lineRequests = lineRequests,
                    reason = reason,
                    returnToStock = returnToStock
                )
            ) {
                is PosResult.Success -> {
                    refundTargetFlow.value = null
                    feedbackFlow.value =
                        "Refund ${res.data.refundNumber} saved (${LkrMoney.format(res.data.totalRefundCents)})."
                }
                is PosResult.Error -> feedbackFlow.value = res.userMessage
            }
        }
    }

    fun switchCashier(userId: String, pinText: String) {
        viewModelScope.launch {
            when (val res = repository.switchCashierWithPin(userId, pinText.toCharArray())) {
                is PosResult.Success -> feedbackFlow.value = "Active: ${res.data.fullName}"
                is PosResult.Error -> feedbackFlow.value = res.userMessage
            }
        }
    }

    fun clearFeedback() {
        feedbackFlow.value = null
    }
}

@Composable
fun ProductsSectionRoute(viewModel: OperationsViewModel = hiltViewModel()) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    var showAddDialog by remember { mutableStateOf(false) }
    var editTarget by remember { mutableStateOf<ProductItem?>(null) }

    Column(modifier = Modifier.fillMaxSize()) {
        SectionHeaderBar(
            title = stringResource(R.string.products_header_title, state.products.size),
            actionLabel = if (state.canManageCatalogAndStock) stringResource(R.string.products_new_cta) else null,
            onAction = if (state.canManageCatalogAndStock) ({ showAddDialog = true }) else null
        )
        FeedbackStrip(state.feedbackMessage, onDismiss = viewModel::clearFeedback)

        if (!state.canManageCatalogAndStock) {
            Text(
                text = stringResource(R.string.products_rbac_readonly_notice),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp)
            )
        }

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 12.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            OutlinedTextField(
                value = state.productSearchQuery,
                onValueChange = viewModel::onProductSearchChanged,
                singleLine = true,
                placeholder = { Text(stringResource(R.string.products_search_placeholder)) },
                leadingIcon = { Icon(EssyIcons.Search, contentDescription = null) },
                modifier = Modifier.weight(1f)
            )
            FilterChip(
                selected = state.showInactiveProducts,
                onClick = { viewModel.onToggleShowInactive(!state.showInactiveProducts) },
                modifier = Modifier.heightIn(min = 48.dp),
                label = { Text(stringResource(R.string.products_show_inactive)) }
            )
        }

        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(12.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            items(items = state.products, key = { it.id }) { product ->
                Surface(
                    shape = MaterialTheme.shapes.medium,
                    color = if (product.isActive) {
                        MaterialTheme.colorScheme.surface
                    } else {
                        MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f)
                    },
                    tonalElevation = 1.dp
                ) {
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(12.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Column(modifier = Modifier.weight(1f)) {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                                ) {
                                    Text(
                                        text = product.name,
                                        style = MaterialTheme.typography.titleMedium,
                                        maxLines = 2,
                                        overflow = TextOverflow.Ellipsis
                                    )
                                    if (!product.isActive) {
                                        Text(
                                            text = stringResource(R.string.products_status_inactive),
                                            style = MaterialTheme.typography.labelSmall,
                                            color = MaterialTheme.colorScheme.error
                                        )
                                    }
                                }
                                Text(
                                    text = stringResource(
                                        R.string.products_row_subtitle,
                                        product.barcode ?: stringResource(R.string.label_none),
                                        LkrMoney.formatQuantity(product.currentStockMilli),
                                        product.unitType.displayLabel
                                    ),
                                    style = MaterialTheme.typography.bodyMedium,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                            Text(
                                text = LkrMoney.format(product.sellingPriceCents),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.primary
                            )
                        }

                        if (state.canManageCatalogAndStock) {
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                OutlinedButton(
                                    onClick = { editTarget = product },
                                    modifier = Modifier
                                        .weight(1f)
                                        .heightIn(min = 48.dp)
                                ) {
                                    Text(stringResource(R.string.action_edit))
                                }
                                FilledTonalButton(
                                    onClick = { viewModel.toggleProductActive(product) },
                                    modifier = Modifier
                                        .weight(1f)
                                        .heightIn(min = 48.dp)
                                ) {
                                    Text(
                                        if (product.isActive) {
                                            stringResource(R.string.products_deactivate)
                                        } else {
                                            stringResource(R.string.products_activate)
                                        }
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    if (showAddDialog) {
        ProductEditorDialog(
            existing = null,
            categories = state.categories,
            onDismiss = { showAddDialog = false },
            onSave = { name, barcode, catId, price, cost, stock, minStock, unit ->
                viewModel.addProduct(name, barcode, catId, price, cost, stock, minStock, unit)
                showAddDialog = false
            }
        )
    }

    editTarget?.let { productToEdit ->
        ProductEditorDialog(
            existing = productToEdit,
            categories = state.categories,
            onDismiss = { editTarget = null },
            onSave = { name, barcode, catId, price, cost, _, minStock, unit ->
                viewModel.updateProduct(
                    productId = productToEdit.id,
                    name = name,
                    barcode = barcode,
                    categoryId = catId,
                    priceText = price,
                    costText = cost,
                    minStockText = minStock,
                    unitType = unit
                )
                editTarget = null
            }
        )
    }
}

@Composable
fun StockSectionRoute(viewModel: OperationsViewModel = hiltViewModel()) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    val extendedColors = LocalEssyColors.current
    var restockTarget by remember { mutableStateOf<ProductItem?>(null) }

    Column(modifier = Modifier.fillMaxSize()) {
        SectionHeaderBar(title = stringResource(R.string.stock_header_title, state.lowStockProducts.size))
        FeedbackStrip(state.feedbackMessage, onDismiss = viewModel::clearFeedback)

        LazyColumn(
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(12.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            if (state.lowStockProducts.isNotEmpty()) {
                item(key = "low_stock_header") {
                    Text(
                        text = stringResource(R.string.stock_low_warnings_title),
                        style = MaterialTheme.typography.titleMedium,
                        color = extendedColors.warning
                    )
                }
                items(items = state.lowStockProducts, key = { "low_${it.id}" }) { item ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(MaterialTheme.shapes.medium)
                            .background(extendedColors.warningContainer)
                            .padding(12.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = item.name,
                                style = MaterialTheme.typography.titleSmall,
                                color = extendedColors.onWarningContainer
                            )
                            Text(
                                text = stringResource(
                                    R.string.stock_remaining_label,
                                    LkrMoney.formatQuantity(item.currentStockMilli),
                                    item.unitType.displayLabel
                                ),
                                style = MaterialTheme.typography.bodyMedium,
                                color = extendedColors.onWarningContainer
                            )
                        }
                        if (state.canManageCatalogAndStock) {
                            FilledTonalButton(
                                onClick = { restockTarget = item },
                                modifier = Modifier.heightIn(min = 48.dp)
                            ) {
                                Text(stringResource(R.string.stock_purchase_cta))
                            }
                        }
                    }
                }
            }

            item(key = "ledger_header") {
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = stringResource(R.string.stock_recent_movements),
                    style = MaterialTheme.typography.titleMedium
                )
            }

            items(items = state.stockMovements, key = { it.id }) { mv ->
                Surface(
                    shape = MaterialTheme.shapes.small,
                    color = MaterialTheme.colorScheme.surface
                ) {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(12.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(text = mv.productName, style = MaterialTheme.typography.titleSmall)
                            Text(
                                text = "${mv.movementType.name} • ${viewModel.timeProvider.formatDateTime(mv.createdAtEpochMs)}",
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                        val sign = if (mv.quantityDeltaMilli >= 0) "+" else ""
                        Column(horizontalAlignment = Alignment.End) {
                            Text(
                                text = "$sign${LkrMoney.formatQuantity(mv.quantityDeltaMilli)} ${mv.unitType.displayLabel}",
                                style = MaterialTheme.typography.titleSmall,
                                color = if (mv.quantityDeltaMilli >= 0) extendedColors.success else MaterialTheme.colorScheme.error
                            )
                            Text(
                                text = stringResource(
                                    R.string.stock_balance_short,
                                    LkrMoney.formatQuantity(mv.balanceAfterMilli)
                                ),
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }
            }
        }
    }

    restockTarget?.let { product ->
        var qty by remember { mutableStateOf("10") }
        Dialog(onDismissRequest = { restockTarget = null }) {
            Surface(shape = MaterialTheme.shapes.large, color = MaterialTheme.colorScheme.surface) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Text(
                        text = stringResource(R.string.stock_purchase_dialog_title, product.name),
                        style = MaterialTheme.typography.headlineSmall
                    )
                    OutlinedTextField(
                        value = qty,
                        onValueChange = { qty = it },
                        singleLine = true,
                        label = { Text(stringResource(R.string.stock_quantity_unit_label, product.unitType.displayLabel)) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal)
                    )
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        OutlinedButton(
                            onClick = { restockTarget = null },
                            modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                        ) { Text(stringResource(R.string.action_cancel)) }
                        Button(
                            onClick = {
                                viewModel.restockProduct(product.id, qty)
                                restockTarget = null
                            },
                            modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                        ) { Text(stringResource(R.string.stock_save_ledger_cta)) }
                    }
                }
            }
        }
    }
}

@Composable
fun SalesSectionRoute(viewModel: OperationsViewModel = hiltViewModel()) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()

    Column(modifier = Modifier.fillMaxSize()) {
        SectionHeaderBar(title = stringResource(R.string.sales_header_title))
        FeedbackStrip(state.feedbackMessage, onDismiss = viewModel::clearFeedback)

        // Offline Daily Summary Strip (Net Revenue + Refunds + Transaction Count)
        Surface(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 12.dp, vertical = 6.dp),
            shape = MaterialTheme.shapes.medium,
            color = MaterialTheme.colorScheme.primaryContainer
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(12.dp),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column {
                    Text(stringResource(R.string.sales_today_net_revenue), style = MaterialTheme.typography.labelLarge)
                    Text(
                        text = LkrMoney.format(state.todaySummary.netRevenueCents),
                        style = MaterialTheme.typography.headlineSmall,
                        color = MaterialTheme.colorScheme.onPrimaryContainer
                    )
                    if (state.todaySummary.totalRefundedCents > 0L) {
                        Text(
                            text = stringResource(
                                R.string.sales_today_refunds,
                                LkrMoney.format(state.todaySummary.totalRefundedCents)
                            ),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.error
                        )
                    }
                }
                Column(horizontalAlignment = Alignment.End) {
                    Text(stringResource(R.string.sales_today_transactions), style = MaterialTheme.typography.labelLarge)
                    Text(
                        text = stringResource(R.string.sales_bills_count, state.todaySummary.transactionCount),
                        style = MaterialTheme.typography.headlineSmall,
                        color = MaterialTheme.colorScheme.onPrimaryContainer
                    )
                }
            }
        }

        OutlinedTextField(
            value = state.saleSearchQuery,
            onValueChange = viewModel::onSaleSearchChanged,
            singleLine = true,
            placeholder = { Text(stringResource(R.string.sales_search_placeholder)) },
            leadingIcon = { Icon(EssyIcons.Search, contentDescription = null) },
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 12.dp, vertical = 4.dp)
        )

        if (state.recentSales.isEmpty()) {
            Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                Text(stringResource(R.string.sales_empty_message), style = MaterialTheme.typography.bodyLarge)
            }
        } else {
            LazyColumn(
                modifier = Modifier.fillMaxSize(),
                contentPadding = PaddingValues(12.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(items = state.recentSales, key = { it.sale.id }) { record ->
                    Surface(
                        shape = MaterialTheme.shapes.medium,
                        color = MaterialTheme.colorScheme.surface,
                        tonalElevation = 1.dp
                    ) {
                        Column(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(12.dp),
                            verticalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = record.sale.saleNumber,
                                    style = MaterialTheme.typography.titleMedium
                                )
                                Text(
                                    text = LkrMoney.format(record.sale.totalCents),
                                    style = MaterialTheme.typography.titleMedium,
                                    fontWeight = FontWeight.Bold,
                                    color = MaterialTheme.colorScheme.primary
                                )
                            }
                            Text(
                                text = "${viewModel.timeProvider.formatDateTime(record.sale.createdAtEpochMs)} • ${record.sale.paymentMethod.name} • Sync: ${record.sale.syncStatus.name}",
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            Text(
                                text = record.items.joinToString {
                                    "${it.productNameSnapshot} ×${LkrMoney.formatQuantity(it.quantityMilli)}"
                                },
                                style = MaterialTheme.typography.bodyMedium
                            )

                            val refundedSumCents = record.refunds.sumOf { it.totalRefundCents }
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                when (record.sale.status) {
                                    SaleStatus.REFUNDED -> Text(
                                        text = "${stringResource(R.string.sales_refunded_badge)} (-${LkrMoney.format(refundedSumCents)})",
                                        style = MaterialTheme.typography.labelLarge,
                                        color = MaterialTheme.colorScheme.error
                                    )
                                    SaleStatus.PARTIALLY_REFUNDED -> Text(
                                        text = "${stringResource(R.string.sales_partial_refund_badge)} (-${LkrMoney.format(refundedSumCents)})",
                                        style = MaterialTheme.typography.labelLarge,
                                        color = MaterialTheme.colorScheme.error
                                    )
                                    SaleStatus.COMPLETED -> Spacer(modifier = Modifier.height(1.dp))
                                }

                                if (state.canPerformRefund && record.sale.status != SaleStatus.REFUNDED) {
                                    OutlinedButton(
                                        onClick = { viewModel.openRefundDialog(record.sale.id, record.sale.saleNumber) },
                                        modifier = Modifier.heightIn(min = 48.dp)
                                    ) {
                                        Text(stringResource(R.string.sales_refund_cta))
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    state.activeRefundTarget?.let { target ->
        SaleRefundDialog(
            target = target,
            onDismiss = viewModel::dismissRefundDialog,
            onConfirmRefund = { requests, reason, returnToStock ->
                viewModel.submitRefund(target.saleId, requests, reason, returnToStock)
            }
        )
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun MoreSectionRoute(
    currentLanguage: AppLanguage = AppLanguage.ENGLISH,
    onLanguageSelected: (AppLanguage) -> Unit = {},
    viewModel: OperationsViewModel = hiltViewModel()
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    var pinTarget by remember { mutableStateOf<ActiveCashier?>(null) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(12.dp)
            .verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Text(
            text = stringResource(R.string.more_header_title),
            style = MaterialTheme.typography.headlineSmall
        )
        FeedbackStrip(state.feedbackMessage, onDismiss = viewModel::clearFeedback)

        // Language Selector (English / Sinhala / Tamil)
        Surface(
            shape = MaterialTheme.shapes.medium,
            color = MaterialTheme.colorScheme.surface,
            tonalElevation = 1.dp
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(14.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Text(
                    text = stringResource(R.string.more_language_title),
                    style = MaterialTheme.typography.titleMedium
                )
                FlowRow(
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    AppLanguage.entries.forEach { lang ->
                        FilterChip(
                            selected = currentLanguage == lang,
                            onClick = { onLanguageSelected(lang) },
                            modifier = Modifier
                                .heightIn(min = 48.dp)
                                .testTag("lang_chip_${lang.tag}"),
                            label = { Text(lang.nativeLabel) }
                        )
                    }
                }
            }
        }

        Surface(
            shape = MaterialTheme.shapes.medium,
            color = MaterialTheme.colorScheme.surface,
            tonalElevation = 1.dp
        ) {
            Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text(stringResource(R.string.more_outbox_title), style = MaterialTheme.typography.titleMedium)
                Text(
                    text = stringResource(R.string.more_outbox_description, state.pendingSyncCount),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Text(
                    text = stringResource(R.string.more_timezone_currency_meta),
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.primary
                )
            }
        }

        Text(stringResource(R.string.more_cashier_switch_title), style = MaterialTheme.typography.titleMedium)

        state.cashiers.forEach { member ->
            val isCurrent = state.activeCashier?.userId == member.userId
            Surface(
                shape = MaterialTheme.shapes.medium,
                color = if (isCurrent) MaterialTheme.colorScheme.primaryContainer else MaterialTheme.colorScheme.surface
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(12.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(text = member.fullName, style = MaterialTheme.typography.titleSmall)
                        Text(
                            text = stringResource(R.string.more_role_label, member.role.name),
                            style = MaterialTheme.typography.bodyMedium
                        )
                    }
                    if (isCurrent) {
                        Text(
                            text = stringResource(R.string.more_active_badge),
                            style = MaterialTheme.typography.labelLarge,
                            color = MaterialTheme.colorScheme.primary
                        )
                    } else {
                        FilledTonalButton(
                            onClick = { pinTarget = member },
                            modifier = Modifier.heightIn(min = 48.dp)
                        ) {
                            Text(stringResource(R.string.more_switch_cta))
                        }
                    }
                }
            }
        }

        BackupRestoreSection(isOwnerActive = state.isOwner)
    }

    pinTarget?.let { target ->
        var pin by remember { mutableStateOf("") }
        Dialog(onDismissRequest = { pinTarget = null }) {
            Surface(shape = MaterialTheme.shapes.large, color = MaterialTheme.colorScheme.surface) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Text(
                        text = stringResource(R.string.more_pin_dialog_title, target.fullName),
                        style = MaterialTheme.typography.headlineSmall
                    )
                    OutlinedTextField(
                        value = pin,
                        onValueChange = { pin = it },
                        singleLine = true,
                        visualTransformation = PasswordVisualTransformation(),
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.NumberPassword),
                        label = { Text(stringResource(R.string.more_pin_field_label)) }
                    )
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        OutlinedButton(
                            onClick = { pinTarget = null },
                            modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                        ) { Text(stringResource(R.string.action_cancel)) }
                        Button(
                            onClick = {
                                viewModel.switchCashier(target.userId, pin)
                                pinTarget = null
                            },
                            modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                        ) { Text(stringResource(R.string.more_verify_pin_cta)) }
                    }
                }
            }
        }
    }
}

@Composable
private fun SaleRefundDialog(
    target: RefundDialogUiState,
    onDismiss: () -> Unit,
    onConfirmRefund: (List<RefundLineRequest>, String, Boolean) -> Unit
) {
    var reason by remember { mutableStateOf("") }
    var returnToStock by remember { mutableStateOf(true) }
    val qtyInputs = remember(target.saleId) {
        mutableStateMapOf<String, String>().apply {
            target.items.forEach { item ->
                put(
                    item.saleItemId,
                    if (item.remainingRefundableQuantityMilli > 0L) {
                        LkrMoney.formatQuantity(item.remainingRefundableQuantityMilli)
                    } else {
                        "0"
                    }
                )
            }
        }
    }

    Dialog(onDismissRequest = onDismiss) {
        Surface(shape = MaterialTheme.shapes.large, color = MaterialTheme.colorScheme.surface) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .verticalScroll(rememberScrollState())
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Text(
                    text = stringResource(R.string.refund_dialog_title, target.saleNumber),
                    style = MaterialTheme.typography.headlineSmall
                )

                target.items.filter { it.remainingRefundableQuantityMilli > 0L }.forEach { item ->
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(MaterialTheme.shapes.small)
                            .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f))
                            .padding(10.dp),
                        verticalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        Text(text = item.productName, style = MaterialTheme.typography.titleSmall)
                        Text(
                            text = stringResource(
                                R.string.refund_remaining_qty,
                                LkrMoney.formatQuantity(item.soldQuantityMilli),
                                LkrMoney.formatQuantity(item.remainingRefundableQuantityMilli),
                                item.unitType.displayLabel
                            ),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        OutlinedTextField(
                            value = qtyInputs[item.saleItemId].orEmpty(),
                            onValueChange = { qtyInputs[item.saleItemId] = it },
                            singleLine = true,
                            label = { Text(stringResource(R.string.stock_quantity_unit_label, item.unitType.displayLabel)) },
                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                            modifier = Modifier.fillMaxWidth()
                        )
                    }
                }

                OutlinedTextField(
                    value = reason,
                    onValueChange = { reason = it },
                    singleLine = true,
                    label = { Text(stringResource(R.string.refund_reason_label)) },
                    modifier = Modifier.fillMaxWidth()
                )

                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Checkbox(
                        checked = returnToStock,
                        onCheckedChange = { returnToStock = it }
                    )
                    Text(
                        text = stringResource(R.string.refund_return_to_stock),
                        style = MaterialTheme.typography.bodyMedium
                    )
                }

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    OutlinedButton(
                        onClick = onDismiss,
                        modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                    ) {
                        Text(stringResource(R.string.action_cancel))
                    }
                    Button(
                        onClick = {
                            val requests = target.items.mapNotNull { item ->
                                val raw = qtyInputs[item.saleItemId]?.trim().orEmpty()
                                val milli = if (raw.isEmpty() || raw == "0") {
                                    0L
                                } else {
                                    LkrMoney.parseQuantityToMilliOrNull(raw) ?: -1L
                                }
                                if (milli > 0L) RefundLineRequest(item.saleItemId, milli) else null
                            }
                            onConfirmRefund(requests, reason, returnToStock)
                        },
                        enabled = reason.isNotBlank(),
                        modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                    ) {
                        Text(stringResource(R.string.refund_confirm_cta))
                    }
                }
            }
        }
    }
}

@Composable
private fun SectionHeaderBar(
    title: String,
    actionLabel: String? = null,
    onAction: (() -> Unit)? = null
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(MaterialTheme.colorScheme.surface)
            .padding(horizontal = 12.dp, vertical = 10.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = title,
            style = MaterialTheme.typography.headlineSmall,
            modifier = Modifier.weight(1f)
        )
        if (actionLabel != null && onAction != null) {
            Button(
                onClick = onAction,
                modifier = Modifier.heightIn(min = 48.dp),
                shape = MaterialTheme.shapes.small
            ) {
                Text(actionLabel)
            }
        }
    }
    HorizontalDivider()
}

@Composable
private fun FeedbackStrip(message: String?, onDismiss: () -> Unit) {
    if (message == null) return
    val extended = LocalEssyColors.current
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(extended.successContainer)
            .padding(horizontal = 12.dp, vertical = 8.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = message,
            style = MaterialTheme.typography.bodyMedium,
            color = extended.onSuccessContainer,
            modifier = Modifier.weight(1f)
        )
        OutlinedButton(onClick = onDismiss, modifier = Modifier.heightIn(min = 48.dp)) {
            Text(stringResource(R.string.action_ok))
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun ProductEditorDialog(
    existing: ProductItem?,
    categories: List<CategorySummary>,
    onDismiss: () -> Unit,
    onSave: (String, String, String?, String, String, String, String, UnitType) -> Unit
) {
    var name by remember(existing) { mutableStateOf(existing?.name.orEmpty()) }
    var barcode by remember(existing) { mutableStateOf(existing?.barcode.orEmpty()) }
    var price by remember(existing) {
        mutableStateOf(
            existing?.let { LkrMoney.format(it.sellingPriceCents, includePrefix = false).replace(",", "") }.orEmpty()
        )
    }
    var cost by remember(existing) {
        mutableStateOf(
            existing?.costPriceCents?.let { LkrMoney.format(it, includePrefix = false).replace(",", "") }.orEmpty()
        )
    }
    var stock by remember(existing) { mutableStateOf("20") }
    var minStock by remember(existing) {
        mutableStateOf(
            existing?.let { LkrMoney.formatQuantity(it.minStockMilli) } ?: "5"
        )
    }
    var selectedCategoryId by remember(existing, categories) {
        mutableStateOf(existing?.categoryId ?: categories.firstOrNull()?.id)
    }
    var selectedUnit by remember(existing) { mutableStateOf(existing?.unitType ?: UnitType.PCS) }
    var showBarcodeScanner by remember { mutableStateOf(false) }

    Dialog(onDismissRequest = onDismiss) {
        Surface(shape = MaterialTheme.shapes.large, color = MaterialTheme.colorScheme.surface) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .verticalScroll(rememberScrollState())
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Text(
                    text = if (existing == null) {
                        stringResource(R.string.products_new_cta)
                    } else {
                        stringResource(R.string.products_edit_title)
                    },
                    style = MaterialTheme.typography.headlineSmall
                )
                OutlinedTextField(
                    value = name,
                    onValueChange = { name = it },
                    singleLine = true,
                    label = { Text(stringResource(R.string.products_field_name)) },
                    modifier = Modifier.fillMaxWidth()
                )
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    OutlinedTextField(
                        value = barcode,
                        onValueChange = { barcode = it },
                        singleLine = true,
                        label = { Text(stringResource(R.string.products_field_barcode)) },
                        modifier = Modifier.weight(1f)
                    )
                    IconButton(
                        onClick = { showBarcodeScanner = true },
                        modifier = Modifier.sizeIn(minWidth = 48.dp, minHeight = 48.dp)
                    ) {
                        Icon(
                            imageVector = EssyIcons.Barcode,
                            contentDescription = stringResource(R.string.sell_scan_barcode)
                        )
                    }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = price,
                        onValueChange = { price = it },
                        singleLine = true,
                        label = { Text(stringResource(R.string.products_field_selling_price)) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        modifier = Modifier.weight(1f)
                    )
                    OutlinedTextField(
                        value = cost,
                        onValueChange = { cost = it },
                        singleLine = true,
                        label = { Text(stringResource(R.string.products_field_cost_price)) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        modifier = Modifier.weight(1f)
                    )
                }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (existing == null) {
                        OutlinedTextField(
                            value = stock,
                            onValueChange = { stock = it },
                            singleLine = true,
                            label = { Text(stringResource(R.string.products_field_opening_stock)) },
                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                            modifier = Modifier.weight(1f)
                        )
                    }
                    OutlinedTextField(
                        value = minStock,
                        onValueChange = { minStock = it },
                        singleLine = true,
                        label = { Text(stringResource(R.string.products_field_min_stock)) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        modifier = Modifier.weight(1f)
                    )
                }

                if (categories.isNotEmpty()) {
                    Text(
                        text = stringResource(R.string.products_field_category),
                        style = MaterialTheme.typography.labelLarge
                    )
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                        categories.forEach { cat ->
                            FilterChip(
                                selected = selectedCategoryId == cat.id,
                                onClick = { selectedCategoryId = cat.id },
                                modifier = Modifier.heightIn(min = 48.dp),
                                label = { Text(cat.name) }
                            )
                        }
                    }
                }

                FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    UnitType.entries.forEach { unit ->
                        FilterChip(
                            selected = selectedUnit == unit,
                            onClick = { selectedUnit = unit },
                            modifier = Modifier.heightIn(min = 48.dp),
                            label = { Text(unit.displayLabel) }
                        )
                    }
                }

                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedButton(
                        onClick = onDismiss,
                        modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                    ) { Text(stringResource(R.string.action_cancel)) }
                    Button(
                        onClick = {
                            onSave(name, barcode, selectedCategoryId, price, cost, stock, minStock, selectedUnit)
                        },
                        modifier = Modifier.weight(1f).heightIn(min = 48.dp)
                    ) { Text(stringResource(R.string.action_save)) }
                }
            }
        }
    }

    if (showBarcodeScanner) {
        BarcodeScannerDialog(
            onDismiss = { showBarcodeScanner = false },
            onBarcodeDetected = { detected ->
                barcode = detected
                showBarcodeScanner = false
            }
        )
    }
}
