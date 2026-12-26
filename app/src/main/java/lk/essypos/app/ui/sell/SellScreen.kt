package lk.essypos.app.ui.sell

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.sizeIn
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import lk.essypos.app.R
import lk.essypos.app.core.common.LkrMoney
import lk.essypos.app.core.designsystem.EssyIcons
import lk.essypos.app.core.designsystem.LocalEssyColors
import lk.essypos.app.domain.model.CartLineItem
import lk.essypos.app.domain.model.CategorySummary
import lk.essypos.app.domain.model.CompletedSaleReceipt
import lk.essypos.app.domain.model.ProductItem
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.ui.barcode.BarcodeScannerDialog
import androidx.compose.material3.AlertDialog
import androidx.compose.ui.text.input.KeyboardType

@Composable
fun SellRoute(
    viewModel: SellViewModel = hiltViewModel()
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    SellScreen(
        state = state,
        onSearchQueryChanged = viewModel::onSearchQueryChanged,
        onClearSearch = viewModel::onClearSearch,
        onSelectFrequent = viewModel::onSelectFrequentFilter,
        onSelectAllProducts = viewModel::onSelectAllProductsFilter,
        onSelectCategory = viewModel::onSelectCategory,
        onProductTapped = viewModel::onProductTapped,
        onOpenBarcodeScanner = viewModel::onOpenBarcodeScanner,
        onDismissBarcodeScanner = viewModel::onDismissBarcodeScanner,
        onBarcodeSubmitted = viewModel::onBarcodeSubmitted,
        onIncrementCartItem = viewModel::onIncrementCartItem,
        onDecrementCartItem = viewModel::onDecrementCartItem,
        onRemoveCartItem = viewModel::onRemoveCartItem,
        onOpenQuickQuantity = viewModel::onOpenQuickQuantity,
        onQuickQuantityKey = viewModel::onQuickQuantityKey,
        onConfirmQuickQuantity = viewModel::onConfirmQuickQuantity,
        onDismissQuickQuantity = viewModel::onDismissQuickQuantity,
        onOpenDiscountPad = viewModel::onOpenDiscountPad,
        onDiscountKey = viewModel::onDiscountKey,
        onConfirmDiscount = viewModel::onConfirmDiscount,
        onDismissDiscountPad = viewModel::onDismissDiscountPad,
        onClearCart = viewModel::onClearCart,
        onToggleMobileCartSheet = viewModel::onToggleMobileCartSheet,
        onOpenCheckout = viewModel::onOpenCheckout,
        onDismissCheckout = viewModel::onDismissCheckout,
        onSelectExactCash = viewModel::onSelectExactCash,
        onSelectQuickDenomination = viewModel::onSelectQuickDenomination,
        onCheckoutCashKey = viewModel::onCheckoutCashKey,
        onConfirmCashSale = viewModel::onConfirmCashSale,
        onStartNextCustomer = viewModel::onStartNextCustomer,
        onDismissBanner = viewModel::onDismissStatusBanner,
        onStartCreateProductFromScan = viewModel::onStartCreateProductFromScan,
        onDismissUnmatchedBarcode = viewModel::onDismissUnmatchedBarcode,
        onSaveProductFromScan = viewModel::onSaveProductFromScan
    )
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SellScreen(
    state: SellUiState,
    onSearchQueryChanged: (String) -> Unit,
    onClearSearch: () -> Unit,
    onSelectFrequent: () -> Unit,
    onSelectAllProducts: () -> Unit,
    onSelectCategory: (String) -> Unit,
    onProductTapped: (ProductItem) -> Unit,
    onOpenBarcodeScanner: () -> Unit,
    onDismissBarcodeScanner: () -> Unit,
    onBarcodeSubmitted: (String) -> Unit,
    onIncrementCartItem: (CartLineItem) -> Unit,
    onDecrementCartItem: (CartLineItem) -> Unit,
    onRemoveCartItem: (String) -> Unit,
    onOpenQuickQuantity: (CartLineItem) -> Unit,
    onQuickQuantityKey: (String) -> Unit,
    onConfirmQuickQuantity: () -> Unit,
    onDismissQuickQuantity: () -> Unit,
    onOpenDiscountPad: () -> Unit,
    onDiscountKey: (String) -> Unit,
    onConfirmDiscount: () -> Unit,
    onDismissDiscountPad: () -> Unit,
    onClearCart: () -> Unit,
    onToggleMobileCartSheet: (Boolean) -> Unit,
    onOpenCheckout: () -> Unit,
    onDismissCheckout: () -> Unit,
    onSelectExactCash: () -> Unit,
    onSelectQuickDenomination: (Long) -> Unit,
    onCheckoutCashKey: (String) -> Unit,
    onConfirmCashSale: () -> Unit,
    onStartNextCustomer: () -> Unit,
    onDismissBanner: () -> Unit,
    onStartCreateProductFromScan: () -> Unit = {},
    onDismissUnmatchedBarcode: () -> Unit = {},
    onSaveProductFromScan: (String, String, String?, String, String, UnitType) -> Unit = { _, _, _, _, _, _ -> }
) {
    BoxWithConstraints(modifier = Modifier.fillMaxSize()) {
        val isTwoPane = maxWidth >= 600.dp

        if (isTwoPane) {
            Row(modifier = Modifier.fillMaxSize()) {
                Column(
                    modifier = Modifier
                        .weight(0.58f)
                        .fillMaxHeight()
                ) {
                    SellTopHeader(
                        cashierName = state.activeCashier?.fullName ?: stringResource(R.string.sell_default_counter),
                        pendingSyncCount = state.pendingSyncCount
                    )
                    StatusBannerIfPresent(
                        message = state.statusBannerMessage,
                        onDismiss = onDismissBanner
                    )
                    SearchAndScanBar(
                        searchQuery = state.searchQuery,
                        onSearchQueryChanged = onSearchQueryChanged,
                        onClearSearch = onClearSearch,
                        onOpenBarcodeScanner = onOpenBarcodeScanner
                    )
                    CategoryFilterStrip(
                        categories = state.categories,
                        selectedCategoryId = state.selectedCategoryId,
                        preferFrequent = state.preferFrequent,
                        onSelectFrequent = onSelectFrequent,
                        onSelectAllProducts = onSelectAllProducts,
                        onSelectCategory = onSelectCategory
                    )
                    ProductCatalogList(
                        products = state.products,
                        cartQuantities = state.cartQuantitiesByProductId,
                        onProductTapped = onProductTapped,
                        modifier = Modifier.weight(1f)
                    )
                }

                Surface(
                    modifier = Modifier
                        .weight(0.42f)
                        .fillMaxHeight(),
                    color = MaterialTheme.colorScheme.surface,
                    tonalElevation = 1.dp
                ) {
                    CartPanelContent(
                        cartItems = state.cartItems,
                        subtotalCents = state.subtotalCents,
                        discountCents = state.discountCents,
                        totalCents = state.totalCents,
                        canCheckout = state.canCheckout,
                        onIncrementItem = onIncrementCartItem,
                        onDecrementItem = onDecrementCartItem,
                        onRemoveItem = onRemoveCartItem,
                        onOpenQuickQuantity = onOpenQuickQuantity,
                        onOpenDiscountPad = onOpenDiscountPad,
                        onClearCart = onClearCart,
                        onOpenCheckout = onOpenCheckout
                    )
                }
            }
        } else {
            Column(modifier = Modifier.fillMaxSize()) {
                SellTopHeader(
                    cashierName = state.activeCashier?.fullName ?: "Counter",
                    pendingSyncCount = state.pendingSyncCount
                )
                StatusBannerIfPresent(
                    message = state.statusBannerMessage,
                    onDismiss = onDismissBanner
                )
                SearchAndScanBar(
                    searchQuery = state.searchQuery,
                    onSearchQueryChanged = onSearchQueryChanged,
                    onClearSearch = onClearSearch,
                    onOpenBarcodeScanner = onOpenBarcodeScanner
                )
                CategoryFilterStrip(
                    categories = state.categories,
                    selectedCategoryId = state.selectedCategoryId,
                    preferFrequent = state.preferFrequent,
                    onSelectFrequent = onSelectFrequent,
                    onSelectAllProducts = onSelectAllProducts,
                    onSelectCategory = onSelectCategory
                )
                ProductCatalogList(
                    products = state.products,
                    cartQuantities = state.cartQuantitiesByProductId,
                    onProductTapped = onProductTapped,
                    modifier = Modifier.weight(1f)
                )
                CompactCartCheckoutDock(
                    cartItems = state.cartItems,
                    subtotalCents = state.subtotalCents,
                    discountCents = state.discountCents,
                    totalCents = state.totalCents,
                    canCheckout = state.canCheckout,
                    onIncrementLastOrItem = onIncrementCartItem,
                    onDecrementItem = onDecrementCartItem,
                    onOpenQuickQuantity = onOpenQuickQuantity,
                    onOpenCartSheet = { onToggleMobileCartSheet(true) },
                    onOpenCheckout = onOpenCheckout
                )
            }

            if (state.isMobileCartSheetOpen) {
                ModalBottomSheet(
                    onDismissRequest = { onToggleMobileCartSheet(false) },
                    containerColor = MaterialTheme.colorScheme.surface
                ) {
                    CartPanelContent(
                        cartItems = state.cartItems,
                        subtotalCents = state.subtotalCents,
                        discountCents = state.discountCents,
                        totalCents = state.totalCents,
                        canCheckout = state.canCheckout,
                        onIncrementItem = onIncrementCartItem,
                        onDecrementItem = onDecrementCartItem,
                        onRemoveItem = onRemoveCartItem,
                        onOpenQuickQuantity = onOpenQuickQuantity,
                        onOpenDiscountPad = onOpenDiscountPad,
                        onClearCart = onClearCart,
                        onOpenCheckout = onOpenCheckout,
                        modifier = Modifier.heightIn(max = 520.dp)
                    )
                }
            }
        }
    }

    if (state.isBarcodeEntryOpen) {
        BarcodeScannerDialog(
            onDismiss = onDismissBarcodeScanner,
            onBarcodeDetected = onBarcodeSubmitted
        )
    }

    state.unmatchedScannedBarcode?.let { unknownCode ->
        if (state.isCreateFromScanOpen) {
            QuickCreateScannedProductDialog(
                barcode = unknownCode,
                categories = state.categories,
                onDismiss = onDismissUnmatchedBarcode,
                onSave = onSaveProductFromScan
            )
        } else {
            AlertDialog(
                onDismissRequest = onDismissUnmatchedBarcode,
                title = { Text(stringResource(R.string.scanner_unknown_title)) },
                text = { Text(stringResource(R.string.scanner_unknown_message, unknownCode)) },
                confirmButton = {
                    Button(
                        onClick = onStartCreateProductFromScan,
                        modifier = Modifier
                            .heightIn(min = 48.dp)
                            .testTag("scanner_create_product_button")
                    ) {
                        Text(stringResource(R.string.scanner_create_product_cta))
                    }
                },
                dismissButton = {
                    TextButton(
                        onClick = onDismissUnmatchedBarcode,
                        modifier = Modifier.heightIn(min = 48.dp)
                    ) {
                        Text(stringResource(R.string.backup_cancel))
                    }
                }
            )
        }
    }

    state.quickQuantityTarget?.let { target ->
        QuickQuantityDialog(
            target = target,
            onKeyClick = onQuickQuantityKey,
            onConfirm = onConfirmQuickQuantity,
            onDismiss = onDismissQuickQuantity
        )
    }

    if (state.isDiscountPadOpen) {
        DiscountKeypadDialog(
            inputBuffer = state.discountInputBuffer,
            subtotalCents = state.subtotalCents,
            onKeyClick = onDiscountKey,
            onConfirm = onConfirmDiscount,
            onDismiss = onDismissDiscountPad
        )
    }

    state.checkoutState?.let { checkout ->
        CashCheckoutDialog(
            totalDueCents = state.totalCents,
            discountCents = state.discountCents,
            itemCount = state.cartItems.size,
            checkout = checkout,
            onSelectExactCash = onSelectExactCash,
            onSelectQuickDenomination = onSelectQuickDenomination,
            onKeyClick = onCheckoutCashKey,
            onConfirmSale = onConfirmCashSale,
            onDismiss = onDismissCheckout
        )
    }

    state.completedReceipt?.let { receipt ->
        ReceiptConfirmationDialog(
            receipt = receipt,
            onNextCustomer = onStartNextCustomer
        )
    }
}

@Composable
private fun SellTopHeader(
    cashierName: String,
    pendingSyncCount: Int
) {
    val extendedColors = LocalEssyColors.current
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(MaterialTheme.colorScheme.surface)
            .padding(horizontal = 12.dp, vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = stringResource(R.string.sell_header_title),
                style = MaterialTheme.typography.titleSmall,
                color = MaterialTheme.colorScheme.primary
            )
            Text(
                text = cashierName,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }

        val statusLabel = if (pendingSyncCount > 0) {
            stringResource(R.string.status_pending_sync, pendingSyncCount)
        } else {
            stringResource(R.string.status_offline_ready)
        }
        Box(
            modifier = Modifier
                .clip(MaterialTheme.shapes.extraSmall)
                .background(extendedColors.successContainer)
                .padding(horizontal = 8.dp, vertical = 4.dp)
        ) {
            Text(
                text = statusLabel,
                style = MaterialTheme.typography.labelSmall,
                color = extendedColors.onSuccessContainer
            )
        }
    }
}

