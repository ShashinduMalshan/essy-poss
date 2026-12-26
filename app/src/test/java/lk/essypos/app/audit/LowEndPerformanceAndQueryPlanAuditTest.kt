package lk.essypos.app.audit

import android.content.Context
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import java.util.UUID
import java.util.concurrent.atomic.AtomicInteger
import kotlin.system.measureNanoTime
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import lk.essypos.app.core.common.SystemTimeProvider
import lk.essypos.app.core.designsystem.EssyPosTheme
import lk.essypos.app.data.local.db.DatabaseInitializer
import lk.essypos.app.data.local.db.EssyPosDatabase
import lk.essypos.app.data.local.entity.ProductEntity
import lk.essypos.app.data.repository.OfflinePosRepository
import lk.essypos.app.domain.model.PosResult
import lk.essypos.app.domain.model.ProductItem
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.ui.sell.TouchNumericKeypad
import lk.essypos.app.test.RegisterComposeActivityRule
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class LowEndPerformanceAndQueryPlanAuditTest {

    @get:Rule(order = 0)
    val activityRule = RegisterComposeActivityRule()

    @get:Rule(order = 1)
    val composeRule = createComposeRule()

    private lateinit var database: EssyPosDatabase
    private lateinit var repository: OfflinePosRepository
    private val timeProvider = SystemTimeProvider()

    @Before
    fun setUp() {
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, EssyPosDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        repository = OfflinePosRepository(
            database = database,
            initializer = DatabaseInitializer(database, timeProvider),
            timeProvider = timeProvider
        )
    }

    @After
    fun tearDown() {
        database.close()
    }

    @Test
    fun `SQLite EXPLAIN QUERY PLAN uses B-Tree indices for barcode, frequent catalog, sales history, and outbox`() = runBlocking {
        val ctx = repository.getOrInitShopContext()

        val barcodePlan = explainQuery(
            "SELECT * FROM products WHERE shop_id = '${ctx.shopId}' AND is_active = 1 AND barcode = '4791045001123' LIMIT 1"
        )
        assertTrue(
            "Expected idx_products_shop_barcode in plan: $barcodePlan",
            barcodePlan.contains("idx_products_shop_barcode")
        )

        val frequentPlan = explainQuery(
            "SELECT * FROM products WHERE shop_id = '${ctx.shopId}' AND is_active = 1 ORDER BY sales_count DESC LIMIT 80"
        )
        assertTrue(
            "Expected product index scan (no full table scan) in plan: $frequentPlan",
            frequentPlan.contains("USING INDEX")
        )

        val salesHistoryPlan = explainQuery(
            "SELECT * FROM sales WHERE shop_id = '${ctx.shopId}' ORDER BY created_at_epoch_ms DESC LIMIT 50"
        )
        assertTrue(
            "Expected idx_sales_shop_date in plan: $salesHistoryPlan",
            salesHistoryPlan.contains("idx_sales_shop_date")
        )

        val syncOutboxPlan = explainQuery(
            "SELECT * FROM sync_events WHERE sync_status IN ('PENDING', 'FAILED') ORDER BY created_at_epoch_ms ASC LIMIT 50"
        )
        assertTrue(
            "Expected idx_sync_events_status_created in plan: $syncOutboxPlan",
            syncOutboxPlan.contains("idx_sync_events_status_created")
        )
    }

    @Test
    fun `5000-product catalog search stays bounded at 80 items with low heap footprint and sub-80ms atomic checkout`() = runBlocking {
        val ctx = repository.getOrInitShopContext()
        val now = timeProvider.nowEpochMs()

        // Bulk insert 5,000 realistic kade products
        val bulkProducts = (1..5_000).map { idx ->
            val name = "Kade Grocery Item $idx"
            ProductEntity(
                id = UUID.randomUUID().toString(),
                shopId = ctx.shopId,
                categoryId = null,
                name = name,
                nameSearchKey = name.lowercase(),
                barcode = (8909000000000L + idx).toString(),
                sellingPriceCents = 125_00L + (idx % 50) * 100L,
                costPriceCents = 100_00L,
                currentStockMilli = 25_000L,
                minStockMilli = 5_000L,
                unitType = UnitType.PCS,
                salesCount = (idx % 40).toLong(),
                lastSoldAtEpochMs = now,
                isActive = true,
                createdAtEpochMs = now,
                updatedAtEpochMs = now
            )
        }
        database.productDao().insertProducts(bulkProducts)

        // Warm Room query statement cache once before measuring steady-state search latency
        repository.observeProductsForBilling(categoryId = null, rawQuery = "", preferFrequent = true).first()

        Runtime.getRuntime().gc()
        val memBeforeBytes = Runtime.getRuntime().totalMemory() - Runtime.getRuntime().freeMemory()

        var prefixResults: List<ProductItem> = emptyList()
        val prefixQueryMs = measureNanoTime {
            prefixResults = repository.observeProductsForBilling(
                categoryId = null,
                rawQuery = "kade grocery item 499",
                preferFrequent = true
            ).first()
        } / 1_000_000.0

        var barcodeResults: List<ProductItem> = emptyList()
        val barcodeQueryMs = measureNanoTime {
            barcodeResults = repository.observeProductsForBilling(
                categoryId = null,
                rawQuery = "8909000004999",
                preferFrequent = true
            ).first()
        } / 1_000_000.0

        val memAfterBytes = Runtime.getRuntime().totalMemory() - Runtime.getRuntime().freeMemory()
        val deltaMb = ((memAfterBytes - memBeforeBytes).coerceAtLeast(0L)) / (1024.0 * 1024.0)

        // Bounded LIMIT 80 prevents loading 5,000 entities into 2 GB RAM heap
        assertTrue("Result count (${prefixResults.size}) must be in 1..80", prefixResults.size in 1..80)
        assertEquals(1, barcodeResults.size)
        assertTrue("5,000-row name search took ${prefixQueryMs}ms (target < 150ms)", prefixQueryMs < 150.0)
        assertTrue("5,000-row barcode search took ${barcodeQueryMs}ms (target < 80ms)", barcodeQueryMs < 80.0)
        assertTrue("Heap allocation delta (${deltaMb}MB) must stay lightweight (< 12MB)", deltaMb < 12.0)

        // Warm DAO bytecode / prepared statements once (avoids measuring Robolectric class-instrumentation cold load)
        repository.setCartProductQuantity(bulkProducts[10].id, 1_000L)
        repository.completeCashSale(
            clientTransactionId = UUID.randomUUID().toString(),
            discountCents = 0L,
            cashReceivedCents = 10_000_00L
        )

        // Measure steady-state 5-line cart atomic offline checkout transaction latency
        bulkProducts.take(5).forEach { p ->
            repository.setCartProductQuantity(p.id, 2_000L)
        }

        var checkoutRes: PosResult<*>? = null
        val checkoutMs = measureNanoTime {
            checkoutRes = repository.completeCashSale(
                clientTransactionId = UUID.randomUUID().toString(),
                discountCents = 0L,
                cashReceivedCents = 50_000_00L
            )
        } / 1_000_000.0

        assertTrue("Expected checkout success: $checkoutRes", checkoutRes is PosResult.Success)
        assertTrue("Atomic 5-item checkout took ${checkoutMs}ms (target < 80ms)", checkoutMs < 80.0)
    }

    @Test
    fun `Compose strong skipping skips child keypad recomposition when unrelated parent state updates`() {
        var unrelatedHeaderText by mutableStateOf("Customer 1")
        val recompositionCounter = AtomicInteger(0)

        composeRule.setContent {
            EssyPosTheme {
                androidx.compose.foundation.layout.Column {
                    androidx.compose.material3.Text(text = unrelatedHeaderText)
                    ChildKeypadTracker(
                        counter = recompositionCounter,
                        onKeyClick = STABLE_NOOP_KEY_HANDLER
                    )
                }
            }
        }

        composeRule.waitForIdle()
        assertEquals(1, recompositionCounter.get())

        // Mutate sibling state twice; ChildKeypadTracker receives identical instance references so Compose skips it!
        unrelatedHeaderText = "Customer 2"
        composeRule.waitForIdle()
        unrelatedHeaderText = "Customer 3"
        composeRule.waitForIdle()

        assertEquals(
            "Child keypad should skip unnecessary recompositions when sibling text changes",
            1,
            recompositionCounter.get()
        )
    }

    private fun explainQuery(sql: String): String {
        val cursor = database.query("EXPLAIN QUERY PLAN $sql", null)
        return cursor.use { c ->
            buildString {
                while (c.moveToNext()) {
                    for (i in 0 until c.columnCount) {
                        append(c.getString(i)).append(' ')
                    }
                    append('\n')
                }
            }
        }
    }

    companion object {
        private val STABLE_NOOP_KEY_HANDLER: (String) -> Unit = {}
    }
}

@androidx.compose.runtime.Composable
private fun ChildKeypadTracker(
    counter: AtomicInteger,
    onKeyClick: (String) -> Unit
) {
    SideEffect { counter.incrementAndGet() }
    TouchNumericKeypad(
        allowDecimal = true,
        onKeyClick = onKeyClick
    )
}
