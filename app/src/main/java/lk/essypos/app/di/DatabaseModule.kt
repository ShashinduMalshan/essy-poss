package lk.essypos.app.di

import android.content.Context
import androidx.room.Room
import androidx.room.RoomDatabase
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton
import lk.essypos.app.core.common.SystemTimeProvider
import lk.essypos.app.core.common.TimeProvider
import lk.essypos.app.data.local.dao.CartDraftDao
import lk.essypos.app.data.local.dao.ProductDao
import lk.essypos.app.data.local.dao.SaleDao
import lk.essypos.app.data.local.dao.ShopDao
import lk.essypos.app.data.local.dao.StockMovementDao
import lk.essypos.app.data.local.dao.SyncEventDao
import lk.essypos.app.data.local.dao.UserDao
import lk.essypos.app.data.local.db.EssyPosDatabase

@Module
@InstallIn(SingletonComponent::class)
object DatabaseModule {

    @Provides
    @Singleton
    fun provideTimeProvider(): TimeProvider = SystemTimeProvider()

    @Provides
    @Singleton
    fun provideEssyPosDatabase(
        @ApplicationContext context: Context
    ): EssyPosDatabase {
        return Room.databaseBuilder(
            context,
            EssyPosDatabase::class.java,
            EssyPosDatabase.DATABASE_NAME
        )
            .setJournalMode(RoomDatabase.JournalMode.WRITE_AHEAD_LOGGING)
            .addCallback(
                object : RoomDatabase.Callback() {
                    override fun onOpen(db: androidx.sqlite.db.SupportSQLiteDatabase) {
                        super.onOpen(db)
                        // Safe WAL performance pragmas for 2 GB RAM flash storage:
                        // synchronous=NORMAL guarantees durability across app crashes in WAL mode with ~3x faster commits
                        db.query("PRAGMA synchronous = NORMAL").close()
                        db.query("PRAGMA temp_store = MEMORY").close()
                        db.query("PRAGMA cache_size = -2000").close() // Cap SQLite page cache at 2 MB on 2 GB RAM phones
                    }
                }
            )
            .addMigrations(*EssyPosDatabase.ALL_MIGRATIONS)
            .build()
    }

    @Provides
    fun provideShopDao(db: EssyPosDatabase): ShopDao = db.shopDao()

    @Provides
    fun provideUserDao(db: EssyPosDatabase): UserDao = db.userDao()

    @Provides
    fun provideProductDao(db: EssyPosDatabase): ProductDao = db.productDao()

    @Provides
    fun provideCartDraftDao(db: EssyPosDatabase): CartDraftDao = db.cartDraftDao()

    @Provides
    fun provideSaleDao(db: EssyPosDatabase): SaleDao = db.saleDao()

    @Provides
    fun provideStockMovementDao(db: EssyPosDatabase): StockMovementDao = db.stockMovementDao()

    @Provides
    fun provideSyncEventDao(db: EssyPosDatabase): SyncEventDao = db.syncEventDao()
}