@Composable
private fun StatusBannerIfPresent(
    message: String?,
    onDismiss: () -> Unit
) {
    if (message == null) return
    val extended = LocalEssyColors.current
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(extended.warningContainer)
            .padding(horizontal = 12.dp, vertical = 6.dp)
            .testTag("sell_status_banner"),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(
            text = message,
            style = MaterialTheme.typography.bodyMedium,
            color = extended.onWarningContainer,
            modifier = Modifier.weight(1f)
        )
        IconButton(
            onClick = onDismiss,
            modifier = Modifier.sizeIn(minWidth = 48.dp, minHeight = 48.dp)
        ) {
            Icon(
                imageVector = EssyIcons.Close,
                contentDescription = "Dismiss message",
                tint = extended.onWarningContainer
            )
        }
    }
}

@Composable
private fun SearchAndScanBar(
    searchQuery: String,
    onSearchQueryChanged: (String) -> Unit,
    onClearSearch: () -> Unit,
    onOpenBarcodeScanner: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 12.dp, vertical = 6.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        OutlinedTextField(
            value = searchQuery,
            onValueChange = onSearchQueryChanged,
            modifier = Modifier
                .weight(1f)
                .testTag("sell_search_input"),
            singleLine = true,
            placeholder = {
                Text(
                    text = stringResource(R.string.sell_search_placeholder),
                    style = MaterialTheme.typography.bodyMedium
                )
            },
            leadingIcon = {
                Icon(imageVector = EssyIcons.Search, contentDescription = null)
            },
            trailingIcon = {
                if (searchQuery.isNotEmpty()) {
                    IconButton(
                        onClick = onClearSearch,
                        modifier = Modifier.sizeIn(minWidth = 48.dp, minHeight = 48.dp)
                    ) {
                        Icon(imageVector = EssyIcons.Close, contentDescription = "Clear search")
                    }
                }
            },
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
            shape = MaterialTheme.shapes.small
        )

        FilledTonalButton(
            onClick = onOpenBarcodeScanner,
            modifier = Modifier
                .heightIn(min = 54.dp)
                .testTag("sell_barcode_button"),
            shape = MaterialTheme.shapes.small,
            contentPadding = PaddingValues(horizontal = 14.dp)
        ) {
            Icon(imageVector = EssyIcons.Barcode, contentDescription = stringResource(R.string.sell_scan_barcode))
            Spacer(modifier = Modifier.width(6.dp))
            Text(text = stringResource(R.string.sell_scan_barcode), style = MaterialTheme.typography.labelLarge)
        }
    }
}

