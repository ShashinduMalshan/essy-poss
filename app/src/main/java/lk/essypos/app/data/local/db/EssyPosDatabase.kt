package lk.essypos.app.data.local.db

import androidx.room.Database
import androidx.room.RoomDatabase
import androidx.room.TypeConverters
import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase
import lk.essypos.app.data.local.dao.CartDraftDao
import lk.essypos.app.data.local.dao.ProductDao
import lk.essypos.app.data.local.dao.SaleDao
import lk.essypos.app.data.local.dao.ShopDao
import lk.essypos.app.data.local.dao.StockMovementDao
import lk.essypos.app.data.local.dao.SyncEventDao
import lk.essypos.app.data.local.dao.UserDao
import lk.essypos.app.data.local.entity.CartDraftItemEntity
import lk.essypos.app.data.local.entity.CategoryEntity
import lk.essypos.app.data.local.entity.CustomerEntity
import lk.essypos.app.data.local.entity.DeviceEntity
import lk.essypos.app.data.local.entity.DeviceSyncCursorEntity
import lk.essypos.app.data.local.entity.PaymentEntity
import lk.essypos.app.data.local.entity.ProductEntity
import lk.essypos.app.data.local.entity.SaleEntity
import lk.essypos.app.data.local.entity.SaleItemEntity
import lk.essypos.app.data.local.entity.SaleRefundEntity
import lk.essypos.app.data.local.entity.SaleRefundItemEntity
import lk.essypos.app.data.local.entity.ShopEntity
import lk.essypos.app.data.local.entity.ShopMemberEntity
import lk.essypos.app.data.local.entity.StockMovementEntity
import lk.essypos.app.data.local.entity.SyncEventEntity
import lk.essypos.app.data.local.entity.UserEntity

@Database(
    entities = [
        ShopEntity::class,
        UserEntity::class,
        ShopMemberEntity::class,
        DeviceEntity::class,
        CategoryEntity::class,
        ProductEntity::class,
        CustomerEntity::class,
        SaleEntity::class,
        SaleItemEntity::class,
        SaleRefundEntity::class,
        SaleRefundItemEntity::class,
        PaymentEntity::class,
        StockMovementEntity::class,
        SyncEventEntity::class,
        DeviceSyncCursorEntity::class,
        CartDraftItemEntity::class
    ],
    version = 2,
    exportSchema = true
)
@TypeConverters(PosTypeConverters::class)
abstract class EssyPosDatabase : RoomDatabase() {
    abstract fun shopDao(): ShopDao
    abstract fun userDao(): UserDao
    abstract fun productDao(): ProductDao
    abstract fun cartDraftDao(): CartDraftDao
    abstract fun saleDao(): SaleDao
    abstract fun stockMovementDao(): StockMovementDao
    abstract fun syncEventDao(): SyncEventDao

    companion object {
        const val DATABASE_NAME = "essy_pos.db"

        /**
         * Non-destructive Migration 1 -> 2 adding append-only sale_refunds and sale_refund_items
         * so full and partial item refunds never delete or mutate original completed sales.
         */
        val MIGRATION_1_2: Migration = object : Migration(1, 2) {
            override fun migrate(db: SupportSQLiteDatabase) {
                db.execSQL(
                    """
                    CREATE TABLE IF NOT EXISTS `sale_refunds` (
                        `id` TEXT NOT NULL,
                        `shop_id` TEXT NOT NULL,
                        `original_sale_id` TEXT NOT NULL,
                        `device_id` TEXT NOT NULL,
                        `cashier_id` TEXT NOT NULL,
                        `refund_number` TEXT NOT NULL,
                        `reason` TEXT NOT NULL,
                        `total_refund_cents` INTEGER NOT NULL,
                        `return_to_stock` INTEGER NOT NULL,
                        `sync_status` TEXT NOT NULL,
                        `created_at_epoch_ms` INTEGER NOT NULL,
                        PRIMARY KEY(`id`),
                        FOREIGN KEY(`original_sale_id`) REFERENCES `sales`(`id`) ON UPDATE NO ACTION ON DELETE RESTRICT,
                        FOREIGN KEY(`shop_id`) REFERENCES `shops`(`id`) ON UPDATE NO ACTION ON DELETE RESTRICT,
                        FOREIGN KEY(`device_id`) REFERENCES `devices`(`id`) ON UPDATE NO ACTION ON DELETE RESTRICT,
                        FOREIGN KEY(`cashier_id`) REFERENCES `users`(`id`) ON UPDATE NO ACTION ON DELETE RESTRICT
                    )
                    """.trimIndent()
                )
                db.execSQL("CREATE INDEX IF NOT EXISTS `index_sale_refunds_original_sale_id` ON `sale_refunds` (`original_sale_id`)")
                db.execSQL("CREATE INDEX IF NOT EXISTS `index_sale_refunds_shop_id_created_at_epoch_ms` ON `sale_refunds` (`shop_id`, `created_at_epoch_ms`)")
                db.execSQL("CREATE INDEX IF NOT EXISTS `index_sale_refunds_device_id` ON `sale_refunds` (`device_id`)")
                db.execSQL("CREATE INDEX IF NOT EXISTS `index_sale_refunds_cashier_id` ON `sale_refunds` (`cashier_id`)")

                db.execSQL(
                    """
                    CREATE TABLE IF NOT EXISTS `sale_refund_items` (
                        `id` TEXT NOT NULL,
                        `refund_id` TEXT NOT NULL,
                        `original_sale_item_id` TEXT NOT NULL,
                        `product_id` TEXT NOT NULL,
                        `quantity_refunded_milli` INTEGER NOT NULL,
                        `refund_amount_cents` INTEGER NOT NULL,
                        PRIMARY KEY(`id`),
                        FOREIGN KEY(`refund_id`) REFERENCES `sale_refunds`(`id`) ON UPDATE NO ACTION ON DELETE CASCADE,
                        FOREIGN KEY(`original_sale_item_id`) REFERENCES `sale_items`(`id`) ON UPDATE NO ACTION ON DELETE RESTRICT,
                        FOREIGN KEY(`product_id`) REFERENCES `products`(`id`) ON UPDATE NO ACTION ON DELETE RESTRICT
                    )
                    """.trimIndent()
                )
                db.execSQL("CREATE INDEX IF NOT EXISTS `index_sale_refund_items_refund_id` ON `sale_refund_items` (`refund_id`)")
                db.execSQL("CREATE INDEX IF NOT EXISTS `index_sale_refund_items_original_sale_item_id` ON `sale_refund_items` (`original_sale_item_id`)")
                db.execSQL("CREATE INDEX IF NOT EXISTS `index_sale_refund_items_product_id` ON `sale_refund_items` (`product_id`)")
            }
        }

        // Explicit migrations array: destructive fallback is strictly disabled to protect shop records.
        val ALL_MIGRATIONS: Array<Migration> = arrayOf(MIGRATION_1_2)
    }
}
