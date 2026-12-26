package lk.essypos.app.data

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import lk.essypos.app.core.common.SystemTimeProvider
import lk.essypos.app.data.local.db.DatabaseInitializer
import lk.essypos.app.data.local.db.EssyPosDatabase
import lk.essypos.app.data.repository.OfflinePosRepository
import lk.essypos.app.domain.model.PosResult
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.domain.model.UserRole
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class Phase1DatabaseFoundationTest {

    private lateinit var database: EssyPosDatabase
    private lateinit var repository: OfflinePosRepository

    @Before
    fun setUp() {
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, EssyPosDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        val timeProvider = SystemTimeProvider()
        val initializer = DatabaseInitializer(database, timeProvider)
        repository = OfflinePosRepository(database, initializer, timeProvider)
    }

    @After
    fun tearDown() {
        database.close()
    }

    @Test
    fun `initializes shop, device, owner and cashier accounts, starter catalog, and opening stock ledger`() = runBlocking {
        val shopContext = repository.getOrInitShopContext()
        assertTrue(shopContext.shopId.isNotBlank())
        assertEquals("C1", shopContext.deviceCode)

        val cashiers = repository.observeShopCashiers().first()
        assertEquals(2, cashiers.size)
        assertEquals(UserRole.OWNER, cashiers[0].role)
        assertEquals(UserRole.CASHIER, cashiers[1].role)

        val products = repository.observeProductsForBilling(
            categoryId = null,
            rawQuery = "",
            preferFrequent = true
        ).first()
        assertEquals(15, products.size)

        // Verify opening stock balance matches sum of stock_movements ledger
        val dhal = products.first { it.name.contains("Red Dhal") }
        val ledgerSum = database.stockMovementDao().calculateLedgerBalanceMilli(dhal.id)
        assertEquals(dhal.currentStockMilli, ledgerSum)
    }

    @Test
    fun `rejects duplicate barcode and enforces cashier PIN verification`() = runBlocking {
        repository.getOrInitShopContext()
        val existing = repository.findProductByBarcode("4791045001123")
        assertNotNull(existing)

        val duplicateAttempt = repository.addNewProduct(
            name = "Duplicate Milk",
            barcode = "4791045001123",
            categoryId = existing?.categoryId,
            sellingPriceCents = 990_00L,
            costPriceCents = null,
            openingStockMilli = 5_000L,
            minStockMilli = 1_000L,
            unitType = UnitType.PACK
        )
        assertTrue(duplicateAttempt is PosResult.Error)

        val cashiers = repository.observeShopCashiers().first()
        val cashier = cashiers.first { it.role == UserRole.CASHIER }

        val badPin = repository.switchCashierWithPin(cashier.userId, "9999".toCharArray())
        assertTrue(badPin is PosResult.Error)

        val validPin = repository.switchCashierWithPin(cashier.userId, "0000".toCharArray())
        assertTrue(validPin is PosResult.Success)
        assertEquals(cashier.userId, repository.activeCashier.first()?.userId)
    }
}