@Composable
private fun CategoryFilterStrip(
    categories: List<CategorySummary>,
    selectedCategoryId: String?,
    preferFrequent: Boolean,
    onSelectFrequent: () -> Unit,
    onSelectAllProducts: () -> Unit,
    onSelectCategory: (String) -> Unit
) {
    LazyRow(
        modifier = Modifier.fillMaxWidth(),
        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 2.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        item(key = "filter_frequent") {
            FilterChip(
                selected = selectedCategoryId == null && preferFrequent,
                onClick = onSelectFrequent,
                modifier = Modifier.heightIn(min = 48.dp),
                label = { Text(text = stringResource(R.string.sell_filter_frequent)) }
            )
        }
        item(key = "filter_all") {
            FilterChip(
                selected = selectedCategoryId == null && !preferFrequent,
                onClick = onSelectAllProducts,
                modifier = Modifier.heightIn(min = 48.dp),
                label = { Text(text = stringResource(R.string.sell_filter_all)) }
            )
        }
        items(items = categories, key = { it.id }) { category ->
            FilterChip(
                selected = selectedCategoryId == category.id,
                onClick = { onSelectCategory(category.id) },
                modifier = Modifier.heightIn(min = 48.dp),
                label = { Text(text = category.name) }
            )
        }
    }
}

