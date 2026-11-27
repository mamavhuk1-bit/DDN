#!/bin/bash
set -e

echo "🚀 DDN Session Tracker সম্পূর্ণ প্রজেক্ট তৈরি হচ্ছে..."

mkdir -p app/src/main/java/com/akter/ddntracker
mkdir -p app/src/main/res/layout
mkdir -p .github/workflows

# 1. settings.gradle.kts
cat << 'INNER' > settings.gradle.kts
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "DDNTracker"
include(":app")
INNER

# 2. build.gradle.kts
cat << 'INNER' > build.gradle.kts
plugins {
    id("com.android.application") version "8.2.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.22" apply false
}
INNER

# 3. gradle.properties
cat << 'INNER' > gradle.properties
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
INNER

# 4. app/build.gradle.kts
cat << 'INNER' > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.akter.ddntracker"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.akter.ddntracker"
        minSdk = 24
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
    buildFeatures {
        viewBinding = true
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.12.0")
    implementation("androidx.appcompat:appcompat:1.6.1")
    implementation("com.google.android.material:material:1.11.0")
    implementation("androidx.constraintlayout:constraintlayout:2.1.4")
    implementation("androidx.swiperefreshlayout:swiperefreshlayout:1.1.0")
    implementation("com.squareup.okhttp3:okhttp:4.12.0")
    implementation("com.google.code.gson:gson:2.10.1")
    implementation("androidx.work:work-runtime-ktx:2.9.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.3")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.7.0")
}
INNER

# 5. AndroidManifest.xml
cat << 'INNER' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

    <application
        android:allowBackup="true"
        android:label="DDN Tracker"
        android:supportsRtl="true"
        android:theme="@style/Theme.MaterialComponents.DayNight.NoActionBar"
        android:usesCleartextTraffic="true">

        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
INNER

# 6. activity_main.xml
cat << 'INNER' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<androidx.swiperefreshlayout.widget.SwipeRefreshLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/swipeRefresh"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#F3F4F6">

    <androidx.core.widget.NestedScrollView
        android:layout_width="match_parent"
        android:layout_height="match_parent">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:padding="16dp">

            <!-- Header Card -->
            <com.google.android.material.card.MaterialCardView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                app:cardBackgroundColor="#5E35B1"
                app:cardCornerRadius="16dp"
                app:cardElevation="3dp">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical"
                    android:padding="16dp">

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="DDN Cloud Session Tracker"
                        android:textColor="#FFFFFF"
                        android:textSize="20sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvGmailStatus"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="4dp"
                        android:text="Gmail: Not Selected"
                        android:textColor="#D1C4E9"
                        android:textSize="13sp" />

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="12dp"
                        android:orientation="horizontal">

                        <Button
                            android:id="@+id/btnPickGmail"
                            style="@style/Widget.MaterialComponents.Button.OutlinedButton"
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_weight="1"
                            android:text="Select Gmail"
                            android:textColor="#FFFFFF"
                            app:strokeColor="#FFFFFF" />

                        <Space
                            android:layout_width="8dp"
                            android:layout_height="wrap_content" />

                        <Button
                            android:id="@+id/btnSettings"
                            style="@style/Widget.MaterialComponents.Button.OutlinedButton"
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_weight="1"
                            android:text="Setup Keys"
                            android:textColor="#FFFFFF"
                            app:strokeColor="#FFFFFF" />
                    </LinearLayout>
                </LinearLayout>
            </com.google.android.material.card.MaterialCardView>

            <!-- Live Session Card -->
            <com.google.android.material.card.MaterialCardView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="14dp"
                app:cardCornerRadius="16dp"
                app:cardElevation="2dp">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical"
                    android:padding="16dp">

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Live Router Session"
                        android:textColor="#1F2937"
                        android:textSize="16sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvLiveSessionInfo"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="8dp"
                        android:lineSpacingExtra="4dp"
                        android:text="Pull down to refresh live status..."
                        android:textColor="#4B5563"
                        android:textSize="14sp" />
                </LinearLayout>
            </com.google.android.material.card.MaterialCardView>

            <!-- Monthly Summary Card -->
            <com.google.android.material.card.MaterialCardView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="14dp"
                app:cardCornerRadius="16dp"
                app:cardElevation="2dp">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical"
                    android:padding="16dp">

                    <TextView
                        android:id="@+id/tvMonthTitle"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Monthly Usage Summary"
                        android:textColor="#1F2937"
                        android:textSize="16sp"
                        android:textStyle="bold" />

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="12dp"
                        android:orientation="horizontal"
                        android:weightSum="3">

                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_weight="1"
                            android:orientation="vertical">
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="Download"
                                android:textColor="#6B7280"
                                android:textSize="12sp" />
                            <TextView
                                android:id="@+id/tvMonthlyDown"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="0.00 GB"
                                android:textColor="#059669"
                                android:textSize="16sp"
                                android:textStyle="bold" />
                        </LinearLayout>

                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_weight="1"
                            android:orientation="vertical">
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="Upload"
                                android:textColor="#6B7280"
                                android:textSize="12sp" />
                            <TextView
                                android:id="@+id/tvMonthlyUp"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="0.00 GB"
                                android:textColor="#DC2626"
                                android:textSize="16sp"
                                android:textStyle="bold" />
                        </LinearLayout>

                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_weight="1"
                            android:orientation="vertical">
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="Total / Count"
                                android:textColor="#6B7280"
                                android:textSize="12sp" />
                            <TextView
                                android:id="@+id/tvMonthlyTotal"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="0.00 GB (0)"
                                android:textColor="#5E35B1"
                                android:textSize="15sp"
                                android:textStyle="bold" />
                        </LinearLayout>
                    </LinearLayout>
                </LinearLayout>
            </com.google.android.material.card.MaterialCardView>

            <!-- Session History List -->
            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="18dp"
                android:layout_marginBottom="8dp"
                android:text="Cloud Session History (Supabase)"
                android:textColor="#1F2937"
                android:textSize="16sp"
                android:textStyle="bold" />

            <LinearLayout
                android:id="@+id/llSessionContainer"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical" />

        </LinearLayout>
    </androidx.core.widget.NestedScrollView>
