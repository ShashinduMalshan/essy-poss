package lk.essypos.app.operations

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import java.io.File
import java.util.UUID
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import lk.essypos.app.core.common.SystemTimeProvider
import lk.essypos.app.data.local.db.DatabaseInitializer
import lk.essypos.app.data.local.db.EssyPosDatabase
import lk.essypos.app.data.repository.OfflinePosRepository
import lk.essypos.app.domain.model.PosResult
import lk.essypos.app.domain.model.RefundLineRequest
import lk.essypos.app.domain.model.SaleStatus
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.domain.model.UserRole
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class ProductManagementAndRefundTest {

    private lateinit var context: Context
    private lateinit var database: EssyPosDatabase
    private lateinit var repository: OfflinePosRepository
    private val timeProvider = SystemTimeProvider()

    @Before
    fun setUp(): Unit = runBlocking {
        context = ApplicationProvider.getApplicationContext()
        database = Room.inMemoryDatabaseBuilder(context, EssyPosDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        repository = OfflinePosRepository(
            database = database,
            initializer = DatabaseInitializer(database, timeProvider),
            timeProvider = timeProvider
        )
        repository.getOrInitShopContext()
        Unit
    }

    @After
    fun tearDown() {
        database.close()
    }

    @Test
    fun `edits product fields, enforces barcode uniqueness, and preserves historical sale prices`() = runBlocking {
        val milk = repository.findProductByBarcode("4791045001123")!! // Rs. 1,050.00
        val tea = repository.findProductByBarcode("4792022003013")!!  // Barcode 4792022003013

        // Complete a sale of 2 milk packs at original Rs. 1,050.00
        repository.setCartProductQuantity(milk.id, 2_000L)
        val saleRes = repository.completeCashSale(UUID.randomUUID().toString(), 0L, 2500_00L)
        assertTrue(saleRes is PosResult.Success)
        val saleId = (saleRes as PosResult.Success).data.saleId

        // Attempt to change milk's barcode to tea's existing barcode -> rejected!
        val duplicateEdit = repository.updateExistingProduct(
            productId = milk.id,
            name = "Anchor Milk 400g Updated",
            barcode = tea.barcode,
            categoryId = milk.categoryId,
            sellingPriceCents = 1120_00L,
            costPriceCents = 1010_00L,
            minStockMilli = 8_000L,
            unitType = UnitType.PACK
        )
        assertTrue(duplicateEdit is PosResult.Error)

        // Valid edit updating name, barcode, selling price, cost price, min stock, and unit
        val validEdit = repository.updateExistingProduct(
            productId = milk.id,
            name = "Anchor Full Cream 400g Box",
            barcode = "4791045999994",
            categoryId = tea.categoryId,
            sellingPriceCents = 1120_00L,
            costPriceCents = 1010_00L,
            minStockMilli = 9_000L,
            unitType = UnitType.PCS
        )
        assertTrue(validEdit is PosResult.Success)
        val updated = (validEdit as PosResult.Success).data
        assertEquals("Anchor Full Cream 400g Box", updated.name)
        assertEquals("4791045999994", updated.barcode)
        assertEquals(1120_00L, updated.sellingPriceCents)
        assertEquals(1010_00L, updated.costPriceCents)
        assertEquals(9_000L, updated.minStockMilli)
        assertEquals(UnitType.PCS, updated.unitType)

        // Observable management list reflects updated product immediately
        val observed = repository.observeProductsForManagement(includeInactive = true, rawQuery = "4791045999994").first()
        assertEquals(1, observed.size)
        assertEquals("Anchor Full Cream 400g Box", observed.first().name)

        // Historical sale item MUST retain original Rs. 1,050.00 unit price and Rs. 2,100.00 line total!
        val historicalSale = database.saleDao().getSaleWithItemsById(saleId)!!
        assertEquals(1050_00L, historicalSale.items.first().unitPriceCentsSnapshot)
        assertEquals(2100_00L, historicalSale.items.first().lineTotalCents)
    }

    @Test
    fun `deactivating product hides it from billing and removes unbilled draft without deleting historical sales`() = runBlocking {
        val cracker = repository.findProductByBarcode("4791016001190")!!

        // Sell 1 pack so product has historical sale_items FK reference
        repository.setCartProductQuantity(cracker.id, 1_000L)
        val saleRes = repository.completeCashSale(UUID.randomUUID().toString(), 0L, 500_00L)
        assertTrue(saleRes is PosResult.Success)
        val saleId = (saleRes as PosResult.Success).data.saleId

        // Also stage 1 pack in active cart draft
        repository.setCartProductQuantity(cracker.id, 1_000L)
        assertEquals(1, repository.observeActiveCart().first().size)

        // Deactivate product
        val deactivateRes = repository.setProductActiveStatus(cracker.id, isActive = false)
        assertTrue(deactivateRes is PosResult.Success)
        assertFalse((deactivateRes as PosResult.Success).data.isActive)

        // Hidden from billing screen & removed from active unbilled cart
        val billingMatches = repository.observeProductsForBilling(null, "Cream Cracker", false).first()
        assertTrue(billingMatches.isEmpty())
        assertTrue(repository.observeActiveCart().first().isEmpty())

        // Still present in management view (includeInactive = true) & historical sale intact!
        val mgmtMatches = repository.observeProductsForManagement(includeInactive = true, rawQuery = "Cream Cracker").first()
        assertEquals(1, mgmtMatches.size)
        assertFalse(mgmtMatches.first().isActive)
        assertEquals(1, database.saleDao().getSaleWithItemsById(saleId)!!.items.size)

        // Re-activate product -> returns to billing catalog
        val reactivateRes = repository.setProductActiveStatus(cracker.id, isActive = true)
        assertTrue(reactivateRes is PosResult.Success)
        assertEquals(1, repository.observeProductsForBilling(null, "Cream Cracker", false).first().size)
    }

    @Test
    fun `partial and full refunds preserve original sale, return stock to ledger, update daily report, and block duplicate refunds`() = runBlocking {
        val cracker = repository.findProductByBarcode("4791016001190")!! // Rs. 170.00
        val initialStock = cracker.currentStockMilli // 30,000 (30 packs)

        // Sell 4 packs = Rs. 680.00
        repository.setCartProductQuantity(cracker.id, 4_000L)
        val saleRes = repository.completeCashSale(UUID.randomUUID().toString(), 0L, 1000_00L)
        val receipt = (saleRes as PosResult.Success).data
        assertEquals(680_00L, receipt.totalCents)

        val saleItem = database.saleDao().getSaleWithItemsById(receipt.saleId)!!.items.single()
        assertEquals(initialStock - 4_000L, database.productDao().getProductById(cracker.id)!!.currentStockMilli)

        // 1) Partial refund of 1 pack (Rs. 170.00) with stock return
        val partialRes = repository.refundSale(
            originalSaleId = receipt.saleId,
            lineRequests = listOf(RefundLineRequest(saleItem.id, 1_000L)),
            reason = "Damaged outer wrapper",
            returnToStock = true
        )
        assertTrue("Expected partial refund success: $partialRes", partialRes is PosResult.Success)
        val partialSummary = (partialRes as PosResult.Success).data
        assertEquals(170_00L, partialSummary.totalRefundCents)
        assertEquals(SaleStatus.PARTIALLY_REFUNDED, partialSummary.updatedSaleStatus)

        // Stock increased by +1,000 and matches stock_movements ledger sum!
        val stockAfterPartial = database.productDao().getProductById(cracker.id)!!.currentStockMilli
        assertEquals(initialStock - 3_000L, stockAfterPartial)
        assertEquals(stockAfterPartial, database.stockMovementDao().calculateLedgerBalanceMilli(cracker.id))

        // Daily summary reflects gross Rs. 680.00, refunded Rs. 170.00, net Rs. 510.00
        val summaryAfterPartial = repository.observeTodaySummary().first()
        assertEquals(680_00L, summaryAfterPartial.grossRevenueCents)
        assertEquals(170_00L, summaryAfterPartial.totalRefundedCents)
        assertEquals(510_00L, summaryAfterPartial.netRevenueCents)

        // 2) Attempt over-refund (4 packs when only 3 remain) -> rejected!
        val overRefund = repository.refundSale(
            originalSaleId = receipt.saleId,
            lineRequests = listOf(RefundLineRequest(saleItem.id, 4_000L)),
            reason = "Duplicate refund attempt",
            returnToStock = true
        )
        assertTrue(overRefund is PosResult.Error)

        // 3) Refund remaining 3 packs (Rs. 510.00) -> transitions sale to REFUNDED
        val remainingRes = repository.refundSale(
            originalSaleId = receipt.saleId,
            lineRequests = listOf(RefundLineRequest(saleItem.id, 3_000L)),
            reason = "Customer returned rest of order",
            returnToStock = true
        )
        assertTrue(remainingRes is PosResult.Success)
        assertEquals(510_00L, (remainingRes as PosResult.Success).data.totalRefundCents)
        assertEquals(SaleStatus.REFUNDED, (remainingRes as PosResult.Success).data.updatedSaleStatus)

        // 4) Attempt ANY further refund on fully refunded sale -> rejected!
        val duplicateFull = repository.refundSale(
            originalSaleId = receipt.saleId,
            lineRequests = listOf(RefundLineRequest(saleItem.id, 1_000L)),
            reason = "Second refund attempt",
            returnToStock = true
        )
        assertTrue(duplicateFull is PosResult.Error)

        // Original sale & items remain preserved in history alongside 2 refund records
        val preservedSale = database.saleDao().getSaleWithItemsById(receipt.saleId)!!
        assertEquals(680_00L, preservedSale.sale.totalCents)
        assertEquals(4_000L, preservedSale.items.single().quantityMilli)
        assertEquals(2, preservedSale.refunds.size)
        assertEquals(initialStock, database.productDao().getProductById(cracker.id)!!.currentStockMilli)
    }

    @Test
    fun `enforces RBAC blocking ordinary CASHIER from refunding sales or editing products`() = runBlocking {
        val cracker = repository.findProductByBarcode("4791016001190")!!
        repository.setCartProductQuantity(cracker.id, 1_000L)
        val receipt = (repository.completeCashSale(UUID.randomUUID().toString(), 0L, 200_00L) as PosResult.Success).data
        val saleItem = database.saleDao().getSaleWithItemsById(receipt.saleId)!!.items.single()

        // Switch active session to CASHIER (PIN 0000)
        val cashier = repository.observeShopCashiers().first().first { it.role == UserRole.CASHIER }
        assertTrue(repository.switchCashierWithPin(cashier.userId, "0000".toCharArray()) is PosResult.Success)

        val cashierEdit = repository.updateExistingProduct(
            productId = cracker.id,
            name = "Unauthorized Price Drop",
            barcode = cracker.barcode,
            categoryId = cracker.categoryId,
            sellingPriceCents = 10_00L,
            costPriceCents = null,
            minStockMilli = 1_000L,
            unitType = cracker.unitType
        )
        assertTrue(cashierEdit is PosResult.Error)

        val cashierDeactivate = repository.setProductActiveStatus(cracker.id, isActive = false)
        assertTrue(cashierDeactivate is PosResult.Error)

        val cashierRefund = repository.refundSale(
            originalSaleId = receipt.saleId,
            lineRequests = listOf(RefundLineRequest(saleItem.id, 1_000L)),
            reason = "Cashier self-refund",
            returnToStock = true
        )
        assertTrue(cashierRefund is PosResult.Error)
    }

    @Test
    fun `MIGRATION_1_2 upgrades full version 1 SQLite database without losing existing shop or sales records`() {
        val migFile = File(context.cacheDir, "mig_test_${UUID.randomUUID()}.db")
        try {
            // Build an authentic version 1 SQLite database directly from Room's exported 1.json schema
            val schemaV1Text = File("schemas/lk.essypos.app.data.local.db.EssyPosDatabase/1.json").let { f ->
                if (f.exists()) f.readText()
                else File("app/schemas/lk.essypos.app.data.local.db.EssyPosDatabase/1.json").readText()
            }
            val dbJson = org.json.JSONObject(schemaV1Text).getJSONObject("database")
            val entitiesJson = dbJson.getJSONArray("entities")
            val setupQueries = dbJson.getJSONArray("setupQueries")

            val rawV1 = android.database.sqlite.SQLiteDatabase.openOrCreateDatabase(migFile, null)
            for (i in 0 until entitiesJson.length()) {
                val ent = entitiesJson.getJSONObject(i)
                val tableName = ent.getString("tableName")
                val createSql = ent.getString("createSql").replace("\${TABLE_NAME}", tableName)
                rawV1.execSQL(createSql)
                val indices = ent.optJSONArray("indices")
                if (indices != null) {
                    for (j in 0 until indices.length()) {
                        val idxSql = indices.getJSONObject(j).getString("createSql").replace("\${TABLE_NAME}", tableName)
                        rawV1.execSQL(idxSql)
                    }
                }
            }
            for (i in 0 until setupQueries.length()) {
                rawV1.execSQL(setupQueries.getString(i))
            }
            rawV1.execSQL(
                "INSERT INTO `shops` VALUES ('shop-v1', 'Kade V1', NULL, NULL, 'LKR', 'Asia/Colombo', 5, 1000, 1000)"
            )
            rawV1.version = 1
            rawV1.close()

            // Reopen with Room v2 + MIGRATION_1_2: RoomOpenHelper validates EVERY column, FK, and index!
            val reopenedDb = Room.databaseBuilder(context, EssyPosDatabase::class.java, migFile.absolutePath)
                .addMigrations(EssyPosDatabase.MIGRATION_1_2)
                .allowMainThreadQueries()
                .build()

            val writable = reopenedDb.openHelper.writableDatabase
            writable.query("SELECT name, next_sale_sequence FROM shops WHERE id = 'shop-v1'").use { c ->
                assertTrue(c.moveToFirst())
                assertEquals("Kade V1", c.getString(0))
                assertEquals(5L, c.getLong(1))
            }
            writable.query("SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ('sale_refunds', 'sale_refund_items')").use { c ->
                assertEquals(2, c.count)
            }
            reopenedDb.close()
        } finally {
            migFile.delete()
            File("${migFile.path}-wal").delete()
            File("${migFile.path}-shm").delete()
        }
    }
}
