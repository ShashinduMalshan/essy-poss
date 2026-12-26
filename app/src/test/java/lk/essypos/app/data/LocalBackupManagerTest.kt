package lk.essypos.app.data

import android.content.Context
import app.cash.turbine.test
import androidx.room.Room
import androidx.room.withTransaction
import androidx.test.core.app.ApplicationProvider
import java.nio.charset.StandardCharsets
import java.util.UUID
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import lk.essypos.app.core.common.SystemTimeProvider
import lk.essypos.app.data.backup.InvalidBackupException
import lk.essypos.app.data.backup.LocalBackupManager
import lk.essypos.app.data.local.db.DatabaseInitializer
import lk.essypos.app.data.local.db.EssyPosDatabase
import lk.essypos.app.data.repository.OfflinePosRepository
import lk.essypos.app.domain.model.PosResult
import org.json.JSONObject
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
class LocalBackupManagerTest {
    private lateinit var context: Context
    private lateinit var database: EssyPosDatabase
    private lateinit var backupManager: LocalBackupManager
    private lateinit var originalShopId: String

    @Before
    fun setUp() = runBlocking {
        context = ApplicationProvider.getApplicationContext()
        database = newDatabase()
        backupManager = LocalBackupManager(context, database)
        originalShopId = DatabaseInitializer(database, SystemTimeProvider()).ensureInitialized()
    }

    @After
    fun tearDown() {
        database.close()
    }

    @Test
    fun `creates portable backup and restores all business records`() = runBlocking {
        val originalProduct = database.productDao().findByExactBarcode(originalShopId, "4791045001123")
        assertNotNull(originalProduct)
        val backup = backupManager.createBackupBytes()

        val preview = backupManager.validateBackup(backup)
        assertEquals(originalShopId, preview.shopId)
        assertTrue(preview.recordCount > 15)
        val root = JSONObject(String(backup, StandardCharsets.UTF_8))
        assertEquals(1, root.getInt("backupVersion"))
        assertEquals(2, root.getInt("databaseVersion"))
        assertTrue(root.getLong("createdAtEpochMs") > 0L)
        assertEquals(16, root.getJSONArray("tables").length())

        database.openHelper.writableDatabase.execSQL(
            "UPDATE products SET name = ? WHERE id = ?",
            arrayOf("Changed after export", originalProduct!!.id)
        )
        backupManager.restoreBackup(backup)

        val restoredProduct = database.productDao().getProductById(originalProduct.id)
        assertEquals(originalProduct.name, restoredProduct?.name)
        assertEquals(originalProduct.id, restoredProduct?.id)
        assertEquals(originalProduct.sellingPriceCents, restoredProduct?.sellingPriceCents)
    }

    @Test
    fun `rejects damaged and unsupported backups without changing live records`() = runBlocking {
        val product = database.productDao().findByExactBarcode(originalShopId, "4791045001123")!!
        val originalName = product.name
        val backup = backupManager.createBackupBytes()

        val damaged = backup.copyOf().also { it[it.lastIndex / 2] = (it[it.lastIndex / 2].toInt() xor 1).toByte() }
        assertInvalidBackup { backupManager.validateBackup(damaged) }

        val unsupported = JSONObject(String(backup, StandardCharsets.UTF_8))
            .put("backupVersion", 999)
            .toString()
            .toByteArray(StandardCharsets.UTF_8)
        assertInvalidBackup { backupManager.validateBackup(unsupported) }

        assertEquals(originalName, database.productDao().getProductById(product.id)?.name)
    }

    @Test
    fun `rejects backup from another shop and preserves current shop data`() = runBlocking {
        val localProduct = database.productDao().findByExactBarcode(originalShopId, "4791045001123")!!
        val otherDatabase = newDatabase()
        try {
            val otherShopId = DatabaseInitializer(otherDatabase, SystemTimeProvider()).ensureInitialized()
            val otherBackup = LocalBackupManager(context, otherDatabase).createBackupBytes()
            assertTrue(originalShopId != otherShopId)

            assertInvalidBackup { backupManager.restoreBackup(otherBackup) }

            assertEquals(originalShopId, database.shopDao().getPrimaryShop()?.id)
            assertNotNull(database.productDao().getProductById(localProduct.id))
        } finally {
            otherDatabase.close()
        }
    }

    @Test
    fun `rolls back partial restore when database write is interrupted`() = runBlocking {
        val product = database.productDao().findByExactBarcode(originalShopId, "4791045001123")!!
        val backup = backupManager.createBackupBytes()
        database.openHelper.writableDatabase.execSQL(
            "UPDATE products SET name = ? WHERE id = ?",
            arrayOf("Keep this live value", product.id)
        )
        database.openHelper.writableDatabase.execSQL(
            "CREATE TRIGGER fail_product_restore BEFORE INSERT ON products " +
                "BEGIN SELECT RAISE(ABORT, 'simulated interrupted restore'); END"
        )

        var failed = false
        try {
            backupManager.restoreBackup(backup)
        } catch (exception: Exception) {
            failed = true
        }

        assertTrue(failed)
        assertEquals("Keep this live value", database.productDao().getProductById(product.id)?.name)
        assertEquals(originalShopId, database.shopDao().getPrimaryShop()?.id)
    }

