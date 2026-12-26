package lk.essypos.app.sell

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertTextContains
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import lk.essypos.app.core.designsystem.EssyPosTheme
import lk.essypos.app.domain.model.ActiveCashier
import lk.essypos.app.domain.model.CartLineItem
import lk.essypos.app.domain.model.ProductItem
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.domain.model.UserRole
import lk.essypos.app.ui.sell.CheckoutDialogState
import lk.essypos.app.ui.sell.SellScreen
import lk.essypos.app.ui.sell.SellUiState
import lk.essypos.app.test.RegisterComposeActivityRule
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class SellScreenComposeUiTest {

    @get:Rule(order = 0)
    val activityRule = RegisterComposeActivityRule()

    @get:Rule(order = 1)
    val composeRule = createComposeRule()

    private val sampleProduct = ProductItem(
        id = "prod-1",
        name = "Red Dhal (Mysore Parippu)",
        barcode = "8901001000028",
        categoryId = "cat-1",
        sellingPriceCents = 310_00L,
        costPriceCents = 275_00L,
        currentStockMilli = 35_000L,
        minStockMilli = 8_000L,
        unitType = UnitType.KG
    )

    @Test
    fun `tapping product adds immediately and touch targets meet 48dp minimum`() {
        var tappedProductId: String? = null
        var checkoutOpened = false

        val cartItem = CartLineItem(
            productId = sampleProduct.id,
            name = sampleProduct.name,
            unitPriceCents = 310_00L,
            currentStockMilli = 35_000L,
            unitType = UnitType.KG,
            quantityMilli = 2_000L,
            lineTotalCents = 620_00L
        )

        composeRule.setContent {
            EssyPosTheme {
                SellScreen(
                    state = SellUiState(
                        products = listOf(sampleProduct),
                        cartItems = listOf(cartItem),
                        cartQuantitiesByProductId = mapOf(sampleProduct.id to 2_000L),
                        subtotalCents = 620_00L,
                        totalCents = 620_00L,
                        activeCashier = ActiveCashier("u1", "Nimali (Cashier)", UserRole.CASHIER)
                    ),
                    onSearchQueryChanged = {},
                    onClearSearch = {},
                    onSelectFrequent = {},
                    onSelectAllProducts = {},
                    onSelectCategory = {},
                    onProductTapped = { tappedProductId = it.id },
                    onOpenBarcodeScanner = {},
                    onDismissBarcodeScanner = {},
                    onBarcodeSubmitted = {},
                    onIncrementCartItem = {},
                    onDecrementCartItem = {},
                    onRemoveCartItem = {},
                    onOpenQuickQuantity = {},
                    onQuickQuantityKey = {},
                    onConfirmQuickQuantity = {},
                    onDismissQuickQuantity = {},
                    onOpenDiscountPad = {},
                    onDiscountKey = {},
                    onConfirmDiscount = {},
                    onDismissDiscountPad = {},
                    onClearCart = {},
                    onToggleMobileCartSheet = {},
                    onOpenCheckout = { checkoutOpened = true },
                    onDismissCheckout = {},
                    onSelectExactCash = {},
                    onSelectQuickDenomination = {},
                    onCheckoutCashKey = {},
                    onConfirmCashSale = {},
                    onStartNextCustomer = {},
                    onDismissBanner = {}
                )
            }
        }

        val productNode = composeRule.onNodeWithTag("product_row_prod-1")
        productNode.assertIsDisplayed()

        // Verify touch target height >= 48dp on product row and primary checkout CTA
        val density = composeRule.density
        val productBounds = productNode.fetchSemanticsNode().boundsInRoot
        val productHeightDp = with(density) { productBounds.height.toDp().value }
        assertTrue("Product row height ($productHeightDp dp) must be >= 48dp", productHeightDp >= 48f)

        productNode.performClick()
        assertEquals("prod-1", tappedProductId)

        val checkoutNode = composeRule.onNodeWithTag("sell_primary_checkout_button")
        val checkoutHeightDp = with(density) { checkoutNode.fetchSemanticsNode().boundsInRoot.height.toDp().value }
        assertTrue("Checkout CTA height ($checkoutHeightDp dp) must be >= 48dp", checkoutHeightDp >= 48f)

        checkoutNode.performClick()
        assertTrue(checkoutOpened)
    }

    @Test
    fun `checkout dialog calculates live LKR balance and invokes confirm sale`() {
        var confirmed = false
        var selectedDenom = 0L

        composeRule.setContent {
            EssyPosTheme {
                SellScreen(
                    state = SellUiState(
                        products = listOf(sampleProduct),
                        subtotalCents = 620_00L,
                        totalCents = 620_00L,
                        checkoutState = CheckoutDialogState(
                            clientTransactionId = "tx-123",
                            cashInputRupeesText = "1000",
                            cashReceivedCents = 1000_00L,
                            isSubmitting = false
                        )
                    ),
                    onSearchQueryChanged = {},
                    onClearSearch = {},
                    onSelectFrequent = {},
                    onSelectAllProducts = {},
                    onSelectCategory = {},
                    onProductTapped = {},
                    onOpenBarcodeScanner = {},
                    onDismissBarcodeScanner = {},
                    onBarcodeSubmitted = {},
                    onIncrementCartItem = {},
                    onDecrementCartItem = {},
                    onRemoveCartItem = {},
                    onOpenQuickQuantity = {},
                    onQuickQuantityKey = {},
                    onConfirmQuickQuantity = {},
                    onDismissQuickQuantity = {},
                    onOpenDiscountPad = {},
                    onDiscountKey = {},
                    onConfirmDiscount = {},
                    onDismissDiscountPad = {},
                    onClearCart = {},
                    onToggleMobileCartSheet = {},
                    onOpenCheckout = {},
                    onDismissCheckout = {},
                    onSelectExactCash = {},
                    onSelectQuickDenomination = { selectedDenom = it },
                    onCheckoutCashKey = {},
                    onConfirmCashSale = { confirmed = true },
                    onStartNextCustomer = {},
                    onDismissBanner = {}
                )
            }
        }

        composeRule.onNodeWithTag("checkout_total_due_text").assertTextContains("Rs. 620.00")
        composeRule.onNodeWithTag("checkout_change_text").assertTextContains("Rs. 380.00")

        composeRule.onNodeWithTag("denom_1000").performClick()
        assertEquals(1000L, selectedDenom)

        composeRule.onNodeWithTag("checkout_confirm_sale_button").performClick()
        assertTrue(confirmed)
        composeRule.onNodeWithText("Complete Cash Sale").assertIsDisplayed()
    }
}
