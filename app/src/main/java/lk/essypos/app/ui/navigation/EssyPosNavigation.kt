package lk.essypos.app.ui.navigation

import androidx.annotation.StringRes
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.stringResource
import androidx.navigation.NavDestination.Companion.hierarchy
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import lk.essypos.app.R
import lk.essypos.app.core.designsystem.EssyIcons

enum class TopLevelDestination(
    val route: String,
    @StringRes val labelRes: Int,
    val icon: ImageVector
) {
    SELL("sell", R.string.nav_sell, EssyIcons.Sell),
    PRODUCTS("products", R.string.nav_products, EssyIcons.Products),
    STOCK("stock", R.string.nav_stock, EssyIcons.Stock),
    SALES("sales", R.string.nav_sales, EssyIcons.Sales),
    MORE("more", R.string.nav_more, EssyIcons.More)
}

@Composable
fun EssyPosAppShell(
    sellContent: @Composable () -> Unit = { SectionFoundationPlaceholder("Sell") },
    productsContent: @Composable () -> Unit = { SectionFoundationPlaceholder("Products") },
    stockContent: @Composable () -> Unit = { SectionFoundationPlaceholder("Stock") },
    salesContent: @Composable () -> Unit = { SectionFoundationPlaceholder("Sales") },
    moreContent: @Composable () -> Unit = { SectionFoundationPlaceholder("More") }
) {
    val navController = rememberNavController()
    val navBackStackEntry by navController.currentBackStackEntryAsState()
    val currentDestination = navBackStackEntry?.destination
    val destinations = TopLevelDestination.entries

    Scaffold(
        containerColor = MaterialTheme.colorScheme.background,
        bottomBar = {
            NavigationBar(
                containerColor = MaterialTheme.colorScheme.surface
            ) {
                destinations.forEach { destination ->
                    val selected = currentDestination?.hierarchy?.any { it.route == destination.route } == true
                    val label = stringResource(destination.labelRes)
                    NavigationBarItem(
                        selected = selected,
                        onClick = {
                            if (!selected) {
                                navController.navigate(destination.route) {
                                    popUpTo(navController.graph.findStartDestination().id) {
                                        saveState = true
                                    }
                                    launchSingleTop = true
                                    restoreState = true
                                }
                            }
                        },
                        icon = {
                            Icon(
                                imageVector = destination.icon,
                                contentDescription = label
                            )
                        },
                        label = {
                            Text(
                                text = label,
                                style = MaterialTheme.typography.labelSmall
                            )
                        }
                    )
                }
            }
        }
    ) { innerPadding ->
        NavHost(
            navController = navController,
            startDestination = TopLevelDestination.SELL.route,
            modifier = Modifier.padding(innerPadding)
        ) {
            composable(TopLevelDestination.SELL.route) { sellContent() }
            composable(TopLevelDestination.PRODUCTS.route) { productsContent() }
            composable(TopLevelDestination.STOCK.route) { stockContent() }
            composable(TopLevelDestination.SALES.route) { salesContent() }
            composable(TopLevelDestination.MORE.route) { moreContent() }
        }
    }
}

@Composable
private fun SectionFoundationPlaceholder(sectionName: String) {
    Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
        Text(
            text = "$sectionName Ready",
            style = MaterialTheme.typography.headlineSmall
        )
    }
}
