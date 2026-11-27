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
