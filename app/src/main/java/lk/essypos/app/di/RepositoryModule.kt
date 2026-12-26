package lk.essypos.app.di

import dagger.Binds
import dagger.Module
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton
import lk.essypos.app.data.repository.OfflinePosRepository
import lk.essypos.app.domain.repository.PosRepository

@Module
@InstallIn(SingletonComponent::class)
abstract class RepositoryModule {

    @Binds
    @Singleton
    abstract fun bindPosRepository(impl: OfflinePosRepository): PosRepository
}
