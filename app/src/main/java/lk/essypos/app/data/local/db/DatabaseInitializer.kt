package lk.essypos.app.data.local.db

import androidx.room.withTransaction
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import lk.essypos.app.core.common.TimeProvider
import lk.essypos.app.core.security.CredentialHasher
import lk.essypos.app.data.local.entity.CategoryEntity
import lk.essypos.app.data.local.entity.DeviceEntity
import lk.essypos.app.data.local.entity.ProductEntity
import lk.essypos.app.data.local.entity.ShopEntity
import lk.essypos.app.data.local.entity.ShopMemberEntity
import lk.essypos.app.data.local.entity.StockMovementEntity
import lk.essypos.app.data.local.entity.UserEntity
import lk.essypos.app.domain.model.StockMovementType
import lk.essypos.app.domain.model.SyncStatus
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.domain.model.UserRole

/**
 * Ensures first-time shop onboarding works immediately offline with realistic Sri Lankan kade categories,
 * starter grocery SKUs (recorded cleanly via OPENING_STOCK ledger entries, never fake transient mocks),
 * and hashed Owner + Cashier accounts so multi-cashier switching works out-of-the-box.
 */
@Singleton
class DatabaseInitializer @Inject constructor(
    private val database: EssyPosDatabase,
    private val timeProvider: TimeProvider
) {
    private val mutex = Mutex()
    @Volatile
    private var initializedShopId: String? = null

    fun invalidateCachedShopId() {
        initializedShopId = null
    }

    suspend fun ensureInitialized(): String {
        initializedShopId?.let { return it }
        return mutex.withLock {
            initializedShopId?.let { return it }
            val existing = database.shopDao().getPrimaryShop()
            if (existing != null) {
                initializedShopId = existing.id
                return existing.id
            }
            seedDefaultSriLankanShop()
        }
    }

    private suspend fun seedDefaultSriLankanShop(): String {
        val now = timeProvider.nowEpochMs()
        val shopId = UUID.randomUUID().toString()
        val deviceId = UUID.randomUUID().toString()
        val ownerId = UUID.randomUUID().toString()
        val cashierId = UUID.randomUUID().toString()

        val ownerPinHash = CredentialHasher.hashSecret("1234".toCharArray())
        val cashierPinHash = CredentialHasher.hashSecret("0000".toCharArray())

        database.withTransaction {
            database.shopDao().insertShop(
                ShopEntity(
                    id = shopId,
                    name = "Sampath Grocery & Stores",
                    address = "Galle Road, Panadura",
                    phone = "0771234567",
                    currencyCode = "LKR",
                    timezoneId = "Asia/Colombo",
                    nextSaleSequence = 1L,
                    createdAtEpochMs = now,
                    updatedAtEpochMs = now
                )
            )

            database.shopDao().insertDevice(
                DeviceEntity(
                    id = deviceId,
                    shopId = shopId,
                    deviceName = "Counter Phone 1",
                    deviceCode = "C1",
                    lastSyncedAtEpochMs = null,
                    registeredAtEpochMs = now
                )
            )

            database.userDao().insertUser(
                UserEntity(
                    id = ownerId,
                    fullName = "Sampath Perera (Owner)",
                    phoneOrUsername = "owner",
                    pinHash = ownerPinHash,
                    passwordHash = ownerPinHash,
                    isActive = true,
                    createdAtEpochMs = now
                )
            )
            database.userDao().insertShopMember(
                ShopMemberEntity(
                    id = UUID.randomUUID().toString(),
                    shopId = shopId,
                    userId = ownerId,
                    role = UserRole.OWNER,
                    isActive = true,
                    createdAtEpochMs = now
                )
            )

            database.userDao().insertUser(
                UserEntity(
                    id = cashierId,
                    fullName = "Nimali Silva (Cashier)",
                    phoneOrUsername = "cashier1",
                    pinHash = cashierPinHash,
                    passwordHash = null,
                    isActive = true,
                    createdAtEpochMs = now
                )
            )
            database.userDao().insertShopMember(
                ShopMemberEntity(
                    id = UUID.randomUUID().toString(),
                    shopId = shopId,
                    userId = cashierId,
                    role = UserRole.CASHIER,
                    isActive = true,
                    createdAtEpochMs = now
                )
            )

            val catRice = CategoryEntity(UUID.randomUUID().toString(), shopId, "Rice & Pulses", 1, true, now, now)
            val catDairy = CategoryEntity(UUID.randomUUID().toString(), shopId, "Dairy & Bakery", 2, true, now, now)
            val catTea = CategoryEntity(UUID.randomUUID().toString(), shopId, "Tea & Beverages", 3, true, now, now)
            val catBiscuits = CategoryEntity(UUID.randomUUID().toString(), shopId, "Biscuits & Snacks", 4, true, now, now)
            val catCooking = CategoryEntity(UUID.randomUUID().toString(), shopId, "Spices & Cooking", 5, true, now, now)
            val catHousehold = CategoryEntity(UUID.randomUUID().toString(), shopId, "Soap & Household", 6, true, now, now)

            database.productDao().insertCategories(
                listOf(catRice, catDairy, catTea, catBiscuits, catCooking, catHousehold)
            )

            data class SeedProduct(
                val name: String,
                val barcode: String,
                val categoryId: String,
                val priceCents: Long,
                val costCents: Long,
                val stockMilli: Long,
                val minStockMilli: Long,
                val unit: UnitType,
                val initialPopularity: Long
            )

            val starterCatalog = listOf(
                SeedProduct("Nadu Rice (Loose)", "8901001000011", catRice.id, 220_00L, 195_00L, 50_000L, 10_000L, UnitType.KG, 25L),
                SeedProduct("Samba Rice 5kg Pack", "4792001001054", catRice.id, 1250_00L, 1140_00L, 15_000L, 4_000L, UnitType.PACK, 14L),
                SeedProduct("Red Dhal (Mysore Parippu)", "8901001000028", catRice.id, 310_00L, 275_00L, 35_000L, 8_000L, UnitType.KG, 30L),
                SeedProduct("White Sugar (Loose)", "8901001000035", catCooking.id, 260_00L, 235_00L, 40_000L, 10_000L, UnitType.KG, 28L),
                SeedProduct("Anchor Full Cream Milk 400g", "4791045001123", catDairy.id, 1050_00L, 980_00L, 24_000L, 6_000L, UnitType.PACK, 22L),
                SeedProduct("Farm Fresh Egg (White)", "8901001000042", catDairy.id, 48_00L, 42_00L, 120_000L, 30_000L, UnitType.PCS, 35L),
                SeedProduct("Roast Paan / Bread 450g", "8901001000059", catDairy.id, 150_00L, 125_00L, 18_000L, 5_000L, UnitType.PCS, 26L),
                SeedProduct("Ceylon Tea Dust 200g", "4792022003013", catTea.id, 460_00L, 410_00L, 20_000L, 5_000L, UnitType.PACK, 18L),
                SeedProduct("Milo Packet 180ml", "4791028004189", catTea.id, 130_00L, 112_00L, 36_000L, 10_000L, UnitType.PCS, 20L),
                SeedProduct("Munchee Cream Cracker 190g", "4791016001190", catBiscuits.id, 170_00L, 148_00L, 30_000L, 8_000L, UnitType.PACK, 24L),
                SeedProduct("Munchee Lemon Puff 200g", "4791016002203", catBiscuits.id, 200_00L, 175_00L, 22_000L, 5_000L, UnitType.PACK, 16L),
                SeedProduct("Coconut Oil 1L Bottle", "4792055001109", catCooking.id, 720_00L, 650_00L, 14_000L, 4_000L, UnitType.L, 15L),
                SeedProduct("Chilli Powder 100g", "4792033001107", catCooking.id, 190_00L, 155_00L, 25_000L, 6_000L, UnitType.PACK, 17L),
                SeedProduct("Sunlight Soap Bar 110g", "4791009001114", catHousehold.id, 145_00L, 128_00L, 40_000L, 10_000L, UnitType.PCS, 19L),
                SeedProduct("Signal Toothpaste 120g", "4791009002128", catHousehold.id, 260_00L, 228_00L, 8_000L, 10_000L, UnitType.PCS, 10L)
            )

            val productEntities = ArrayList<ProductEntity>(starterCatalog.size)
            val openingMovements = ArrayList<StockMovementEntity>(starterCatalog.size)

            for (seed in starterCatalog) {
                val productId = UUID.randomUUID().toString()
                productEntities.add(
                    ProductEntity(
                        id = productId,
                        shopId = shopId,
                        categoryId = seed.categoryId,
                        name = seed.name,
                        nameSearchKey = seed.name.trim().lowercase(),
                        barcode = seed.barcode,
                        sellingPriceCents = seed.priceCents,
                        costPriceCents = seed.costCents,
                        currentStockMilli = seed.stockMilli,
                        minStockMilli = seed.minStockMilli,
                        unitType = seed.unit,
                        salesCount = seed.initialPopularity,
                        lastSoldAtEpochMs = now,
                        isActive = true,
                        createdAtEpochMs = now,
                        updatedAtEpochMs = now
                    )
                )
                openingMovements.add(
                    StockMovementEntity(
                        id = UUID.randomUUID().toString(),
                        shopId = shopId,
                        productId = productId,
                        deviceId = deviceId,
                        userId = ownerId,
                        movementType = StockMovementType.OPENING_STOCK,
                        quantityDeltaMilli = seed.stockMilli,
                        balanceAfterMilli = seed.stockMilli,
                        referenceId = "INITIAL_ONBOARDING",
                        note = "Opening inventory",
                        syncStatus = SyncStatus.PENDING,
                        createdAtEpochMs = now
                    )
                )
            }

            database.productDao().insertProducts(productEntities)
            database.stockMovementDao().insertMovements(openingMovements)
        }

        initializedShopId = shopId
        return shopId
    }
}