@Composable
private fun ProductCatalogList(
    products: List<ProductItem>,
    cartQuantities: Map<String, Long>,
    onProductTapped: (ProductItem) -> Unit,
    modifier: Modifier = Modifier
) {
    if (products.isEmpty()) {
        Box(
            modifier = modifier
                .fillMaxWidth()
                .padding(24.dp),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = stringResource(R.string.sell_empty_catalog),
                style = MaterialTheme.typography.bodyLarge,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
        return
    }

    LazyColumn(
        modifier = modifier
            .fillMaxWidth()
            .testTag("sell_product_list"),
        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 6.dp),
        verticalArrangement = Arrangement.spacedBy(6.dp)
    ) {
        items(
            items = products,
            key = { it.id },
            contentType = { "product_row" }
        ) { product ->
            ProductBillingRow(
                product = product,
                quantityInCartMilli = cartQuantities[product.id] ?: 0L,
                onClick = { onProductTapped(product) }
            )
        }
    }
}

@Composable
private fun ProductBillingRow(
    product: ProductItem,
    quantityInCartMilli: Long,
    onClick: () -> Unit
) {
    val extendedColors = LocalEssyColors.current
    val inCart = quantityInCartMilli > 0L
    val borderColor = if (inCart) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.outlineVariant
    val containerColor = if (inCart) {
        MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.35f)
    } else {
        MaterialTheme.colorScheme.surface
    }

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .heightIn(min = 64.dp)
            .clip(MaterialTheme.shapes.medium)
            .background(containerColor)
            .border(width = if (inCart) 1.5.dp else 1.dp, color = borderColor, shape = MaterialTheme.shapes.medium)
            .clickable(role = Role.Button, onClick = onClick)
            .padding(horizontal = 12.dp, vertical = 10.dp)
            .testTag("product_row_${product.id}"),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = product.name,
                style = MaterialTheme.typography.titleMedium,
                color = MaterialTheme.colorScheme.onSurface,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis
            )
            Spacer(modifier = Modifier.height(2.dp))
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                val stockText = stringResource(
                    R.string.sell_stock_left,
                    LkrMoney.formatQuantity(product.currentStockMilli),
                    product.unitType.displayLabel
                )
                Text(
                    text = stockText,
                    style = MaterialTheme.typography.bodyMedium,
                    color = when {
                        product.isOutOfStock -> MaterialTheme.colorScheme.error
                        product.isLowStock -> extendedColors.warning
                        else -> MaterialTheme.colorScheme.onSurfaceVariant
                    }
                )
                if (product.isOutOfStock) {
                    StockStatusPill(
                        label = stringResource(R.string.sell_out_of_stock),
                        bg = MaterialTheme.colorScheme.errorContainer,
                        fg = MaterialTheme.colorScheme.onErrorContainer
                    )
                } else if (product.isLowStock) {
                    StockStatusPill(
                        label = stringResource(R.string.sell_low_stock),
                        bg = extendedColors.warningContainer,
                        fg = extendedColors.onWarningContainer
                    )
                }
            }
        }

        Spacer(modifier = Modifier.width(8.dp))

        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Column(horizontalAlignment = Alignment.End) {
                Text(
                    text = LkrMoney.format(product.sellingPriceCents),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.primary
                )
                Text(
                    text = stringResource(R.string.sell_price_per_unit, product.unitType.displayLabel),
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            if (inCart) {
                Box(
                    modifier = Modifier
                        .sizeIn(minWidth = 36.dp, minHeight = 36.dp)
                        .clip(MaterialTheme.shapes.small)
                        .background(MaterialTheme.colorScheme.primary)
                        .padding(horizontal = 8.dp, vertical = 6.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = "×${LkrMoney.formatQuantity(quantityInCartMilli)}",
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onPrimary
                    )
                }
            }
        }
    }
}

@Composable
private fun StockStatusPill(
    label: String,
    bg: androidx.compose.ui.graphics.Color,
    fg: androidx.compose.ui.graphics.Color
) {
    Box(
        modifier = Modifier
            .clip(MaterialTheme.shapes.extraSmall)
            .background(bg)
            .padding(horizontal = 6.dp, vertical = 2.dp)
    ) {
        Text(text = label, style = MaterialTheme.typography.labelSmall, color = fg)
    }
}

/**
 * Compact portrait dock: shows the most recent cart item with direct - / [Qty] / + controls
 * plus a full-width sticky Checkout CTA and Cart Drawer button so a cashier can complete
 * 1-item or multi-item sales without extra screen transitions!
 */
