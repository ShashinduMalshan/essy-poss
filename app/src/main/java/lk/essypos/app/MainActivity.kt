package lk.essypos.app

import android.content.Context
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext
import androidx.lifecycle.lifecycleScope
import dagger.hilt.android.AndroidEntryPoint
import javax.inject.Inject
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import lk.essypos.app.core.designsystem.EssyPosTheme
import lk.essypos.app.core.locale.LocalePreferenceManager
import lk.essypos.app.data.local.db.DatabaseInitializer
import lk.essypos.app.ui.navigation.EssyPosAppShell
import lk.essypos.app.ui.operations.MoreSectionRoute
import lk.essypos.app.ui.operations.ProductsSectionRoute
import lk.essypos.app.ui.operations.SalesSectionRoute
import lk.essypos.app.ui.operations.StockSectionRoute
import lk.essypos.app.ui.sell.SellRoute

@AndroidEntryPoint
class MainActivity : ComponentActivity() {

    @Inject
    lateinit var databaseInitializer: DatabaseInitializer

    override fun attachBaseContext(newBase: Context) {
        super.attachBaseContext(LocalePreferenceManager.wrapContext(newBase))
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Warm SQLite connection asynchronously on IO thread so UI renders first frame immediately without main-thread block
        lifecycleScope.launch(Dispatchers.IO) {
            databaseInitializer.ensureInitialized()
        }
        setContent {
            val baseActivityContext = this@MainActivity
            var currentLanguage by remember {
                mutableStateOf(LocalePreferenceManager.getSavedLanguage(baseActivityContext))
            }
            val localizedContext = remember(currentLanguage) {
                LocalePreferenceManager.wrapContext(baseActivityContext, currentLanguage)
            }

            CompositionLocalProvider(LocalContext provides localizedContext) {
                EssyPosTheme {
                    EssyPosAppShell(
                        sellContent = { SellRoute() },
                        productsContent = { ProductsSectionRoute() },
                        stockContent = { StockSectionRoute() },
                        salesContent = { SalesSectionRoute() },
                        moreContent = {
                            MoreSectionRoute(
                                currentLanguage = currentLanguage,
                                onLanguageSelected = { selected ->
                                    LocalePreferenceManager.saveLanguage(baseActivityContext, selected)
                                    currentLanguage = selected
                                }
                            )
                        }
                    )
                }
            }
        }
    }
}
