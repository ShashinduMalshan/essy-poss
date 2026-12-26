package lk.essypos.app.core.sync

import android.content.Context
import androidx.hilt.work.HiltWorker
import androidx.work.BackoffPolicy
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import dagger.assisted.Assisted
import dagger.assisted.AssistedInject
import java.util.concurrent.TimeUnit
import lk.essypos.app.data.local.dao.SyncEventDao

/**
 * Lightweight WorkManager sync worker prepared for future Spring Boot REST synchronization.
 * Never deletes PENDING outbox records until an authoritative backend ACK is received.
 * Only triggers when NetworkType.CONNECTED is satisfied to avoid battery drain on 2 GB phones.
 */
@HiltWorker
class OutboxSyncWorker @AssistedInject constructor(
    @Assisted appContext: Context,
    @Assisted workerParams: WorkerParameters,
    private val syncEventDao: SyncEventDao
) : CoroutineWorker(appContext, workerParams) {

    override suspend fun doWork(): Result {
        val pendingBatch = syncEventDao.getPendingOutboxBatch(limit = 50)
        if (pendingBatch.isEmpty()) {
            return Result.success()
        }
        // Milestone 1 offline-first contract: keep PENDING records intact until cloud endpoint is configured.
        return Result.success()
    }

    companion object {
        private const val UNIQUE_WORK_NAME = "essy_pos_outbox_sync"

        fun enqueueWhenOnline(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .setRequiresBatteryNotLow(true)
                .build()

            val request = OneTimeWorkRequestBuilder<OutboxSyncWorker>()
                .setConstraints(constraints)
                .setBackoffCriteria(BackoffPolicy.EXPONENTIAL, 30, TimeUnit.SECONDS)
                .build()

            WorkManager.getInstance(context)
                .enqueueUniqueWork(UNIQUE_WORK_NAME, ExistingWorkPolicy.KEEP, request)
        }
    }
}