@Composable
private fun CompactCartCheckoutDock(
    cartItems: List<CartLineItem>,
    subtotalCents: Long,
    discountCents: Long,
    totalCents: Long,
    canCheckout: Boolean,
    onIncrementLastOrItem: (CartLineItem) -> Unit,
    onDecrementItem: (CartLineItem) -> Unit,
    onOpenQuickQuantity: (CartLineItem) -> Unit,
    onOpenCartSheet: () -> Unit,
    onOpenCheckout: () -> Unit
) {
    Surface(
        color = MaterialTheme.colorScheme.surface,
        shadowElevation = 6.dp
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 12.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            val activeItem = cartItems.lastOrNull()
            if (activeItem != null) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = activeItem.name,
                            style = MaterialTheme.typography.titleSmall,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                        Text(
                            text = if (discountCents > 0L) {
                                "${LkrMoney.format(activeItem.lineTotalCents)} • Disc -${LkrMoney.format(discountCents)}"
                            } else {
                                LkrMoney.format(activeItem.lineTotalCents)
                            },
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    InlineQuantityStepper(
                        item = activeItem,
                        onDecrement = { onDecrementItem(activeItem) },
                        onTapQuantity = { onOpenQuickQuantity(activeItem) },
                        onIncrement = { onIncrementLastOrItem(activeItem) }
                    )
                }
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                OutlinedButton(
                    onClick = onOpenCartSheet,
                    enabled = cartItems.isNotEmpty(),
                    modifier = Modifier
                        .heightIn(min = 54.dp)
                        .testTag("sell_open_cart_sheet"),
                    shape = MaterialTheme.shapes.small
                ) {
                    Text(
                        text = stringResource(R.string.sell_view_cart_cta, cartItems.size),
                        style = MaterialTheme.typography.labelLarge
                    )
                }

                Button(
                    onClick = onOpenCheckout,
                    enabled = canCheckout,
                    modifier = Modifier
                        .weight(1f)
                        .heightIn(min = 54.dp)
                        .testTag("sell_primary_checkout_button"),
                    shape = MaterialTheme.shapes.small
                ) {
                    val label = if (canCheckout) {
                        stringResource(R.string.sell_checkout_cta, LkrMoney.format(totalCents))
                    } else {
                        stringResource(R.string.sell_tap_items_prompt, LkrMoney.format(subtotalCents))
                    }
                    Text(
                        text = label,
                        style = MaterialTheme.typography.titleMedium,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                }
            }
        }
    }
}

@Composable
private fun CartPanelContent(
    cartItems: List<CartLineItem>,
    subtotalCents: Long,
    discountCents: Long,
    totalCents: Long,
    canCheckout: Boolean,
    onIncrementItem: (CartLineItem) -> Unit,
    onDecrementItem: (CartLineItem) -> Unit,
    onRemoveItem: (String) -> Unit,
    onOpenQuickQuantity: (CartLineItem) -> Unit,
    onOpenDiscountPad: () -> Unit,
    onClearCart: () -> Unit,
    onOpenCheckout: () -> Unit,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .padding(12.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Text(
                text = "${stringResource(R.string.sell_cart_title)} (${cartItems.size})",
                style = MaterialTheme.typography.headlineSmall
            )
            if (cartItems.isNotEmpty()) {
                TextButton(
                    onClick = onClearCart,
                    modifier = Modifier.heightIn(min = 48.dp)
                ) {
                    Text(
                        text = stringResource(R.string.sell_clear_cart),
                        color = MaterialTheme.colorScheme.error,
                        style = MaterialTheme.typography.labelLarge
                    )
                }
            }
        }

        HorizontalDivider(modifier = Modifier.padding(vertical = 4.dp))

        if (cartItems.isEmpty()) {
            Box(
                modifier = Modifier
                    .weight(1f, fill = false)
                    .fillMaxWidth()
                    .padding(vertical = 32.dp),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = stringResource(R.string.sell_cart_empty),
                    style = MaterialTheme.typography.bodyLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        } else {
            LazyColumn(
                modifier = Modifier
                    .weight(1f, fill = false)
                    .fillMaxWidth()
                    .testTag("sell_cart_list"),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(items = cartItems, key = { it.productId }) { item ->
                    CartLineRow(
                        item = item,
                        onIncrement = { onIncrementItem(item) },
                        onDecrement = { onDecrementItem(item) },
                        onTapQuantity = { onOpenQuickQuantity(item) },
                        onRemove = { onRemoveItem(item.productId) }
                    )
                }
            }
        }

        HorizontalDivider(modifier = Modifier.padding(vertical = 8.dp))

        SummaryKeyValueRow(
            label = stringResource(R.string.sell_subtotal),
            value = LkrMoney.format(subtotalCents)
        )
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            TextButton(
                onClick = onOpenDiscountPad,
                enabled = cartItems.isNotEmpty(),
                modifier = Modifier
                    .heightIn(min = 48.dp)
                    .testTag("sell_discount_button"),
                contentPadding = PaddingValues(horizontal = 4.dp)
            ) {
                Text(
                    text = if (discountCents > 0L) {
                        stringResource(R.string.sell_edit_discount)
                    } else {
                        stringResource(R.string.sell_add_discount)
                    },
                    style = MaterialTheme.typography.labelLarge
                )
            }
            Text(
                text = if (discountCents > 0L) "-${LkrMoney.format(discountCents)}" else "Rs. 0.00",
                style = MaterialTheme.typography.titleSmall,
                color = if (discountCents > 0L) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant
            )
        }

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 4.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Text(text = stringResource(R.string.sell_total), style = MaterialTheme.typography.headlineSmall)
            Text(
                text = LkrMoney.format(totalCents),
                style = MaterialTheme.typography.headlineSmall,
                color = MaterialTheme.colorScheme.primary,
                modifier = Modifier.testTag("sell_cart_total_text")
            )
        }

        Spacer(modifier = Modifier.height(8.dp))

        Button(
            onClick = onOpenCheckout,
            enabled = canCheckout,
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = 56.dp)
                .testTag("cart_panel_checkout_button"),
            shape = MaterialTheme.shapes.small
        ) {
            Text(
                text = stringResource(R.string.sell_checkout_cta, LkrMoney.format(totalCents)),
                style = MaterialTheme.typography.titleMedium
            )
        }
    }
}

@Composable
private fun CartLineRow(
    item: CartLineItem,
    onIncrement: () -> Unit,
    onDecrement: () -> Unit,
    onTapQuantity: () -> Unit,
    onRemove: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(MaterialTheme.shapes.small)
            .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.45f))
            .padding(8.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = item.name,
                    style = MaterialTheme.typography.titleSmall,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
                Text(
                    text = "${LkrMoney.format(item.unitPriceCents)} / ${item.unitType.displayLabel}",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            IconButton(
                onClick = onRemove,
                modifier = Modifier
                    .sizeIn(minWidth = 48.dp, minHeight = 48.dp)
                    .testTag("cart_remove_${item.productId}")
            ) {
                Icon(
                    imageVector = EssyIcons.Delete,
                    contentDescription = "Remove ${item.name}",
                    tint = MaterialTheme.colorScheme.error
                )
            }
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            InlineQuantityStepper(
                item = item,
                onDecrement = onDecrement,
                onTapQuantity = onTapQuantity,
                onIncrement = onIncrement
            )
            Text(
                text = LkrMoney.format(item.lineTotalCents),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )
        }
    }
}

