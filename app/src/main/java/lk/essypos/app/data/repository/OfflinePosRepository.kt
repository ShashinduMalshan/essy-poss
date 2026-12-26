package lk.essypos.app.data.repository

import androidx.room.withTransaction
import java.math.BigDecimal
import java.math.RoundingMode
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.emitAll
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import lk.essypos.app.core.common.LkrMoney
import lk.essypos.app.core.common.TimeProvider
import lk.essypos.app.core.security.CredentialHasher
import lk.essypos.app.data.local.dao.ActiveMemberProjection
import lk.essypos.app.data.local.dao.DailySummaryProjection
import lk.essypos.app.data.local.dao.SaleWithDetailsRelation
import lk.essypos.app.data.local.dao.StockMovementWithProductProjection
import lk.essypos.app.data.local.db.DatabaseInitializer
import lk.essypos.app.data.local.db.EssyPosDatabase
import lk.essypos.app.data.local.entity.CartDraftItemEntity
import lk.essypos.app.data.local.entity.PaymentEntity
import lk.essypos.app.data.local.entity.ProductEntity
import lk.essypos.app.data.local.entity.SaleEntity
import lk.essypos.app.data.local.entity.SaleItemEntity
import lk.essypos.app.data.local.entity.SaleRefundEntity
import lk.essypos.app.data.local.entity.SaleRefundItemEntity
import lk.essypos.app.data.local.entity.StockMovementEntity
import lk.essypos.app.data.local.entity.SyncEventEntity
import lk.essypos.app.domain.model.ActiveCashier
import lk.essypos.app.domain.model.CartLineItem
import lk.essypos.app.domain.model.CategorySummary
import lk.essypos.app.domain.model.CompletedRefundSummary
import lk.essypos.app.domain.model.CompletedSaleReceipt
import lk.essypos.app.domain.model.PaymentMethod
import lk.essypos.app.domain.model.PosResult
import lk.essypos.app.domain.model.ProductItem
import lk.essypos.app.domain.model.RefundLineRequest
import lk.essypos.app.domain.model.RefundableSaleItemInfo
import lk.essypos.app.domain.model.SaleStatus
import lk.essypos.app.domain.model.ShopContext
import lk.essypos.app.domain.model.StockMovementType
import lk.essypos.app.domain.model.SyncEntityType
import lk.essypos.app.domain.model.SyncOperation
import lk.essypos.app.domain.model.SyncStatus
import lk.essypos.app.domain.model.UnitType
import lk.essypos.app.domain.model.UserRole
import lk.essypos.app.domain.repository.PosRepository
import org.json.JSONArray
import org.json.JSONObject