    @Test
    fun `restore notifies active Room observers`() = runBlocking {
        val originalName = database.shopDao().getPrimaryShop()!!.name
        val backup = backupManager.createBackupBytes()
        database.withTransaction {
            database.openHelper.writableDatabase.execSQL("UPDATE shops SET name = 'Changed'")
        }

        database.shopDao().observePrimaryShop().test {
            assertEquals("Changed", awaitItem()?.name)
            backupManager.restoreBackup(backup)
            assertEquals(originalName, awaitItem()?.name)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun `rejects changed file after preview even if replacement is valid`() = runBlocking {
        val original = backupManager.createBackupBytes()
        val preview = backupManager.validateBackup(original)
        database.withTransaction {
            database.openHelper.writableDatabase.execSQL("UPDATE shops SET name = 'Newer shop'")
        }
        val replacement = backupManager.createBackupBytes()
        backupManager.validateBackup(replacement)

        assertInvalidBackup { backupManager.restoreBackup(replacement, preview.fingerprint) }
        assertEquals("Newer shop", database.shopDao().getPrimaryShop()?.name)
    }

    @Test
    fun `rejects incomplete and non backup files without altering data`() = runBlocking {
        val backup = backupManager.createBackupBytes()
        assertInvalidBackup { backupManager.restoreBackup(backup.copyOf(backup.size / 2)) }
        assertInvalidBackup { backupManager.restoreBackup("not a backup".toByteArray()) }
        assertEquals(originalShopId, database.shopDao().getPrimaryShop()?.id)
    }

    @Test
    fun `restores sale payment ledger outbox and cart relationships`() = runBlocking {
        val timeProvider = SystemTimeProvider()
        val repository = OfflinePosRepository(database, DatabaseInitializer(database, timeProvider), timeProvider)
        val product = repository.findProductByBarcode("4791045001123")!!
        repository.setCartProductQuantity(product.id, 1_000L)
        val result = repository.completeCashSale(UUID.randomUUID().toString(), 0L, 110_000L)
        assertTrue(result is PosResult.Success)
        repository.setCartProductQuantity(product.id, 2_000L)
        val sale = repository.observeRecentSales().first().single()
        val expected = listOf("sales", "sale_items", "payments", "stock_movements", "sync_events", "cart_draft_items")
            .associateWith(::snapshotRows)
        val backup = backupManager.createBackupBytes()

        database.withTransaction {
            val sql = database.openHelper.writableDatabase
            sql.execSQL("DELETE FROM cart_draft_items")
            sql.execSQL("DELETE FROM sync_events")
            sql.execSQL("DELETE FROM sales")
            sql.execSQL("UPDATE products SET current_stock_milli = 0")
        }
        backupManager.restoreBackup(backup)

        assertEquals(sale.sale.id, repository.observeRecentSales().first().single().sale.id)
        expected.forEach { (table, rows) -> assertEquals(table, rows, snapshotRows(table)) }
        assertEquals(
            database.productDao().getProductById(product.id)!!.currentStockMilli,
            database.stockMovementDao().calculateLedgerBalanceMilli(product.id)
        )
    }

    @Test
    fun `supports explicit owner-confirmed fresh device restore via BackupStorageDestination`() = runBlocking {
        val otherDatabase = newDatabase()
        try {
            val otherInitializer = DatabaseInitializer(otherDatabase, SystemTimeProvider())
            val otherShopId = otherInitializer.ensureInitialized()
            val otherBackup = LocalBackupManager(context, otherDatabase, otherInitializer).createBackupBytes()

            var writtenBytes: ByteArray? = null
            val memoryDestination = object : lk.essypos.app.data.backup.BackupStorageDestination {
                override suspend fun writeBackupBytes(bytes: ByteArray) {
                    writtenBytes = bytes
                }
                override suspend fun readBackupBytes(): ByteArray = writtenBytes ?: otherBackup
            }

            val preview = backupManager.inspectFromDestination(memoryDestination)
            assertTrue(preview.isCrossShopReplacement)
            assertEquals(otherShopId, preview.shopId)

            // Explicit owner confirmation (allowCrossShopRestore = true) enables recovery after reinstall/new phone
            backupManager.restoreFromDestination(
                destination = memoryDestination,
                expectedFingerprint = preview.fingerprint,
                allowCrossShopRestore = true
            )
            assertEquals(otherShopId, database.shopDao().getPrimaryShop()?.id)
        } finally {
            otherDatabase.close()
        }
    }

    private fun snapshotRows(table: String): List<List<String?>> =
        database.openHelper.readableDatabase.query("SELECT * FROM \"$table\" ORDER BY rowid").use { cursor ->
            buildList {
                while (cursor.moveToNext()) {
                    add((0 until cursor.columnCount).map { if (cursor.isNull(it)) null else cursor.getString(it) })
                }
            }
        }

    private fun newDatabase(): EssyPosDatabase = Room.inMemoryDatabaseBuilder(
        context,
        EssyPosDatabase::class.java
    ).allowMainThreadQueries().build()

    private suspend fun assertInvalidBackup(block: suspend () -> Unit) {
        var rejected = false
        try {
            block()
        } catch (exception: InvalidBackupException) {
            rejected = true
        }
        assertTrue("Expected the backup to be rejected", rejected)
    }
}