@Composable
private fun InlineQuantityStepper(
    item: CartLineItem,
    onDecrement: () -> Unit,
    onTapQuantity: () -> Unit,
    onIncrement: () -> Unit
) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(4.dp)
    ) {
        FilledTonalButton(
            onClick = onDecrement,
            modifier = Modifier
                .sizeIn(minWidth = 48.dp, minHeight = 48.dp)
                .testTag("qty_dec_${item.productId}"),
            contentPadding = PaddingValues(0.dp),
            shape = MaterialTheme.shapes.small
        ) {
            Icon(imageVector = EssyIcons.Minus, contentDescription = "Decrease quantity")
        }

        OutlinedButton(
            onClick = onTapQuantity,
            modifier = Modifier
                .sizeIn(minWidth = 64.dp, minHeight = 48.dp)
                .testTag("qty_edit_${item.productId}"),
            contentPadding = PaddingValues(horizontal = 10.dp),
            shape = MaterialTheme.shapes.small
        ) {
            Text(
                text = "${LkrMoney.formatQuantity(item.quantityMilli)} ${item.unitType.displayLabel}",
                style = MaterialTheme.typography.labelLarge
            )
        }

        FilledTonalButton(
            onClick = onIncrement,
            modifier = Modifier
                .sizeIn(minWidth = 48.dp, minHeight = 48.dp)
                .testTag("qty_inc_${item.productId}"),
            contentPadding = PaddingValues(0.dp),
            shape = MaterialTheme.shapes.small
        ) {
            Icon(imageVector = EssyIcons.Plus, contentDescription = "Increase quantity")
        }
    }
}

@Composable
private fun SummaryKeyValueRow(label: String, value: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 2.dp),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.bodyLarge,
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )
        Text(
            text = value,
            style = MaterialTheme.typography.titleSmall
        )
    }
}

@Composable
private fun QuickQuantityDialog(
    target: QuickQuantityTarget,
    onKeyClick: (String) -> Unit,
    onConfirm: () -> Unit,
    onDismiss: () -> Unit
) {
    Dialog(onDismissRequest = onDismiss) {
        Surface(
            shape = MaterialTheme.shapes.large,
            color = MaterialTheme.colorScheme.surface
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text(text = target.productName, style = MaterialTheme.typography.headlineSmall)
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(MaterialTheme.shapes.small)
                        .background(MaterialTheme.colorScheme.surfaceVariant)
                        .padding(14.dp),
                    contentAlignment = Alignment.CenterEnd
                ) {
                    val display = if (target.inputBuffer.isEmpty()) "0" else target.inputBuffer
                    Text(
                        text = "$display ${target.unitLabel}",
                        style = MaterialTheme.typography.displaySmall,
                        modifier = Modifier.testTag("quick_qty_display")
                    )
                }

                TouchNumericKeypad(
                    allowDecimal = target.allowsDecimal,
                    onKeyClick = onKeyClick,
                    tagPrefix = "qty_pad"
                )

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    OutlinedButton(
                        onClick = onDismiss,
                        modifier = Modifier
                            .weight(1f)
                            .heightIn(min = 52.dp),
                        shape = MaterialTheme.shapes.small
                    ) {
                        Text(stringResource(R.string.action_cancel))
                    }
                    Button(
                        onClick = onConfirm,
                        modifier = Modifier
                            .weight(1f)
                            .heightIn(min = 52.dp)
                            .testTag("quick_qty_confirm"),
                        shape = MaterialTheme.shapes.small
                    ) {
                        Text(stringResource(R.string.sell_set_quantity))
                    }
                }
            }
        }
    }
}

@Composable
private fun DiscountKeypadDialog(
    inputBuffer: String,
    subtotalCents: Long,
    onKeyClick: (String) -> Unit,
    onConfirm: () -> Unit,
    onDismiss: () -> Unit
) {
    Dialog(onDismissRequest = onDismiss) {
        Surface(
            shape = MaterialTheme.shapes.large,
            color = MaterialTheme.colorScheme.surface
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text(
                    text = stringResource(R.string.sell_discount_dialog_title),
                    style = MaterialTheme.typography.headlineSmall
                )
                Text(
                    text = stringResource(R.string.sell_discount_max_subtotal, LkrMoney.format(subtotalCents)),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(MaterialTheme.shapes.small)
                        .background(MaterialTheme.colorScheme.surfaceVariant)
                        .padding(14.dp),
                    contentAlignment = Alignment.CenterEnd
                ) {
                    val display = if (inputBuffer.isEmpty()) "0" else inputBuffer
                    Text(
                        text = "Rs. $display",
                        style = MaterialTheme.typography.displaySmall
                    )
                }

                TouchNumericKeypad(
                    allowDecimal = true,
                    onKeyClick = onKeyClick,
                    tagPrefix = "discount_pad"
                )

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    OutlinedButton(
                        onClick = onDismiss,
                        modifier = Modifier
                            .weight(1f)
                            .heightIn(min = 52.dp),
                        shape = MaterialTheme.shapes.small
                    ) {
                        Text(stringResource(R.string.action_cancel))
                    }
                    Button(
                        onClick = onConfirm,
                        modifier = Modifier
                            .weight(1f)
                            .heightIn(min = 52.dp)
                            .testTag("discount_confirm"),
                        shape = MaterialTheme.shapes.small
                    ) {
                        Text(stringResource(R.string.action_apply))
                    }
                }
            }
        }
    }
}

