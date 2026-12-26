package lk.essypos.app.locale

import android.content.Context
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.test.core.app.ApplicationProvider
import lk.essypos.app.R
import lk.essypos.app.core.common.LkrMoney
import lk.essypos.app.core.designsystem.EssyPosTheme
import lk.essypos.app.core.locale.AppLanguage
import lk.essypos.app.core.locale.LocalePreferenceManager
import lk.essypos.app.domain.model.CartLineItem
import lk.essypos.app.domain.model.ProductItem
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.test.RegisterComposeActivityRule
import lk.essypos.app.ui.navigation.EssyPosAppShell
import lk.essypos.app.ui.sell.SellScreen
import lk.essypos.app.ui.sell.SellUiState
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.RuleChain
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class LocalizationCompatibilityTest {

    private val registerActivityRule = RegisterComposeActivityRule()
    private val composeRule = createComposeRule()

    @get:Rule
    val chain: RuleChain = RuleChain.outerRule(registerActivityRule).around(composeRule)

    @Test
    fun `English, Sinhala, and Tamil string resources resolve cleanly and persist language selection`() {
        val baseContext = ApplicationProvider.getApplicationContext<Context>()

        val enCtx = LocalePreferenceManager.wrapContext(baseContext, AppLanguage.ENGLISH)
        val siCtx = LocalePreferenceManager.wrapContext(baseContext, AppLanguage.SINHALA)
        val taCtx = LocalePreferenceManager.wrapContext(baseContext, AppLanguage.TAMIL)

        assertEquals("Sell", enCtx.getString(R.string.nav_sell))
        assertEquals("විකුණුම්", siCtx.getString(R.string.nav_sell))
        assertEquals("விற்பனை", taCtx.getString(R.string.nav_sell))

        assertEquals("Complete Cash Sale", enCtx.getString(R.string.checkout_complete_sale))
        assertEquals("ගනුදෙනුව සම්පූර්ණ කරන්න", siCtx.getString(R.string.checkout_complete_sale))
        assertEquals("விற்பனையை முடி", taCtx.getString(R.string.checkout_complete_sale))

        // Persist and reload Sinhala & Tamil preferences
        LocalePreferenceManager.saveLanguage(baseContext, AppLanguage.SINHALA)
        assertEquals(AppLanguage.SINHALA, LocalePreferenceManager.getSavedLanguage(baseContext))

        LocalePreferenceManager.saveLanguage(baseContext, AppLanguage.TAMIL)
        assertEquals(AppLanguage.TAMIL, LocalePreferenceManager.getSavedLanguage(baseContext))

        // LKR money formatting stays tabular & unambiguous across locales
        assertEquals("Rs. 1,450.50", LkrMoney.format(1450_50L))
    }

    @Test
    fun `Sinhala and Tamil longer translated labels render in SellScreen and BottomNav without breaking touch targets`() {
        val baseContext = ApplicationProvider.getApplicationContext<Context>()
        val product = ProductItem(
            id = "p-loc-1",
            name = "රතු පරිප්පු / சிவப்பு பருப்பு (1kg)",
            barcode = "8901001000028",
            categoryId = null,
            sellingPriceCents = 310_00L,
            costPriceCents = 275_00L,
            currentStockMilli = 5_000L,
            minStockMilli = 8_000L,
            unitType = UnitType.KG
        )
        val cartItem = CartLineItem(
            productId = product.id,
            name = product.name,
            unitPriceCents = 310_00L,
            currentStockMilli = 5_000L,
            unitType = UnitType.KG,
            quantityMilli = 1_000L,
            lineTotalCents = 310_00L
        )

        var activeLanguage by androidx.compose.runtime.mutableStateOf(AppLanguage.SINHALA)

        composeRule.setContent {
            val localizedCtx = LocalePreferenceManager.wrapContext(baseContext, activeLanguage)
            CompositionLocalProvider(LocalContext provides localizedCtx) {
                EssyPosTheme {
                    EssyPosAppShell(
                        sellContent = {
                            SellScreen(
                                state = SellUiState(
                                    products = listOf(product),
                                    cartItems = listOf(cartItem),
                                    cartQuantitiesByProductId = mapOf(product.id to 1_000L),
                                    subtotalCents = 310_00L,
                                    totalCents = 310_00L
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
                                onSelectQuickDenomination = {},
                                onCheckoutCashKey = {},
                                onConfirmCashSale = {},
                                onStartNextCustomer = {},
                                onDismissBanner = {}
                            )
                        }
                    )
                }
            }
        }

        for (language in listOf(AppLanguage.SINHALA, AppLanguage.TAMIL)) {
            activeLanguage = language
            composeRule.waitForIdle()

            val expectedNavSell = LocalePreferenceManager.wrapContext(baseContext, language).getString(R.string.nav_sell)
            composeRule.onNodeWithText(expectedNavSell).assertIsDisplayed()

            val checkoutBtn = composeRule.onNodeWithTag("sell_primary_checkout_button")
            checkoutBtn.assertIsDisplayed()
            val heightDp = with(composeRule.density) {
                checkoutBtn.fetchSemanticsNode().boundsInRoot.height.toDp().value
            }
            assertTrue("Localized (${language.tag}) checkout button height ($heightDp dp) must remain >= 48dp", heightDp >= 48f)
        }
    }
}
