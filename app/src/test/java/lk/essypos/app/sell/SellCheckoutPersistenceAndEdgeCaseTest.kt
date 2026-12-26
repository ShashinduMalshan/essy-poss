package lk.essypos.app.sell

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import java.io.File
import java.util.UUID
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import lk.essypos.app.core.common.SystemTimeProvider
import lk.essypos.app.data.local.db.DatabaseInitializer
import lk.essypos.app.data.local.db.EssyPosDatabase
import lk.essypos.app.data.repository.OfflinePosRepository
import lk.essypos.app.domain.model.PosResult
import lk.essypos.app.domain.model.SyncStatus
import lk.essypos.app.domain.usecase.CompleteCashSaleUseCase
import lk.essypos.app.ui.sell.SellViewModel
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
@OptIn(ExperimentalCoroutinesApi::class)
class SellCheckoutPersistenceAndEdgeCaseTest {

    private lateinit var dbFile: File
    private lateinit var database: EssyPosDatabase
    private lateinit var repository: OfflinePosRepository
    private val timeProvider = SystemTimeProvider()

    @Before
    fun setUp() {
        Dispatchers.setMain(UnconfinedTestDispatcher())
        val context = ApplicationProvider.getApplicationContext<Context>()
        dbFile = File(context.cacheDir, "test_essy_pos_${UUID.randomUUID()}.db")
        database = buildFileDatabase(context, dbFile)
        repository = OfflinePosRepository(
            database = database,
            initializer = DatabaseInitializer(database, timeProvider),
            timeProvider = timeProvider
        )
    }

    @After
    fun tearDown() {
        Dispatchers.resetMain()
        database.close()
        dbFile.delete()
        File("${dbFile.path}-wal").delete()
        File("${dbFile.path}-shm").delete()
    }

    private fun buildFileDatabase(context: Context, file: File): EssyPosDatabase {
        return Room.databaseBuilder(context, EssyPosDatabase::class.java, file.absolutePath)
            .allowMainThreadQueries()
            .build()
    }

    @Test
    fun `offline search finds products by partial name and exact barcode`() = runBlocking {
        repository.getOrInitShopContext()

        val partialMatches = repository.observeProductsForBilling(
            categoryId = null,
            rawQuery = "parippu",
            preferFrequent = true
        ).first()
        assertEquals(1, partialMatches.size)
        assertTrue(partialMatches.first().name.contains("Red Dhal"))

        val barcodeMatches = repository.observeProductsForBilling(
            categoryId = null,
            rawQuery = "4791016001190",
            preferFrequent = true
        ).first()
        assertEquals(1, barcodeMatches.size)
        assertEquals("Munchee Cream Cracker 190g", barcodeMatches.first().name)
    }

    @Test
    fun `rapid duplicate checkout taps produce exactly ONE saved sale, ONE stock deduction, and ONE sync event`() = runBlocking {
        repository.getOrInitShopContext()
        val products = repository.observeProductsForBilling(null, "Cream Cracker", true).first()
        val cracker = products.first()
        val initialStock = cracker.currentStockMilli // 30,000 (30 packs)

        // Add 5 packs (5 * Rs. 170.00 = Rs. 850.00)
        repository.setCartProductQuantity(cracker.id, 5_000L)

        val sharedCheckoutTxId = UUID.randomUUID().toString()

        // Simulate 6 concurrent rapid taps hitting completeCashSale with the same clientTransactionId
        val outcomes = (1..6).map {
            async {
                repository.completeCashSale(
                    clientTransactionId = sharedCheckoutTxId,
                    discountCents = 50_00L, // Rs. 50.00 discount -> Total Rs. 800.00
                    cashReceivedCents = 1000_00L // Rs. 1,000.00 cash -> Change Rs. 200.00
                )
            }
        }.awaitAll()

        // Every call returns Success with the exact same saleId and receipt number (idempotent!)
        val receipts = outcomes.map {
            assertTrue("Expected Success but got $it", it is PosResult.Success)
            (it as PosResult.Success).data
        }
        val uniqueSaleIds = receipts.map { it.saleId }.toSet()
        assertEquals(1, uniqueSaleIds.size)

        val receipt = receipts.first()
        assertEquals(850_00L, receipt.subtotalCents)
        assertEquals(50_00L, receipt.discountCents)
        assertEquals(800_00L, receipt.totalCents)
        assertEquals(1000_00L, receipt.cashReceivedCents)
        assertEquals(200_00L, receipt.changeGivenCents)
        assertEquals(SyncStatus.PENDING, receipt.syncStatus)

        // Verify database contains strictly 1 sale, cart cleared, stock deducted once, ledger matches cached stock
        val savedSales = repository.observeRecentSales().first()
        assertEquals(1, savedSales.size)
        assertEquals(1, savedSales.first().items.size)

        val remainingCart = repository.observeActiveCart().first()
        assertTrue(remainingCart.isEmpty())

        val updatedProduct = database.productDao().getProductById(cracker.id)!!
        assertEquals(initialStock - 5_000L, updatedProduct.currentStockMilli)

        val ledgerBalance = database.stockMovementDao().calculateLedgerBalanceMilli(cracker.id)
        assertEquals(updatedProduct.currentStockMilli, ledgerBalance)

        val pendingSync = repository.observePendingSyncCount().first()
        assertEquals(1, pendingSync)
    }