@Composable
private fun QuickCreateScannedProductDialog(
    barcode: String,
    categories: List<CategorySummary>,
    onDismiss: () -> Unit,
    onSave: (String, String, String?, String, String, UnitType) -> Unit
) {
    var name by remember { mutableStateOf("") }
    var price by remember { mutableStateOf("") }
    var openingStock by remember { mutableStateOf("10") }
    var unit by remember { mutableStateOf(UnitType.PCS) }
    val defaultCatId = categories.firstOrNull()?.id

    Dialog(onDismissRequest = onDismiss) {
        Surface(
            shape = MaterialTheme.shapes.large,
            color = MaterialTheme.colorScheme.surface
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Text(
                    text = stringResource(R.string.scanner_create_product_cta),
                    style = MaterialTheme.typography.headlineSmall
                )
                Text(
                    text = "Barcode: $barcode",
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.primary
                )
                OutlinedTextField(
                    value = name,
                    onValueChange = { name = it },
                    singleLine = true,
                    label = { Text(stringResource(R.string.products_field_name)) },
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("scan_create_name_input")
                )
                OutlinedTextField(
                    value = price,
                    onValueChange = { price = it },
                    singleLine = true,
                    label = { Text(stringResource(R.string.products_field_selling_price)) },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("scan_create_price_input")
                )
                OutlinedTextField(
                    value = openingStock,
                    onValueChange = { openingStock = it },
                    singleLine = true,
                    label = { Text(stringResource(R.string.products_field_opening_stock)) },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                    modifier = Modifier.fillMaxWidth()
                )
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    listOf(UnitType.PCS, UnitType.PACK, UnitType.KG, UnitType.L).forEach { candidate ->
                        FilterChip(
                            selected = unit == candidate,
                            onClick = { unit = candidate },
                            modifier = Modifier.heightIn(min = 48.dp),
                            label = { Text(candidate.displayLabel) }
                        )
                    }
                }
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    OutlinedButton(
                        onClick = onDismiss,
                        modifier = Modifier
                            .weight(1f)
                            .heightIn(min = 48.dp)
                    ) {
                        Text(stringResource(R.string.backup_cancel))
                    }
                    Button(
                        onClick = { onSave(name, barcode, defaultCatId, price, openingStock, unit) },
                        enabled = name.isNotBlank() && price.isNotBlank(),
                        modifier = Modifier
                            .weight(1f)
                            .heightIn(min = 48.dp)
                            .testTag("scan_create_save_button")
                    ) {
                        Text(stringResource(R.string.scanner_save_and_add))
                    }
                }
            }
        }
    }
}

