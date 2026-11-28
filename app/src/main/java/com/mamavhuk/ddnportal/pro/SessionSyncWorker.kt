package com.mamavhuk.ddnportal.pro

import android.content.Context
import androidx.work.*
import java.util.concurrent.TimeUnit

class SessionSyncWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        val prefs = applicationContext.getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE)
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val email = prefs.getString("USER_EMAIL", "") ?: ""

        if (clientId.isBlank() || email.isBlank()) return Result.retry()

        val repo = DdnRepository(clientId, password, email)
        val live = repo.fetchLiveSession() ?: return Result.retry()
        val ok = repo.backupSessionToSupabase(live)
        return if (ok) Result.success() else Result.retry()
    }

    companion object {
        fun schedule(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()
            val req = PeriodicWorkRequestBuilder<SessionSyncWorker>(15, TimeUnit.MINUTES)
                .setConstraints(constraints)
                .build()
            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                "DDN_SUPA_AUTO_BACKUP",
                ExistingPeriodicWorkPolicy.KEEP,
                req
            )
        }
    }
}
