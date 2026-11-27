package com.akter.ddntracker

import android.content.Context
import androidx.work.*
import java.util.concurrent.TimeUnit

class SessionSyncWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        val prefs = applicationContext.getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE)
        val clientId = prefs.getString("CLIENT_ID", "DAG27393") ?: "DAG27393"
        val password = prefs.getString("CLIENT_PASS", "01571305606") ?: "01571305606"
        val supaUrl = prefs.getString("SUPA_URL", "https://qwshtbuvvsxehrkomukd.supabase.co") ?: "https://qwshtbuvvsxehrkomukd.supabase.co"
        val supaKey = prefs.getString("SUPA_KEY", "sb_publishable_iFwTS5TmnBxIMqJzIcRXcA_MhTMeKJs") ?: "sb_publishable_iFwTS5TmnBxIMqJzIcRXcA_MhTMeKJs"
        val email = prefs.getString("USER_EMAIL", "") ?: ""

        if (email.isBlank()) return Result.retry()

        val repo = DdnRepository(clientId, password, supaUrl, supaKey, email)
        val liveSession = repo.fetchLiveSession() ?: return Result.retry()
        val ok = repo.upsertToSupabase(liveSession)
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
                "DDN_SUPA_SYNC",
                ExistingPeriodicWorkPolicy.KEEP,
                req
            )
        }
    }
}