@Composable
private fun CashCheckoutDialog(
    totalDueCents: Long,
    discountCents: Long,
    itemCount: Int,
    checkout: CheckoutDialogState,
    onSelectExactCash: () -> Unit,
    onSelectQuickDenomination: (Long) -> Unit,
    onKeyClick: (String) -> Unit,
    onConfirmSale: () -> Unit,
    onDismiss: () -> Unit
) {
    val extendedColors = LocalEssyColors.current
    val differenceCents = checkout.cashReceivedCents - totalDueCents
    val isSufficient = differenceCents >= 0L
    val quickNotes = listOf(100L, 500L, 1_000L, 2_000L, 5_000L)

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false)
    ) {
        Surface(
            modifier = Modifier
                .fillMaxWidth(0.95f)
                .fillMaxHeight(0.94f)
                .padding(vertical = 8.dp),
            shape = MaterialTheme.shapes.large,
            color = MaterialTheme.colorScheme.surface
        ) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(14.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Column(
                    modifier = Modifier
                        .weight(1f)
                        .verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Text(
                            text = stringResource(
                                R.string.checkout_items_count,
                                stringResource(R.string.checkout_title),
                                itemCount
                            ),
                            style = MaterialTheme.typography.headlineSmall
                        )
                        IconButton(
                            onClick = onDismiss,
                            enabled = !checkout.isSubmitting,
                            modifier = Modifier.sizeIn(minWidth = 48.dp, minHeight = 48.dp)
                        ) {
                            Icon(imageVector = EssyIcons.Close, contentDescription = "Close checkout")
                        }
                    }

                    // Total Due Box
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(MaterialTheme.shapes.medium)
                            .background(MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.5f))
                            .padding(10.dp)
                    ) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text(
                                text = stringResource(R.string.checkout_total_due),
                                style = MaterialTheme.typography.labelLarge
                            )
                            if (discountCents > 0L) {
                                Text(
                                    text = stringResource(R.string.checkout_discount_applied, LkrMoney.format(discountCents)),
                                    style = MaterialTheme.typography.labelLarge,
                                    color = MaterialTheme.colorScheme.primary
                                )
                            }
                        }
                        Text(
                            text = LkrMoney.format(totalDueCents),
                            style = MaterialTheme.typography.displaySmall,
                            color = MaterialTheme.colorScheme.primary,
                            modifier = Modifier.testTag("checkout_total_due_text")
                        )
                    }

                    // Cash Received & Live Change Box
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Column(
                            modifier = Modifier
                                .weight(1f)
                                .clip(MaterialTheme.shapes.small)
                                .background(MaterialTheme.colorScheme.surfaceVariant)
                                .padding(10.dp)
                        ) {
                            Text(
                                text = stringResource(R.string.checkout_cash_received),
                                style = MaterialTheme.typography.labelSmall
                            )
                            val displayCash = if (checkout.cashInputRupeesText.isEmpty()) "Rs. 0" else "Rs. ${checkout.cashInputRupeesText}"
                            Text(
                                text = displayCash,
                                style = MaterialTheme.typography.headlineSmall,
                                modifier = Modifier.testTag("checkout_cash_received_text")
                            )
                        }

                        val balanceBg = if (isSufficient) extendedColors.successContainer else MaterialTheme.colorScheme.errorContainer
                        val balanceFg = if (isSufficient) extendedColors.onSuccessContainer else MaterialTheme.colorScheme.onErrorContainer
                        Column(
                            modifier = Modifier
                                .weight(1f)
                                .clip(MaterialTheme.shapes.small)
                                .background(balanceBg)
                                .padding(10.dp)
                        ) {
                            Text(
                                text = if (isSufficient) {
                                    stringResource(R.string.checkout_balance_change)
                                } else {
                                    stringResource(R.string.checkout_shortfall)
                                },
                                style = MaterialTheme.typography.labelSmall,
                                color = balanceFg
                            )
                            Text(
                                text = LkrMoney.format(kotlin.math.abs(differenceCents)),
                                style = MaterialTheme.typography.headlineSmall,
                                color = balanceFg,
                                modifier = Modifier.testTag("checkout_change_text")
                            )
                        }
                    }

                    // Quick Sri Lankan LKR Note Denominations
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        FilledTonalButton(
                            onClick = onSelectExactCash,
                            enabled = !checkout.isSubmitting,
                            modifier = Modifier
                                .heightIn(min = 48.dp)
                                .testTag("denom_exact"),
                            shape = MaterialTheme.shapes.small
                        ) {
                            Text(stringResource(R.string.checkout_exact_cash))
                        }
                        quickNotes.forEach { note ->
                            OutlinedButton(
                                onClick = { onSelectQuickDenomination(note) },
                                enabled = !checkout.isSubmitting,
                                modifier = Modifier
                                    .heightIn(min = 48.dp)
                                    .testTag("denom_$note"),
                                shape = MaterialTheme.shapes.small
                            ) {
                                Text("Rs. $note")
                            }
                        }
                    }

                    TouchNumericKeypad(
                        allowDecimal = true,
                        onKeyClick = onKeyClick,
                        tagPrefix = "checkout_pad"
                    )
                }

                checkout.errorMessage?.let { errorMsg ->
                    Text(
                        text = errorMsg,
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.error,
                        modifier = Modifier.testTag("checkout_error_text")
                    )
                }

                // Always-visible pinned bottom CTA (zero scrolling required on 720p compact phones!)
                Button(
                    onClick = onConfirmSale,
                    enabled = isSufficient && !checkout.isSubmitting,
                    modifier = Modifier
                        .fillMaxWidth()
                        .heightIn(min = 56.dp)
                        .testTag("checkout_confirm_sale_button"),
                    shape = MaterialTheme.shapes.small,
                    colors = ButtonDefaults.buttonColors(
                        containerColor = MaterialTheme.colorScheme.primary
                    )
                ) {
                    Text(
                        text = if (checkout.isSubmitting) {
                            stringResource(R.string.checkout_saving)
                        } else {
                            stringResource(R.string.checkout_complete_sale)
                        },
                        style = MaterialTheme.typography.titleMedium
                    )
                }
            }
        }
    }
}

@Composable
private fun ReceiptConfirmationDialog(
    receipt: CompletedSaleReceipt,
    onNextCustomer: () -> Unit
) {
    val extendedColors = LocalEssyColors.current
    Dialog(onDismissRequest = onNextCustomer) {
        Surface(
            shape = MaterialTheme.shapes.large,
            color = MaterialTheme.colorScheme.surface
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(20.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Icon(
                    imageVector = EssyIcons.CheckCircle,
                    contentDescription = null,
                    tint = extendedColors.success,
                    modifier = Modifier.sizeIn(minWidth = 48.dp, minHeight = 48.dp)
                )
                Text(
                    text = stringResource(R.string.checkout_success_title),
                    style = MaterialTheme.typography.headlineSmall,
                    modifier = Modifier.testTag("receipt_success_title")
                )
                Text(
                    text = stringResource(R.string.checkout_receipt_number, receipt.saleNumber),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )

                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(MaterialTheme.shapes.medium)
                        .background(extendedColors.successContainer)
                        .padding(14.dp),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Text(
                        text = stringResource(R.string.checkout_change_to_return),
                        style = MaterialTheme.typography.labelLarge,
                        color = extendedColors.onSuccessContainer
                    )
                    Text(
                        text = LkrMoney.format(receipt.changeGivenCents),
                        style = MaterialTheme.typography.displaySmall,
                        color = extendedColors.onSuccessContainer,
                        modifier = Modifier.testTag("receipt_change_given")
                    )
                }

                SummaryKeyValueRow(
                    stringResource(R.string.checkout_total_bill_items, receipt.itemCount),
                    LkrMoney.format(receipt.totalCents)
                )
                if (receipt.discountCents > 0L) {
                    SummaryKeyValueRow(
                        stringResource(R.string.sell_discount),
                        "-${LkrMoney.format(receipt.discountCents)}"
                    )
                }
                SummaryKeyValueRow(
                    stringResource(R.string.checkout_cash_received),
                    LkrMoney.format(receipt.cashReceivedCents)
                )
                SummaryKeyValueRow(
                    stringResource(R.string.checkout_sync_outbox_label),
                    receipt.syncStatus.name
                )

                Spacer(modifier = Modifier.height(4.dp))

                Button(
                    onClick = onNextCustomer,
                    modifier = Modifier
                        .fillMaxWidth()
                        .heightIn(min = 56.dp)
                        .testTag("receipt_next_customer_button"),
                    shape = MaterialTheme.shapes.small
                ) {
                    Text(
                        text = stringResource(R.string.checkout_next_customer),
                        style = MaterialTheme.typography.titleMedium
                    )
                }
            }
        }
    }
}