    @Test
    fun `ViewModel double-tap on onConfirmCashSale locks submission and saves single transaction`() = runBlocking {
        repository.getOrInitShopContext()
        val viewModel = SellViewModel(repository, CompleteCashSaleUseCase(repository))

        // Keep StateFlow active via background collector
        val collectorJob = launch { viewModel.uiState.collect {} }

        val egg = repository.observeProductsForBilling(null, "Egg", true).first().first()
        viewModel.onProductTapped(egg)

        // Wait for Room background query executor to emit the newly inserted cart draft item into uiState
        val cartLine = viewModel.uiState.first { it.cartItems.isNotEmpty() }.cartItems.first()
        viewModel.onOpenQuickQuantity(cartLine)
        viewModel.onQuickQuantityKey("5")
        viewModel.onConfirmQuickQuantity()

        // Wait for Room to emit updated quantity = 5 (5 eggs * Rs. 48.00 = Rs. 240.00)
        val updatedState = viewModel.uiState.first { it.totalCents == 240_00L }
        assertEquals(240_00L, updatedState.totalCents)

        viewModel.onOpenCheckout()
        viewModel.onSelectQuickDenomination(500L) // Rs. 500 tendered -> Rs. 260 change

        // Simulate frantic triple tap on Confirm Sale button
        viewModel.onConfirmCashSale()
        viewModel.onConfirmCashSale()
        viewModel.onConfirmCashSale()

        val completed = viewModel.uiState.first { it.completedReceipt != null }.completedReceipt
        assertNotNull(completed)
        assertEquals(240_00L, completed?.totalCents)
        assertEquals(260_00L, completed?.changeGivenCents)

        val allSales = repository.observeRecentSales().first { it.isNotEmpty() }
        assertEquals(1, allSales.size)

        collectorJob.cancelAndJoin()
    }

    @Test
    fun `app interruption and SQLite database reopen preserves active unbilled cart and completed sales`() = runBlocking {
        val context = ApplicationProvider.getApplicationContext<Context>()
        repository.getOrInitShopContext()

        val milk = repository.findProductByBarcode("4791045001123")!!
        val bread = repository.observeProductsForBilling(null, "Bread", true).first().first()

        // Complete 1 sale before interruption
        repository.setCartProductQuantity(milk.id, 1_000L)
        val saleRes = repository.completeCashSale(
            clientTransactionId = UUID.randomUUID().toString(),
            discountCents = 0L,
            cashReceivedCents = 1100_00L
        )
        assertTrue(saleRes is PosResult.Success)

        // Start a second customer's cart (3 breads = Rs. 450.00), then simulate sudden app termination!
        repository.setCartProductQuantity(bread.id, 3_000L)
        database.close()

        // Reopen fresh SQLite file & repository (cold restart after crash / battery pull / LMK kill)
        database = buildFileDatabase(context, dbFile)
        val restartedRepo = OfflinePosRepository(
            database = database,
            initializer = DatabaseInitializer(database, timeProvider),
            timeProvider = timeProvider
        )

        val recoveredCart = restartedRepo.observeActiveCart().first()
        assertEquals(1, recoveredCart.size)
        assertEquals(bread.id, recoveredCart.first().productId)
        assertEquals(3_000L, recoveredCart.first().quantityMilli)
        assertEquals(450_00L, recoveredCart.first().lineTotalCents)

        val persistedSales = restartedRepo.observeRecentSales().first()
        assertEquals(1, persistedSales.size)
        assertEquals(1050_00L, persistedSales.first().sale.totalCents)
    }

    @Test
    fun `insufficient cash or stock keeps cart intact and later product price change never alters historical sale`() = runBlocking {
        repository.getOrInitShopContext()
        val tea = repository.findProductByBarcode("4792022003013")!! // Rs. 460.00, stock 20

        repository.setCartProductQuantity(tea.id, 2_000L) // Rs. 920.00

        // Insufficient cash (Rs. 500 < Rs. 920) -> must fail and preserve cart!
        val underpaid = repository.completeCashSale(
            clientTransactionId = UUID.randomUUID().toString(),
            discountCents = 0L,
            cashReceivedCents = 500_00L
        )
        assertTrue(underpaid is PosResult.Error)
        assertEquals(1, repository.observeActiveCart().first().size)

        // Valid cash (Rs. 1,000) -> succeeds
        val valid = repository.completeCashSale(
            clientTransactionId = UUID.randomUUID().toString(),
            discountCents = 0L,
            cashReceivedCents = 1000_00L
        )
        assertTrue(valid is PosResult.Success)
        val saleId = (valid as PosResult.Success).data.saleId

        // Mutate product price from Rs. 460.00 -> Rs. 550.00
        val rawEntity = database.productDao().getProductById(tea.id)!!
        database.productDao().updateProduct(rawEntity.copy(sellingPriceCents = 550_00L))

        // Historical sale item snapshot must still record Rs. 460.00 and line total Rs. 920.00!
        val savedSale = database.saleDao().getSaleWithItemsById(saleId)!!
        assertEquals(460_00L, savedSale.items.first().unitPriceCentsSnapshot)
        assertEquals(920_00L, savedSale.items.first().lineTotalCents)
    }
}