</androidx.swiperefreshlayout.widget.SwipeRefreshLayout>
INNER

# 7. DdnRepository.kt
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/DdnRepository.kt
package com.akter.ddntracker

import com.google.gson.Gson
import com.google.gson.JsonParser
import com.google.gson.annotations.SerializedName
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import java.net.URLEncoder
import java.text.SimpleDateFormat
import java.util.*

data class SessionRecord(
    @SerializedName("user_email") val userEmail: String,
    @SerializedName("session_id") val sessionId: String,
    @SerializedName("month") val month: String,
    @SerializedName("date") val date: String,
    @SerializedName("uptime") val uptime: String,
    @SerializedName("download_mb") val downloadMb: Double,
    @SerializedName("upload_mb") val uploadMb: Double,
    @SerializedName("total_mb") val totalMb: Double,
    @SerializedName("updated_at") val updatedAt: String? = null
)

class DdnRepository(
    private val clientId: String,
    private val clientPassword: String,
    private val supabaseUrl: String,
    private val supabaseKey: String,
    private val userEmail: String
) {
    private val client = OkHttpClient()
    private val gson = Gson()
    private val ddnBaseUrl = "http://soft.ddnbd.com/api/client/7A06D911-E16A-F596-74CB-38C97E1737CB/client-info"

    private fun parseSizeToMb(sizeStr: String?): Double {
        if (sizeStr.isNullOrBlank()) return 0.0
        val parts = sizeStr.trim().split(" ")
        val value = parts.getOrNull(0)?.toDoubleOrNull() ?: return 0.0
        val unit = parts.getOrNull(1)?.uppercase(Locale.US) ?: "MB"
        return when (unit) {
            "TB" -> value * 1024.0 * 1024.0
            "GB" -> value * 1024.0
            "MB" -> value
            "KB" -> value / 1024.0
            "B"  -> value / (1024.0 * 1024.0)
            else -> value
        }
    }

    suspend fun fetchLiveSession(): SessionRecord? = withContext(Dispatchers.IO) {
        try {
            if (clientId.isBlank() || clientPassword.isBlank()) return@withContext null
            val url = "$ddnBaseUrl?client_id=$clientId&client_password=$clientPassword&action=live"
            val request = Request.Builder().url(url).build()
            val response = client.newCall(request).execute()
            val body = response.body?.string() ?: return@withContext null

            val root = JsonParser.parseString(body).asJsonObject
            val original = root.getAsJsonObject("live_status")?.getAsJsonObject("original") ?: return@withContext null
            val onlineElem = original.get("online") ?: return@withContext null
            if (onlineElem.isJsonNull || !onlineElem.isJsonObject) return@withContext null

            val online = onlineElem.asJsonObject
            val sessionId = online.get("session-id")?.asString ?: return@withContext null
            val uptime = online.get("uptime")?.asString ?: "0s"
            val downloadMb = parseSizeToMb(online.get("interface_tx_byte")?.asString)
            val uploadMb = parseSizeToMb(online.get("interface_rx_byte")?.asString)

            val now = Date()
            val monthStr = SimpleDateFormat("yyyy-MM", Locale.US).format(now)
            val dateStr = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(now)

            SessionRecord(
                userEmail = userEmail.ifBlank { "default@gmail.com" },
                sessionId = sessionId,
                month = monthStr,
                date = dateStr,
                uptime = uptime,
                downloadMb = String.format(Locale.US, "%.2f", downloadMb).toDouble(),
                uploadMb = String.format(Locale.US, "%.2f", uploadMb).toDouble(),
                totalMb = String.format(Locale.US, "%.2f", downloadMb + uploadMb).toDouble()
            )
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    suspend fun upsertToSupabase(record: SessionRecord): Boolean = withContext(Dispatchers.IO) {
        try {
            val cleanUrl = supabaseUrl.trim().trimEnd('/')
            if (cleanUrl.isBlank() || supabaseKey.isBlank()) return@withContext false

            val payloadMap = mapOf(
                "user_email" to record.userEmail,
                "session_id" to record.sessionId,
                "month" to record.month,
                "date" to record.date,
                "uptime" to record.uptime,
                "download_mb" to record.downloadMb,
                "upload_mb" to record.uploadMb,
                "total_mb" to record.totalMb,
                "updated_at" to SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.US).apply {
                    timeZone = TimeZone.getTimeZone("UTC")
                }.format(Date())
            )

            val jsonBody = gson.toJson(payloadMap).toRequestBody("application/json; charset=utf-8".toMediaType())
            val endpoint = "$cleanUrl/rest/v1/ddn_sessions?on_conflict=user_email,session_id"

            val request = Request.Builder()
                .url(endpoint)
                .addHeader("apikey", supabaseKey.trim())
                .addHeader("Authorization", "Bearer ${supabaseKey.trim()}")
                .addHeader("Content-Type", "application/json")
                .addHeader("Prefer", "resolution=merge-duplicates")
                .post(jsonBody)
                .build()

            val response = client.newCall(request).execute()
            response.isSuccessful
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    suspend fun fetchCloudSessions(): List<SessionRecord> = withContext(Dispatchers.IO) {
        try {
            val cleanUrl = supabaseUrl.trim().trimEnd('/')
            if (cleanUrl.isBlank() || supabaseKey.isBlank() || userEmail.isBlank()) return@withContext emptyList()

            val encodedEmail = URLEncoder.encode(userEmail.trim(), "UTF-8")
            val endpoint = "$cleanUrl/rest/v1/ddn_sessions?user_email=eq.$encodedEmail&order=updated_at.desc"

            val request = Request.Builder()
                .url(endpoint)
                .addHeader("apikey", supabaseKey.trim())
                .addHeader("Authorization", "Bearer ${supabaseKey.trim()}")
                .get()
                .build()

            val response = client.newCall(request).execute()
            val body = response.body?.string() ?: return@withContext emptyList()
            if (!response.isSuccessful) return@withContext emptyList()

            gson.fromJson(body, Array<SessionRecord>::class.java).toList()
        } catch (e: Exception) {
            e.printStackTrace()
            emptyList()
        }
    }
}
INNER

# 8. SessionSyncWorker.kt
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/SessionSyncWorker.kt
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
INNER

# 9. MainActivity.kt
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/MainActivity.kt
package com.akter.ddntracker

import android.accounts.AccountManager
import android.app.Activity
import android.content.Context
import android.graphics.Color
import android.os.Bundle
import android.widget.*
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.akter.ddntracker.databinding.ActivityMainBinding
import com.google.android.material.card.MaterialCardView
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.*

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private val prefs by lazy { getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE) }

    companion object {
        const val DEFAULT_CLIENT_ID = "DAG27393"
        const val DEFAULT_CLIENT_PASS = "01571305606"
        const val DEFAULT_SUPA_URL = "https://qwshtbuvvsxehrkomukd.supabase.co"
        const val DEFAULT_SUPA_KEY = "sb_publishable_iFwTS5TmnBxIMqJzIcRXcA_MhTMeKJs"
    }

    private val accountPickerLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        if (result.resultCode == Activity.RESULT_OK) {
            val email = result.data?.getStringExtra(AccountManager.KEY_ACCOUNT_NAME)
            if (!email.isNullOrBlank()) {
                prefs.edit().putString("USER_EMAIL", email).apply()
                updateHeaderUi()
                refreshAllData()
                Toast.makeText(this, "Connected: $email", Toast.LENGTH_SHORT).show()
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        SessionSyncWorker.schedule(this)
        updateHeaderUi()

        binding.btnPickGmail.setOnClickListener {
            val intent = AccountManager.newChooseAccountIntent(
                null, null, arrayOf("com.google"), null, null, null, null
            )
            accountPickerLauncher.launch(intent)
        }

        binding.btnSettings.setOnClickListener {
            showSetupDialog()
        }

        binding.swipeRefresh.setOnRefreshListener {
            refreshAllData()
        }

        val savedEmail = prefs.getString("USER_EMAIL", "") ?: ""
        if (savedEmail.isBlank()) {
            val intent = AccountManager.newChooseAccountIntent(
                null, null, arrayOf("com.google"), null, null, null, null
            )
            accountPickerLauncher.launch(intent)
        } else {
            refreshAllData()
        }
    }

    private fun updateHeaderUi() {
        val email = prefs.getString("USER_EMAIL", "") ?: ""
        binding.tvGmailStatus.text = if (email.isNotBlank()) "Gmail: $email" else "Gmail: Tap 'Select Gmail' to start backup"
    }

    private fun showSetupDialog() {
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(48, 32, 48, 16)
        }

        val etClientId = EditText(this).apply {
            hint = "DDN Client ID"
            setText(prefs.getString("CLIENT_ID", DEFAULT_CLIENT_ID))
        }
        val etPassword = EditText(this).apply {
            hint = "DDN Password"
            setText(prefs.getString("CLIENT_PASS", DEFAULT_CLIENT_PASS))
        }
        val etSupaUrl = EditText(this).apply {
            hint = "Supabase Project URL"
            setText(prefs.getString("SUPA_URL", DEFAULT_SUPA_URL))
        }
        val etSupaKey = EditText(this).apply {
            hint = "Supabase Publishable Key"
            setText(prefs.getString("SUPA_KEY", DEFAULT_SUPA_KEY))
        }

        layout.addView(etClientId)
        layout.addView(etPassword)
        layout.addView(etSupaUrl)
        layout.addView(etSupaKey)

        AlertDialog.Builder(this)
            .setTitle("DDN & Supabase Config")
            .setView(layout)
            .setPositiveButton("Save & Sync") { _, _ ->
                prefs.edit()
                    .putString("CLIENT_ID", etClientId.text.toString().trim())
                    .putString("CLIENT_PASS", etPassword.text.toString().trim())
                    .putString("SUPA_URL", etSupaUrl.text.toString().trim())
                    .putString("SUPA_KEY", etSupaKey.text.toString().trim())
                    .apply()
                refreshAllData()
            }
            .setNegativeButton("Cancel", null)
            .show()
    }

    private fun refreshAllData() {
        val clientId = prefs.getString("CLIENT_ID", DEFAULT_CLIENT_ID) ?: DEFAULT_CLIENT_ID
        val password = prefs.getString("CLIENT_PASS", DEFAULT_CLIENT_PASS) ?: DEFAULT_CLIENT_PASS
        val supaUrl = prefs.getString("SUPA_URL", DEFAULT_SUPA_URL) ?: DEFAULT_SUPA_URL
        val supaKey = prefs.getString("SUPA_KEY", DEFAULT_SUPA_KEY) ?: DEFAULT_SUPA_KEY
        val email = prefs.getString("USER_EMAIL", "") ?: ""

        if (email.isBlank()) {
            binding.swipeRefresh.isRefreshing = false
            binding.tvLiveSessionInfo.text = "Tap 'Select Gmail' above to link your backup account."
            return
        }

        binding.swipeRefresh.isRefreshing = true
        val repo = DdnRepository(clientId, password, supaUrl, supaKey, email)

        lifecycleScope.launch {
            val live = repo.fetchLiveSession()
            if (live != null) {
                val synced = repo.upsertToSupabase(live)
                val syncBadge = if (synced) "✅ Backed up to Supabase" else "⚠️ Cloud sync failed (Check Supabase RLS/Network)"
                binding.tvLiveSessionInfo.text = """
                    Session ID: ${live.sessionId}
                    Uptime: ${live.uptime}
                    Download: ${live.downloadMb} MB  |  Upload: ${live.uploadMb} MB
                    Status: $syncBadge
                """.trimIndent()
            } else {
                binding.tvLiveSessionInfo.text = "Offline or not on DDN Wi-Fi (Showing Cloud Backup below)"
            }

            val sessions = repo.fetchCloudSessions()
            renderDashboard(sessions)
            binding.swipeRefresh.isRefreshing = false
        }
    }

    private fun renderDashboard(sessions: List<SessionRecord>) {
        val currentMonth = SimpleDateFormat("yyyy-MM", Locale.US).format(Date())
        binding.tvMonthTitle.text = "Monthly Usage ($currentMonth)"

        val monthly = sessions.filter { it.month == currentMonth }
        val downGb = monthly.sumOf { it.downloadMb } / 1024.0
        val upGb = monthly.sumOf { it.uploadMb } / 1024.0
        val totalGb = downGb + upGb

        binding.tvMonthlyDown.text = String.format(Locale.US, "%.2f GB", downGb)
        binding.tvMonthlyUp.text = String.format(Locale.US, "%.2f GB", upGb)
        binding.tvMonthlyTotal.text = String.format(Locale.US, "%.2f GB (%d)", totalGb, monthly.size)

        binding.llSessionContainer.removeAllViews()
        if (sessions.isEmpty()) {
            val emptyTv = TextView(this).apply {
                text = "No sessions backed up yet. Pull down to sync."
                setTextColor(Color.GRAY)
                setPadding(8, 16, 8, 16)
            }
            binding.llSessionContainer.addView(emptyTv)
            return
        }

        for (s in sessions) {
            val card = MaterialCardView(this).apply {
                radius = 24f
                cardElevation = 2f
                val params = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
                )
                params.setMargins(0, 0, 0, 20)
                layoutParams = params
            }

            val inner = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(32, 28, 32, 28)
            }

            val title = TextView(this).apply {
                text = "Date: ${s.date}  •  ID: ${s.sessionId}"
                textSize = 14f
                setTextColor(Color.parseColor("#111827"))
                setTypeface(null, android.graphics.Typeface.BOLD)
            }

            val details = TextView(this).apply {
                text = "Uptime: ${s.uptime}\nDown: ${s.downloadMb} MB   |   Up: ${s.uploadMb} MB   |   Total: ${s.totalMb} MB"
                textSize = 13f
                setTextColor(Color.parseColor("#4B5563"))
                setPadding(0, 8, 0, 0)
            }

            inner.addView(title)
            inner.addView(details)
            card.addView(inner)
            binding.llSessionContainer.addView(card)
        }
    }
}
INNER

# 10. GitHub Actions Workflow
cat << 'INNER' > .github/workflows/build_apk.yml
name: Build DDN Tracker APK

on:
  push:
    branches: [ main, master ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Set up JDK 17
        uses: actions/setup-java@v4
        with:
          java-version: '17'
          distribution: 'temurin'
      - name: Setup Gradle
        uses: gradle/actions/setup-gradle@v3
        with:
          gradle-version: '8.5'
      - name: Build Debug APK
        run: gradle assembleDebug
      - name: Upload APK
        uses: actions/upload-artifact@v4
        with:
          name: DDN-Session-Tracker-APK
          path: app/build/outputs/apk/debug/app-debug.apk
INNER

rm -f update_config.sh
git add .
git commit -m "Complete DDN Session Tracker with pre-configured Supabase & Gmail Picker"
git push
echo "🎉 সব তৈরি এবং GitHub-এ পুশ সম্পন্ন! এখন GitHub Actions থেকে APK ডাউনলোড করে নাও।"