@Singleton
@OptIn(ExperimentalCoroutinesApi::class)
class OfflinePosRepository @Inject constructor(
    private val database: EssyPosDatabase,
    private val initializer: DatabaseInitializer,
    private val timeProvider: TimeProvider
) : PosRepository {

    private val checkoutMutex = Mutex()
    private val selectedCashierId = MutableStateFlow<String?>(null)

    override suspend fun getOrInitShopContext(): ShopContext {
        val shopId = initializer.ensureInitialized()
        val shop = database.shopDao().getPrimaryShop()
            ?: error("Primary shop missing after initialization")
        val device = database.shopDao().getPrimaryDevice(shopId)
            ?: error("Primary device missing after initialization")
        return ShopContext(
            shopId = shop.id,
            shopName = shop.name,
            deviceId = device.id,
            deviceCode = device.deviceCode,
            lastSyncedAtEpochMs = device.lastSyncedAtEpochMs
        )
    }

    override fun observeShopCashiers(): Flow<List<ActiveCashier>> = flow {
        val shopId = initializer.ensureInitialized()
        emitAll(
            database.userDao().observeActiveShopMembers(shopId).map { list ->
                list.map { ActiveCashier(it.userId, it.fullName, it.role) }
            }
        )
    }

    override val activeCashier: Flow<ActiveCashier?> = combine(
        observeShopCashiers(),
        selectedCashierId
    ) { members, chosenId ->
        members.firstOrNull { it.userId == chosenId } ?: members.firstOrNull()
    }

    override suspend fun switchCashierWithPin(userId: String, pin: CharArray): PosResult<ActiveCashier> {
        val shopId = initializer.ensureInitialized()
        val members = database.userDao().getActiveShopMembers(shopId)
        val target = members.firstOrNull { it.userId == userId }
            ?: return PosResult.Error("Cashier account not found.")

        val valid = CredentialHasher.verifySecret(pin, target.pinHash)
        pin.fill('\u0000')
        if (!valid) {
            return PosResult.Error("Incorrect PIN. Please try again.")
        }
        selectedCashierId.value = target.userId
        return PosResult.Success(ActiveCashier(target.userId, target.fullName, target.role))
    }

    override fun observeCategories(): Flow<List<CategorySummary>> = flow {
        val shopId = initializer.ensureInitialized()
        emitAll(
            database.productDao().observeCategories(shopId).map { list ->
                list.map { CategorySummary(it.id, it.name) }
            }
        )
    }

    override fun observeProductsForBilling(
        categoryId: String?,
        rawQuery: String,
        preferFrequent: Boolean
    ): Flow<List<ProductItem>> = flow {
        val shopId = initializer.ensureInitialized()
        val trimmed = rawQuery.trim()
        val normalized = escapeLikeLiteral(trimmed.lowercase())
        val preferFlag = if (preferFrequent) 1 else 0

        val isNumericBarcodeQuery = trimmed.length >= 4 && trimmed.all { it.isDigit() }

        val sourceFlow = when {
            normalized.isEmpty() -> {
                database.productDao().observeProductsFiltered(
                    shopId = shopId,
                    categoryId = categoryId,
                    preferFrequent = preferFlag,
                    limit = 80
                )
            }
            isNumericBarcodeQuery -> {
                database.productDao().observeProductsByBarcodePrefix(
                    shopId = shopId,
                    categoryId = categoryId,
                    rawQuery = trimmed,
                    barcodeLowerBound = trimmed,
                    barcodeUpperBound = "$trimmed\uFFFF",
                    limit = 80
                )
            }
            else -> {
                database.productDao().observeProductsByNameSearch(
                    shopId = shopId,
                    categoryId = categoryId,
                    prefixPattern = "$normalized%",
                    substringPattern = "%$normalized%",
                    preferFrequent = preferFlag,
                    limit = 80
                )
            }
        }

        emitAll(sourceFlow.map { entities -> entities.map { it.toDomain() } })
    }

    override fun observeProductsForManagement(
        includeInactive: Boolean,
        rawQuery: String
    ): Flow<List<ProductItem>> = flow {
        val shopId = initializer.ensureInitialized()
        val trimmed = rawQuery.trim()
        val normalized = escapeLikeLiteral(trimmed.lowercase())
        val substringPattern = if (normalized.isEmpty()) "%" else "%$normalized%"

        emitAll(
            database.productDao().observeProductsForManagement(
                shopId = shopId,
                includeInactive = if (includeInactive) 1 else 0,
                rawQuery = trimmed,
                searchQuery = normalized,
                substringPattern = substringPattern
            ).map { list -> list.map { it.toDomain() } }
        )
    }

    override suspend fun findProductByBarcode(barcode: String): ProductItem? {
        val cleaned = barcode.trim()
        if (cleaned.isEmpty()) return null
        val shopId = initializer.ensureInitialized()
        return database.productDao().findByExactBarcode(shopId, cleaned)?.toDomain()
    }

    override fun observeLowStockProducts(): Flow<List<ProductItem>> = flow {
        val shopId = initializer.ensureInitialized()
        emitAll(
            database.productDao().observeLowStockProducts(shopId).map { list ->
                list.map { it.toDomain() }
            }
        )
    }

    override suspend fun addNewProduct(
        name: String,
        barcode: String?,
        categoryId: String?,
        sellingPriceCents: Long,
        costPriceCents: Long?,
        openingStockMilli: Long,
        minStockMilli: Long,
        unitType: UnitType
    ): PosResult<ProductItem> {
        val trimmedName = name.trim()
        if (trimmedName.isEmpty()) {
            return PosResult.Error("Product name is required.")
        }
        if (sellingPriceCents <= 0L) {
            return PosResult.Error("Selling price must be greater than Rs. 0.00.")
        }
        if (openingStockMilli < 0L || minStockMilli < 0L) {
            return PosResult.Error("Stock values cannot be negative.")
        }

        val ctx = getOrInitShopContext()
        val activeMember = resolveCurrentActiveMember(ctx.shopId)
            ?: return PosResult.Error("No active user account configured.")
        if (!canManageCatalogAndInventory(activeMember.role)) {
            return PosResult.Error("Permission denied: only Owner or Manager can manage products.")
        }

        val normalizedBarcode = barcode?.trim()?.takeIf { it.isNotEmpty() }
        if (normalizedBarcode != null) {
            val duplicates = database.productDao().countByBarcode(ctx.shopId, normalizedBarcode)
            if (duplicates > 0) {
                return PosResult.Error("Barcode $normalizedBarcode is already assigned to another product.")
            }
        }

        val cashier = activeMember.userId
        val now = timeProvider.nowEpochMs()
        val productId = UUID.randomUUID().toString()

        val productEntity = ProductEntity(
            id = productId,
            shopId = ctx.shopId,
            categoryId = categoryId,
            name = trimmedName,
            nameSearchKey = trimmedName.lowercase(),
            barcode = normalizedBarcode,
            sellingPriceCents = sellingPriceCents,
            costPriceCents = costPriceCents,
            currentStockMilli = openingStockMilli,
            minStockMilli = minStockMilli,
            unitType = unitType,
            salesCount = 0L,
            lastSoldAtEpochMs = null,
            isActive = true,
            createdAtEpochMs = now,
            updatedAtEpochMs = now
        )

        return try {
            database.withTransaction {
                database.productDao().insertProduct(productEntity)
                if (openingStockMilli > 0L) {
                    database.stockMovementDao().insertMovement(
                        StockMovementEntity(
                            id = UUID.randomUUID().toString(),
                            shopId = ctx.shopId,
                            productId = productId,
                            deviceId = ctx.deviceId,
                            userId = cashier,
                            movementType = StockMovementType.OPENING_STOCK,
                            quantityDeltaMilli = openingStockMilli,
                            balanceAfterMilli = openingStockMilli,
                            referenceId = productId,
                            note = "Opening stock",
                            syncStatus = SyncStatus.PENDING,
                            createdAtEpochMs = now
                        )
                    )
                }
                database.syncEventDao().insertSyncEvent(
                    SyncEventEntity(
                        eventId = UUID.randomUUID().toString(),
                        shopId = ctx.shopId,
                        deviceId = ctx.deviceId,
                        entityType = SyncEntityType.PRODUCT,
                        entityId = productId,
                        operation = SyncOperation.CREATE,
                        payloadJson = JSONObject()
                            .put("productId", productId)
                            .put("name", trimmedName)
                            .put("barcode", normalizedBarcode ?: JSONObject.NULL)
                            .put("sellingPriceCents", sellingPriceCents)
                            .put("openingStockMilli", openingStockMilli)
                            .toString(),
                        syncStatus = SyncStatus.PENDING,
                        createdAtEpochMs = now,
                        updatedAtEpochMs = now
                    )
                )
            }
            PosResult.Success(productEntity.toDomain())
        } catch (_: Exception) {
            PosResult.Error("Could not save product locally. Please check your inputs.")
        }
    }

    override suspend fun updateExistingProduct(
        productId: String,
        name: String,
        barcode: String?,
        categoryId: String?,
        sellingPriceCents: Long,
        costPriceCents: Long?,
        minStockMilli: Long,
        unitType: UnitType
    ): PosResult<ProductItem> {
        val trimmedName = name.trim()
        if (trimmedName.isEmpty()) {
            return PosResult.Error("Product name is required.")
        }
        if (sellingPriceCents <= 0L) {
            return PosResult.Error("Selling price must be greater than Rs. 0.00.")
        }
        if (costPriceCents != null && costPriceCents < 0L) {
            return PosResult.Error("Cost price cannot be negative.")
        }
        if (minStockMilli < 0L) {
            return PosResult.Error("Minimum stock alert level cannot be negative.")
        }

        val ctx = getOrInitShopContext()
        val activeMember = resolveCurrentActiveMember(ctx.shopId)
            ?: return PosResult.Error("No active user account configured.")
        if (!canManageCatalogAndInventory(activeMember.role)) {
            return PosResult.Error("Permission denied: only Owner or Manager can edit products.")
        }

        val normalizedBarcode = barcode?.trim()?.takeIf { it.isNotEmpty() }
        val now = timeProvider.nowEpochMs()

        return try {
            database.withTransaction {
                val existing = database.productDao().getProductById(productId)
                    ?: return@withTransaction PosResult.Error("Product not found.")
                if (existing.shopId != ctx.shopId) {
                    return@withTransaction PosResult.Error("Product belongs to another shop.")
                }

                if (normalizedBarcode != null) {
                    val duplicates = database.productDao().countByBarcode(
                        shopId = ctx.shopId,
                        barcode = normalizedBarcode,
                        excludeId = productId
                    )
                    if (duplicates > 0) {
                        return@withTransaction PosResult.Error(
                            "Barcode $normalizedBarcode is already assigned to another product."
                        )
                    }
                }

                // Historical sale_items store snapshotted prices, so updating ProductEntity never alters past sales!
                val updated = existing.copy(
                    categoryId = categoryId,
                    name = trimmedName,
                    nameSearchKey = trimmedName.lowercase(),
                    barcode = normalizedBarcode,
                    sellingPriceCents = sellingPriceCents,
                    costPriceCents = costPriceCents,
                    minStockMilli = minStockMilli,
                    unitType = unitType,
                    updatedAtEpochMs = now
                )
                database.productDao().updateProduct(updated)

                database.syncEventDao().insertSyncEvent(
                    SyncEventEntity(
                        eventId = UUID.randomUUID().toString(),
                        shopId = ctx.shopId,
                        deviceId = ctx.deviceId,
                        entityType = SyncEntityType.PRODUCT,
                        entityId = productId,
                        operation = SyncOperation.UPDATE,
                        payloadJson = JSONObject()
                            .put("productId", productId)
                            .put("name", trimmedName)
                            .put("barcode", normalizedBarcode ?: JSONObject.NULL)
                            .put("categoryId", categoryId ?: JSONObject.NULL)
                            .put("sellingPriceCents", sellingPriceCents)
                            .put("costPriceCents", costPriceCents ?: JSONObject.NULL)
                            .put("minStockMilli", minStockMilli)
                            .put("unitType", unitType.name)
                            .toString(),
                        syncStatus = SyncStatus.PENDING,
                        createdAtEpochMs = now,
                        updatedAtEpochMs = now
                    )
                )

                PosResult.Success(updated.toDomain())
            }
        } catch (_: Exception) {
            PosResult.Error("Could not update product locally.")
        }
    }

    override suspend fun setProductActiveStatus(
        productId: String,
        isActive: Boolean
    ): PosResult<ProductItem> {
        val ctx = getOrInitShopContext()
        val activeMember = resolveCurrentActiveMember(ctx.shopId)
            ?: return PosResult.Error("No active user account configured.")
        if (!canManageCatalogAndInventory(activeMember.role)) {
            return PosResult.Error("Permission denied: only Owner or Manager can activate or deactivate products.")
        }

        val now = timeProvider.nowEpochMs()
        return try {
            database.withTransaction {
                val existing = database.productDao().getProductById(productId)
                    ?: return@withTransaction PosResult.Error("Product not found.")
                if (existing.shopId != ctx.shopId) {
                    return@withTransaction PosResult.Error("Product belongs to another shop.")
                }

                // Never permanently delete products (preserves historical sale_items & stock_movements FK integrity)
                database.productDao().setProductActiveStatus(productId, isActive, now)
                if (!isActive) {
                    // Remove deactivated item from any unbilled cart draft so it cannot be accidentally billed
                    database.cartDraftDao().deleteDraftItem(ctx.shopId, productId)
                }

                val updated = existing.copy(isActive = isActive, updatedAtEpochMs = now)
                database.syncEventDao().insertSyncEvent(
                    SyncEventEntity(
                        eventId = UUID.randomUUID().toString(),
                        shopId = ctx.shopId,
                        deviceId = ctx.deviceId,
                        entityType = SyncEntityType.PRODUCT,
                        entityId = productId,
                        operation = SyncOperation.UPDATE,
                        payloadJson = JSONObject()
                            .put("productId", productId)
                            .put("isActive", isActive)
                            .toString(),
                        syncStatus = SyncStatus.PENDING,
                        createdAtEpochMs = now,
                        updatedAtEpochMs = now
                    )
                )
                PosResult.Success(updated.toDomain())
            }
        } catch (_: Exception) {
            PosResult.Error("Could not change product active status.")
        }
    }

    override suspend fun recordStockAdjustment(
        productId: String,
        movementType: StockMovementType,
        quantityDeltaMilli: Long,
        note: String?
    ): PosResult<Unit> {
        if (quantityDeltaMilli == 0L) {
            return PosResult.Error("Quantity adjustment cannot be zero.")
        }
        val ctx = getOrInitShopContext()
        val activeMember = resolveCurrentActiveMember(ctx.shopId)
            ?: return PosResult.Error("No active user account configured.")
        if (!canManageCatalogAndInventory(activeMember.role)) {
            return PosResult.Error("Permission denied: only Owner or Manager can adjust stock.")
        }
        val userId = activeMember.userId
        val now = timeProvider.nowEpochMs()

        return try {
            database.withTransaction {
                val product = database.productDao().getProductById(productId)
                    ?: throw IllegalArgumentException("Product not found")
                val newBalance = product.currentStockMilli + quantityDeltaMilli
                if (newBalance < 0L) {
                    throw IllegalStateException("Resulting stock cannot be negative.")
                }
                database.productDao().applyStockAndSaleStatsDelta(
                    productId = productId,
                    deltaMilli = quantityDeltaMilli,
                    salesCountIncrement = 0L,
                    soldAtEpochMs = null,
                    updatedAtEpochMs = now
                )
                val movementId = UUID.randomUUID().toString()
                database.stockMovementDao().insertMovement(
                    StockMovementEntity(
                        id = movementId,
                        shopId = ctx.shopId,
                        productId = productId,
                        deviceId = ctx.deviceId,
                        userId = userId,
                        movementType = movementType,
                        quantityDeltaMilli = quantityDeltaMilli,
                        balanceAfterMilli = newBalance,
                        referenceId = null,
                        note = note?.trim()?.takeIf { it.isNotEmpty() },
                        syncStatus = SyncStatus.PENDING,
                        createdAtEpochMs = now
                    )
                )
                database.syncEventDao().insertSyncEvent(
                    SyncEventEntity(
                        eventId = UUID.randomUUID().toString(),
                        shopId = ctx.shopId,
                        deviceId = ctx.deviceId,
                        entityType = SyncEntityType.STOCK_MOVEMENT,
                        entityId = movementId,
                        operation = SyncOperation.CREATE,
                        payloadJson = JSONObject()
                            .put("movementId", movementId)
                            .put("productId", productId)
                            .put("movementType", movementType.name)
                            .put("quantityDeltaMilli", quantityDeltaMilli)
                            .toString(),
                        syncStatus = SyncStatus.PENDING,
                        createdAtEpochMs = now,
                        updatedAtEpochMs = now
                    )
                )
            }
            PosResult.Success(Unit)
        } catch (e: IllegalStateException) {
            PosResult.Error(e.message ?: "Stock adjustment rejected.")
        } catch (_: Exception) {
            PosResult.Error("Unable to update stock locally.")
        }
    }

    override fun observeActiveCart(): Flow<List<CartLineItem>> = flow {
        val shopId = initializer.ensureInitialized()
        emitAll(
            database.cartDraftDao().observeCartDraft(shopId).map { rows ->
                rows.map { row ->
                    CartLineItem(
                        productId = row.productId,
                        name = row.name,
                        unitPriceCents = row.sellingPriceCents,
                        currentStockMilli = row.currentStockMilli,
                        unitType = row.unitType,
                        quantityMilli = row.quantityMilli,
                        lineTotalCents = LkrMoney.lineTotalCents(row.sellingPriceCents, row.quantityMilli)
                    )
                }
            }
        )
    }

    override suspend fun incrementCartProduct(productId: String, stepMilli: Long) {
        val shopId = initializer.ensureInitialized()
        val now = timeProvider.nowEpochMs()
        database.withTransaction {
            val existing = database.cartDraftDao().getDraftItem(shopId, productId)
            if (existing == null) {
                if (stepMilli > 0L) {
                    val nextOrder = database.cartDraftDao().getMaxOrder(shopId) + 1L
                    database.cartDraftDao().upsertDraftItem(
                        CartDraftItemEntity(
                            shopId = shopId,
                            productId = productId,
                            quantityMilli = stepMilli,
                            addedOrder = nextOrder,
                            updatedAtEpochMs = now
                        )
                    )
                }
            } else {
                val updatedQty = existing.quantityMilli + stepMilli
                if (updatedQty <= 0L) {
                    database.cartDraftDao().deleteDraftItem(shopId, productId)
                } else {
                    database.cartDraftDao().upsertDraftItem(
                        existing.copy(quantityMilli = updatedQty, updatedAtEpochMs = now)
                    )
                }
            }
        }
    }

    override suspend fun setCartProductQuantity(productId: String, quantityMilli: Long) {
        val shopId = initializer.ensureInitialized()
        if (quantityMilli <= 0L) {
            database.cartDraftDao().deleteDraftItem(shopId, productId)
            return
        }
        val now = timeProvider.nowEpochMs()
        database.withTransaction {
            val existing = database.cartDraftDao().getDraftItem(shopId, productId)
            val order = existing?.addedOrder ?: (database.cartDraftDao().getMaxOrder(shopId) + 1L)
            database.cartDraftDao().upsertDraftItem(
                CartDraftItemEntity(
                    shopId = shopId,
                    productId = productId,
                    quantityMilli = quantityMilli,
                    addedOrder = order,
                    updatedAtEpochMs = now
                )
            )
        }
    }

    override suspend fun removeCartProduct(productId: String) {
        val shopId = initializer.ensureInitialized()
        database.cartDraftDao().deleteDraftItem(shopId, productId)
    }

    override suspend fun clearCart() {
        val shopId = initializer.ensureInitialized()
        database.cartDraftDao().clearDraft(shopId)
    }

    /**
     * Two-layer duplicate-sale protection:
     * 1) In-process coroutine Mutex serializes rapid concurrent taps.
     * 2) SQLite UNIQUE index on sales.client_transaction_id guarantees idempotency across retries.
     */
    override suspend fun completeCashSale(
        clientTransactionId: String,
        discountCents: Long,
        cashReceivedCents: Long
    ): PosResult<CompletedSaleReceipt> = checkoutMutex.withLock {
        if (clientTransactionId.isBlank()) {
            return@withLock PosResult.Error("Invalid checkout session.")
        }
        if (discountCents < 0L) {
            return@withLock PosResult.Error("Discount cannot be negative.")
        }

        val ctx = getOrInitShopContext()
        val members = database.userDao().getActiveShopMembers(ctx.shopId)
        val activeMember = members.firstOrNull { it.userId == selectedCashierId.value }
            ?: members.firstOrNull()
            ?: return@withLock PosResult.Error("No active cashier account configured.")

        // Fast idempotency check: if already committed under this clientTransactionId, return existing receipt.
        val alreadySaved = database.saleDao().findByClientTransactionId(clientTransactionId)
        if (alreadySaved != null) {
            val existingWithItems = database.saleDao().getSaleWithItemsById(alreadySaved.id)
            return@withLock PosResult.Success(
                CompletedSaleReceipt(
                    saleId = alreadySaved.id,
                    saleNumber = alreadySaved.saleNumber,
                    cashierName = activeMember.fullName,
                    createdAtEpochMs = alreadySaved.createdAtEpochMs,
                    itemCount = existingWithItems?.items?.size ?: 0,
                    subtotalCents = alreadySaved.subtotalCents,
                    discountCents = alreadySaved.discountCents,
                    totalCents = alreadySaved.totalCents,
                    cashReceivedCents = alreadySaved.amountPaidCents,
                    changeGivenCents = alreadySaved.changeGivenCents,
                    syncStatus = alreadySaved.syncStatus
                )
            )
        }

        return@withLock try {
            database.withTransaction {
                // Re-check inside SQLite transaction
                val txExisting = database.saleDao().findByClientTransactionId(clientTransactionId)
                if (txExisting != null) {
                    val details = database.saleDao().getSaleWithItemsById(txExisting.id)
                    return@withTransaction PosResult.Success(
                        CompletedSaleReceipt(
                            saleId = txExisting.id,
                            saleNumber = txExisting.saleNumber,
                            cashierName = activeMember.fullName,
                            createdAtEpochMs = txExisting.createdAtEpochMs,
                            itemCount = details?.items?.size ?: 0,
                            subtotalCents = txExisting.subtotalCents,
                            discountCents = txExisting.discountCents,
                            totalCents = txExisting.totalCents,
                            cashReceivedCents = txExisting.amountPaidCents,
                            changeGivenCents = txExisting.changeGivenCents,
                            syncStatus = txExisting.syncStatus
                        )
                    )
                }

                // Read authoritative cart draft and fresh product snapshots inside the transaction
                val shop = database.shopDao().getPrimaryShop()
                    ?: throw IllegalStateException("Shop record missing.")
                val now = timeProvider.nowEpochMs()

                // Query current cart draft items directly
                val draftRows = queryCartDraftSnapshotSync(ctx.shopId)
                if (draftRows.isEmpty()) {
                    return@withTransaction PosResult.Error("Cart is empty. Add items before checkout.")
                }

                val productsById = database.productDao()
                    .getProductsByIds(draftRows.map { it.productId })
                    .associateBy { it.id }

                var subtotalCents = 0L
                for (draft in draftRows) {
                    val product = productsById[draft.productId]
                        ?: return@withTransaction PosResult.Error("One or more items are no longer available.")
                    if (!product.isActive) {
                        return@withTransaction PosResult.Error("${product.name} is inactive and cannot be sold.")
                    }
                    if (product.currentStockMilli < draft.quantityMilli) {
                        val available = LkrMoney.formatQuantity(product.currentStockMilli.coerceAtLeast(0L))
                        return@withTransaction PosResult.Error(
                            "Insufficient stock for ${product.name} (Available: $available ${product.unitType.displayLabel})."
                        )
                    }
                    subtotalCents += LkrMoney.lineTotalCents(product.sellingPriceCents, draft.quantityMilli)
                }

                if (discountCents > subtotalCents) {
                    return@withTransaction PosResult.Error("Discount cannot exceed subtotal.")
                }

                val totalCents = subtotalCents - discountCents
                if (cashReceivedCents < totalCents) {
                    val shortfall = LkrMoney.format(totalCents - cashReceivedCents)
                    return@withTransaction PosResult.Error("Cash received is insufficient (Short by $shortfall).")
                }

                val changeGivenCents = cashReceivedCents - totalCents
                val saleId = UUID.randomUUID().toString()
                val datePart = timeProvider.formatCompactDateForReceipt(now)
                val saleNumber = "${ctx.deviceCode}-$datePart-${shop.nextSaleSequence.toString().padStart(4, '0')}"

                database.shopDao().incrementSaleSequence(ctx.shopId, now)

                val saleEntity = SaleEntity(
                    id = saleId,
                    shopId = ctx.shopId,
                    deviceId = ctx.deviceId,
                    cashierId = activeMember.userId,
                    customerId = null,
                    saleNumber = saleNumber,
                    clientTransactionId = clientTransactionId,
                    status = SaleStatus.COMPLETED,
                    subtotalCents = subtotalCents,
                    discountCents = discountCents,
                    totalCents = totalCents,
                    amountPaidCents = cashReceivedCents,
                    changeGivenCents = changeGivenCents,
                    paymentMethod = PaymentMethod.CASH,
                    syncStatus = SyncStatus.PENDING,
                    reversalOfSaleId = null,
                    createdAtEpochMs = now
                )
                database.saleDao().insertSale(saleEntity)

                val saleItems = ArrayList<SaleItemEntity>(draftRows.size)
                val stockMovements = ArrayList<StockMovementEntity>(draftRows.size)
                val itemsJson = JSONArray()

                for (draft in draftRows) {
                    val product = productsById.getValue(draft.productId)
                    val lineTotal = LkrMoney.lineTotalCents(product.sellingPriceCents, draft.quantityMilli)
                    val saleItemId = UUID.randomUUID().toString()

                    saleItems.add(
                        SaleItemEntity(
                            id = saleItemId,
                            saleId = saleId,
                            productId = product.id,
                            productNameSnapshot = product.name,
                            unitTypeSnapshot = product.unitType,
                            unitPriceCentsSnapshot = product.sellingPriceCents,
                            unitCostCentsSnapshot = product.costPriceCents,
                            quantityMilli = draft.quantityMilli,
                            lineDiscountCents = 0L,
                            lineTotalCents = lineTotal
                        )
                    )

                    val balanceAfter = product.currentStockMilli - draft.quantityMilli
                    database.productDao().applyStockAndSaleStatsDelta(
                        productId = product.id,
                        deltaMilli = -draft.quantityMilli,
                        salesCountIncrement = 1L,
                        soldAtEpochMs = now,
                        updatedAtEpochMs = now
                    )

                    stockMovements.add(
                        StockMovementEntity(
                            id = UUID.randomUUID().toString(),
                            shopId = ctx.shopId,
                            productId = product.id,
                            deviceId = ctx.deviceId,
                            userId = activeMember.userId,
                            movementType = StockMovementType.SALE,
                            quantityDeltaMilli = -draft.quantityMilli,
                            balanceAfterMilli = balanceAfter,
                            referenceId = saleId,
                            note = "Sale $saleNumber",
                            syncStatus = SyncStatus.PENDING,
                            createdAtEpochMs = now
                        )
                    )

                    itemsJson.put(
                        JSONObject()
                            .put("saleItemId", saleItemId)
                            .put("productId", product.id)
                            .put("unitPriceCents", product.sellingPriceCents)
                            .put("quantityMilli", draft.quantityMilli)
                            .put("lineTotalCents", lineTotal)
                    )
                }

                database.saleDao().insertSaleItems(saleItems)

                database.saleDao().insertPayment(
                    PaymentEntity(
                        id = UUID.randomUUID().toString(),
                        saleId = saleId,
                        shopId = ctx.shopId,
                        method = PaymentMethod.CASH,
                        amountTenderedCents = cashReceivedCents,
                        changeGivenCents = changeGivenCents,
                        netAmountCents = totalCents,
                        createdAtEpochMs = now
                    )
                )

                database.stockMovementDao().insertMovements(stockMovements)

                val outboxPayload = JSONObject()
                    .put("saleId", saleId)
                    .put("saleNumber", saleNumber)
                    .put("clientTransactionId", clientTransactionId)
                    .put("shopId", ctx.shopId)
                    .put("deviceId", ctx.deviceId)
                    .put("cashierId", activeMember.userId)
                    .put("subtotalCents", subtotalCents)
                    .put("discountCents", discountCents)
                    .put("totalCents", totalCents)
                    .put("cashReceivedCents", cashReceivedCents)
                    .put("changeGivenCents", changeGivenCents)
                    .put("createdAtEpochMs", now)
                    .put("items", itemsJson)
                    .toString()

                database.syncEventDao().insertSyncEvent(
                    SyncEventEntity(
                        eventId = UUID.randomUUID().toString(),
                        shopId = ctx.shopId,
                        deviceId = ctx.deviceId,
                        entityType = SyncEntityType.SALE,
                        entityId = saleId,
                        operation = SyncOperation.CREATE,
                        payloadJson = outboxPayload,
                        syncStatus = SyncStatus.PENDING,
                        createdAtEpochMs = now,
                        updatedAtEpochMs = now
                    )
                )

                // Clear cart ONLY inside the committing transaction after all records are staged
                database.cartDraftDao().clearDraft(ctx.shopId)

                PosResult.Success(
                    CompletedSaleReceipt(
                        saleId = saleId,
                        saleNumber = saleNumber,
                        cashierName = activeMember.fullName,
                        createdAtEpochMs = now,
                        itemCount = saleItems.size,
                        subtotalCents = subtotalCents,
                        discountCents = discountCents,
                        totalCents = totalCents,
                        cashReceivedCents = cashReceivedCents,
                        changeGivenCents = changeGivenCents,
                        syncStatus = SyncStatus.PENDING
                    )
                )
            }
        } catch (_: Exception) {
            PosResult.Error("Checkout could not be saved locally. Your cart is safe—please retry.")
        }
    }

    override suspend fun getRefundableSaleItems(saleId: String): List<RefundableSaleItemInfo> {
        val saleDetails = database.saleDao().getSaleWithItemsById(saleId) ?: return emptyList()
        val refundedMap = database.saleDao().getRefundedTotalsBySaleItem(saleId)
            .associateBy { it.originalSaleItemId }

        val subtotal = saleDetails.sale.subtotalCents
        val total = saleDetails.sale.totalCents

        return saleDetails.items.map { item ->
            val netLineTotalCents = calculateDiscountAdjustedLineTotal(
                itemLineTotalCents = item.lineTotalCents,
                saleSubtotalCents = subtotal,
                saleTotalCents = total
            )
            val prev = refundedMap[item.id]
            val refundedQty = prev?.totalRefundedMilli ?: 0L
            val refundedCents = prev?.totalRefundedCents ?: 0L
            val remainingQty = (item.quantityMilli - refundedQty).coerceAtLeast(0L)

            RefundableSaleItemInfo(
                saleItemId = item.id,
                productId = item.productId,
                productName = item.productNameSnapshot,
                unitType = item.unitTypeSnapshot,
                unitPriceCents = item.unitPriceCentsSnapshot,
                soldQuantityMilli = item.quantityMilli,
                alreadyRefundedQuantityMilli = refundedQty,
                remainingRefundableQuantityMilli = remainingQty,
                lineTotalCents = netLineTotalCents,
                alreadyRefundedCents = refundedCents
            )
        }
    }

    override suspend fun refundSale(
        originalSaleId: String,
        lineRequests: List<RefundLineRequest>,
        reason: String,
        returnToStock: Boolean
    ): PosResult<CompletedRefundSummary> = checkoutMutex.withLock {
        val trimmedReason = reason.trim()
        if (trimmedReason.isEmpty()) {
            return@withLock PosResult.Error("A refund reason is required.")
        }
        val activeRequests = lineRequests.filter { it.quantityToRefundMilli > 0L }
        if (activeRequests.isEmpty()) {
            return@withLock PosResult.Error("Select at least one item quantity to refund.")
        }

        val ctx = getOrInitShopContext()
        val activeMember = resolveCurrentActiveMember(ctx.shopId)
            ?: return@withLock PosResult.Error("No active user account configured.")
        if (!canPerformRefund(activeMember.role)) {
            return@withLock PosResult.Error("Permission denied: ordinary cashiers cannot perform refunds.")
        }

        return@withLock try {
            database.withTransaction {
                val saleWithItems = database.saleDao().getSaleWithItemsById(originalSaleId)
                    ?: return@withTransaction PosResult.Error("Original sale record not found.")
                val sale = saleWithItems.sale
                if (sale.shopId != ctx.shopId) {
                    return@withTransaction PosResult.Error("Sale belongs to another shop.")
                }

                val itemsById = saleWithItems.items.associateBy { it.id }
                val refundedByItemId = database.saleDao()
                    .getRefundedTotalsBySaleItem(originalSaleId)
                    .associateBy { it.originalSaleItemId }

                // Aggregate duplicate item IDs in request list defensively
                val requestedMilliByItemId = LinkedHashMap<String, Long>()
                for (req in activeRequests) {
                    if (req.quantityToRefundMilli <= 0L) {
                        return@withTransaction PosResult.Error("Refund quantity must be positive.")
                    }
                    requestedMilliByItemId[req.originalSaleItemId] =
                        (requestedMilliByItemId[req.originalSaleItemId] ?: 0L) + req.quantityToRefundMilli
                }

                val now = timeProvider.nowEpochMs()
                val refundId = UUID.randomUUID().toString()
                val existingRefundCount = saleWithItems.refunds.size + 1
                val refundNumber = "RF-${sale.saleNumber}-$existingRefundCount"

                val refundItemEntities = ArrayList<SaleRefundItemEntity>(requestedMilliByItemId.size)
                val stockMovements = ArrayList<StockMovementEntity>(requestedMilliByItemId.size)
                val refundJsonItems = JSONArray()
                var totalRefundCents = 0L

                for ((saleItemId, qtyToRefundMilli) in requestedMilliByItemId) {
                    val originalItem = itemsById[saleItemId]
                        ?: return@withTransaction PosResult.Error("Invalid sale line item selected for refund.")
                    val prev = refundedByItemId[saleItemId]
                    val alreadyRefundedMilli = prev?.totalRefundedMilli ?: 0L
                    val alreadyRefundedCents = prev?.totalRefundedCents ?: 0L
                    val remainingMilli = originalItem.quantityMilli - alreadyRefundedMilli

                    if (qtyToRefundMilli > remainingMilli) {
                        val maxFormatted = LkrMoney.formatQuantity(remainingMilli.coerceAtLeast(0L))
                        return@withTransaction PosResult.Error(
                            "Cannot refund more than remaining quantity ($maxFormatted ${originalItem.unitTypeSnapshot.displayLabel}) for ${originalItem.productNameSnapshot}."
                        )
                    }

                    val netLineEffectiveCents = calculateDiscountAdjustedLineTotal(
                        itemLineTotalCents = originalItem.lineTotalCents,
                        saleSubtotalCents = sale.subtotalCents,
                        saleTotalCents = sale.totalCents
                    )

                    // If refunding the exact remainder of this line, refund exact remaining cents to avoid 1-cent rounding drift
                    val lineRefundCents = if (qtyToRefundMilli == remainingMilli) {
                        (netLineEffectiveCents - alreadyRefundedCents).coerceAtLeast(0L)
                    } else {
                        BigDecimal.valueOf(netLineEffectiveCents)
                            .multiply(BigDecimal.valueOf(qtyToRefundMilli))
                            .divide(BigDecimal.valueOf(originalItem.quantityMilli), 0, RoundingMode.HALF_UP)
                            .longValueExact()
                            .coerceAtMost((netLineEffectiveCents - alreadyRefundedCents).coerceAtLeast(0L))
                    }

                    totalRefundCents += lineRefundCents
                    val refundItemId = UUID.randomUUID().toString()
                    refundItemEntities.add(
                        SaleRefundItemEntity(
                            id = refundItemId,
                            refundId = refundId,
                            originalSaleItemId = saleItemId,
                            productId = originalItem.productId,
                            quantityRefundedMilli = qtyToRefundMilli,
                            refundAmountCents = lineRefundCents
                        )
                    )

                    if (returnToStock) {
                        val product = database.productDao().getProductById(originalItem.productId)
                            ?: throw IllegalStateException("Referenced product missing during refund.")
                        val balanceAfter = product.currentStockMilli + qtyToRefundMilli
                        database.productDao().applyStockAndSaleStatsDelta(
                            productId = product.id,
                            deltaMilli = qtyToRefundMilli,
                            salesCountIncrement = 0L,
                            soldAtEpochMs = null,
                            updatedAtEpochMs = now
                        )
                        stockMovements.add(
                            StockMovementEntity(
                                id = UUID.randomUUID().toString(),
                                shopId = ctx.shopId,
                                productId = product.id,
                                deviceId = ctx.deviceId,
                                userId = activeMember.userId,
                                movementType = StockMovementType.CUSTOMER_RETURN,
                                quantityDeltaMilli = qtyToRefundMilli,
                                balanceAfterMilli = balanceAfter,
                                referenceId = refundId,
                                note = "Refund $refundNumber: $trimmedReason",
                                syncStatus = SyncStatus.PENDING,
                                createdAtEpochMs = now
                            )
                        )
                    }

                    refundJsonItems.put(
                        JSONObject()
                            .put("refundItemId", refundItemId)
                            .put("originalSaleItemId", saleItemId)
                            .put("productId", originalItem.productId)
                            .put("quantityRefundedMilli", qtyToRefundMilli)
                            .put("refundAmountCents", lineRefundCents)
                    )
                }

                // Determine whether entire original sale has now been refunded
                val allItemsFullyRefunded = saleWithItems.items.all { item ->
                    val prevMilli = refundedByItemId[item.id]?.totalRefundedMilli ?: 0L
                    val thisMilli = requestedMilliByItemId[item.id] ?: 0L
                    (prevMilli + thisMilli) >= item.quantityMilli
                }
                val newSaleStatus = if (allItemsFullyRefunded) {
                    SaleStatus.REFUNDED
                } else {
                    SaleStatus.PARTIALLY_REFUNDED
                }

                database.saleDao().insertSaleRefund(
                    SaleRefundEntity(
                        id = refundId,
                        shopId = ctx.shopId,
                        originalSaleId = originalSaleId,
                        deviceId = ctx.deviceId,
                        cashierId = activeMember.userId,
                        refundNumber = refundNumber,
                        reason = trimmedReason,
                        totalRefundCents = totalRefundCents,
                        returnToStock = returnToStock,
                        syncStatus = SyncStatus.PENDING,
                        createdAtEpochMs = now
                    )
                )
                database.saleDao().insertSaleRefundItems(refundItemEntities)
                if (stockMovements.isNotEmpty()) {
                    database.stockMovementDao().insertMovements(stockMovements)
                }
                database.saleDao().updateSaleStatus(originalSaleId, newSaleStatus)

                database.syncEventDao().insertSyncEvent(
                    SyncEventEntity(
                        eventId = UUID.randomUUID().toString(),
                        shopId = ctx.shopId,
                        deviceId = ctx.deviceId,
                        entityType = SyncEntityType.SALE_REFUND,
                        entityId = refundId,
                        operation = SyncOperation.REVERSE,
                        payloadJson = JSONObject()
                            .put("refundId", refundId)
                            .put("refundNumber", refundNumber)
                            .put("originalSaleId", originalSaleId)
                            .put("cashierId", activeMember.userId)
                            .put("reason", trimmedReason)
                            .put("totalRefundCents", totalRefundCents)
                            .put("returnToStock", returnToStock)
                            .put("items", refundJsonItems)
                            .toString(),
                        syncStatus = SyncStatus.PENDING,
                        createdAtEpochMs = now,
                        updatedAtEpochMs = now
                    )
                )

                PosResult.Success(
                    CompletedRefundSummary(
                        refundId = refundId,
                        refundNumber = refundNumber,
                        originalSaleId = originalSaleId,
                        originalSaleNumber = sale.saleNumber,
                        totalRefundCents = totalRefundCents,
                        updatedSaleStatus = newSaleStatus
                    )
                )
            }
        } catch (_: Exception) {
            PosResult.Error("Refund could not be completed locally. Historical sale was kept unchanged.")
        }
    }

    override fun observeRecentSales(limit: Int, saleNumberQuery: String): Flow<List<SaleWithDetailsRelation>> = flow {
        val shopId = initializer.ensureInitialized()
        val cleaned = escapeLikeLiteral(saleNumberQuery.trim())
        val pattern = if (cleaned.isEmpty()) "%" else "%$cleaned%"
        emitAll(database.saleDao().observeRecentSalesWithItems(shopId, cleaned, pattern, limit))
    }

    override fun observeTodaySummary(): Flow<DailySummaryProjection> = flow {
        val shopId = initializer.ensureInitialized()
        val startOfDay = timeProvider.startOfTodayEpochMs()
        emitAll(database.saleDao().observeDailySummary(shopId, startOfDay))
    }

    override fun observeRecentStockMovements(limit: Int): Flow<List<StockMovementWithProductProjection>> = flow {
        val shopId = initializer.ensureInitialized()
        emitAll(database.stockMovementDao().observeRecentMovements(shopId, limit))
    }

    override fun observePendingSyncCount(): Flow<Int> = flow {
        val shopId = initializer.ensureInitialized()
        emitAll(database.syncEventDao().observePendingCount(shopId))
    }

    private suspend fun resolveCurrentActiveMember(shopId: String): ActiveMemberProjection? {
        val members = database.userDao().getActiveShopMembers(shopId)
        return members.firstOrNull { it.userId == selectedCashierId.value } ?: members.firstOrNull()
    }

    private fun canManageCatalogAndInventory(role: UserRole): Boolean {
        return role == UserRole.OWNER || role == UserRole.MANAGER
    }

    private fun canPerformRefund(role: UserRole): Boolean {
        return role == UserRole.OWNER || role == UserRole.MANAGER
    }

    private fun calculateDiscountAdjustedLineTotal(
        itemLineTotalCents: Long,
        saleSubtotalCents: Long,
        saleTotalCents: Long
    ): Long {
        if (saleSubtotalCents <= 0L || saleTotalCents == saleSubtotalCents) {
            return itemLineTotalCents
        }
        return BigDecimal.valueOf(itemLineTotalCents)
            .multiply(BigDecimal.valueOf(saleTotalCents))
            .divide(BigDecimal.valueOf(saleSubtotalCents), 0, RoundingMode.HALF_UP)
            .longValueExact()
    }

    private fun queryCartDraftSnapshotSync(shopId: String): List<CartDraftItemEntity> {
        val cursor = database.query(
            "SELECT shop_id, product_id, quantity_milli, added_order, updated_at_epoch_ms FROM cart_draft_items WHERE shop_id = ? ORDER BY added_order ASC",
            arrayOf<Any>(shopId)
        )
        return cursor.use { c ->
            val list = ArrayList<CartDraftItemEntity>(c.count)
            while (c.moveToNext()) {
                list.add(
                    CartDraftItemEntity(
                        shopId = c.getString(0),
                        productId = c.getString(1),
                        quantityMilli = c.getLong(2),
                        addedOrder = c.getLong(3),
                        updatedAtEpochMs = c.getLong(4)
                    )
                )
            }
            list
        }
    }

    private fun escapeLikeLiteral(input: String): String {
        if (input.isEmpty()) return ""
        return buildString(input.length) {
            for (ch in input) {
                if (ch != '%' && ch != '_') append(ch)
            }
        }
    }

    private fun ProductEntity.toDomain(): ProductItem = ProductItem(
        id = id,
        name = name,
        barcode = barcode,
        categoryId = categoryId,
        sellingPriceCents = sellingPriceCents,
        costPriceCents = costPriceCents,
        currentStockMilli = currentStockMilli,
        minStockMilli = minStockMilli,
        unitType = unitType,
        isActive = isActive
    )
}
