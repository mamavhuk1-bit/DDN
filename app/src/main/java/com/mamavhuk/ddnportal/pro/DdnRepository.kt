package com.mamavhuk.ddnportal.pro

import com.google.gson.Gson
import com.google.gson.GsonBuilder
import com.google.gson.JsonParser
import com.google.gson.annotations.SerializedName
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import java.text.SimpleDateFormat
import java.util.*

data class DashboardSummary(
    val balanceAmount: String,
    val packageName: String,
    val billPerMonth: String,
    val expiry: String,
    val isActive: Boolean
)

data class ClientProfile(
    val fullName: String,
    val clientId: String,
    val phone: String,
    val phone2: String,
    val email: String,
    val address: String,
    val details: String,
    val joiningDate: String,
    val expiry: String,
    val isActive: Boolean
)

data class SessionRecord(
    @SerializedName("user_email") val userEmail: String,
    @SerializedName("session_id") val sessionId: String,
    @SerializedName("month") val month: String,
    @SerializedName("date") val date: String,
    @SerializedName("uptime") val uptime: String,
    @SerializedName("download_mb") val downloadMb: Double,
    @SerializedName("upload_mb") val uploadMb: Double,
    @SerializedName("total_mb") val totalMb: Double,
    @SerializedName("updated_at") val updatedAt: String? = null,
    val oltInfo: String? = null,
    val ipAddress: String? = null
)

data class PaymentRecord(
    @SerializedName("user_email") val userEmail: String = "",
    @SerializedName("transaction_datetime") val datetime: String,
    @SerializedName("advance_amount") val amount: String,
    @SerializedName("discount_amount") val discount: String,
    @SerializedName("description") val description: String
)

data class FullPortalBackup(
    val userEmail: String,
    val lastSyncedAt: String,
    val profile: ClientProfile?,
    val sessions: List<SessionRecord>,
    val payments: List<PaymentRecord>
)

data class TorchSpeedData(
    val downLabel: String,
    val upLabel: String,
    val downKbps: Float,
    val upKbps: Float
)

class DdnRepository(
    private val clientId: String,
    private val clientPassword: String,
    private val userEmail: String
) {
    private val client = OkHttpClient()
    private val gson: Gson = GsonBuilder().setPrettyPrinting().create()
    private val ddnBaseUrl = "http://soft.ddnbd.com/api/client/7A06D911-E16A-F596-74CB-38C97E1737CB/client-info"

    companion object {
        const val SUPABASE_URL = "https://qwshtbuvvsxehrkomukd.supabase.co"
        const val SUPABASE_KEY = "sb_publishable_iFwTS5TmnBxIMqJzIcRXcA_MhTMeKJs"
        const val BUCKET_NAME = "DDN"
    }

    private fun safeEmailFolder(): String {
        return userEmail.trim().lowercase(Locale.US).replace(Regex("[^a-z0-9@._-]"), "_")
    }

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

        suspend fun fetchDashboardSummary(): DashboardSummary? = withContext(Dispatchers.IO) {
        try {
            val url = "$ddnBaseUrl?client_id=$clientId&client_password=$clientPassword"
            val res = client.newCall(Request.Builder().url(url).build()).execute()
            val body = res.body?.string() ?: return@withContext null
            val root = JsonParser.parseString(body).asJsonObject
            if ((root.get("status")?.asInt ?: 0) != 1) return@withContext null
            DashboardSummary(
                balanceAmount = root.get("balance_amount")?.asString ?: "0",
                packageName = root.get("package_name")?.asString ?: "LitePlus",
                billPerMonth = root.get("bill_per_month")?.asString ?: "650",
                expiry = root.get("service_end_datetime")?.asString ?: "--",
                isActive = (root.get("service_status")?.asInt ?: 0) == 1
            )
        } catch (e: Exception) {
            null
        }
    }

    suspend fun fetchProfile(): ClientProfile? = withContext(Dispatchers.IO) {
        try {
            val url = "$ddnBaseUrl?client_id=$clientId&client_password=$clientPassword&action=profile"
            val res = client.newCall(Request.Builder().url(url).build()).execute()
            val body = res.body?.string() ?: return@withContext null
            val root = JsonParser.parseString(body).asJsonObject
            if (!root.has("client") || root.get("client").isJsonNull) return@withContext null
            val c = root.getAsJsonObject("client")
            ClientProfile(
                fullName = c.get("full_name")?.asString ?: clientId,
                clientId = c.get("client_id")?.asString ?: clientId,
                phone = c.get("phone")?.asString ?: "",
                phone2 = c.get("phone2")?.asString ?: "",
                email = c.get("email")?.asString ?: "",
                address = c.get("present_address")?.asString ?: "",
                details = c.get("details")?.asString ?: "",
                joiningDate = c.get("joining_datetime")?.asString ?: "--",
                expiry = c.get("service_end_datetime")?.asString ?: "--",
                isActive = (c.get("service_status")?.asInt ?: 0) == 1
            )
        } catch (e: Exception) {
            null
        }
    }

    suspend fun fetchTorchSpeed(): TorchSpeedData? = withContext(Dispatchers.IO) {
        try {
            val url = "$ddnBaseUrl?client_id=$clientId&client_password=$clientPassword&action=torch"
            val res = client.newCall(Request.Builder().url(url).build()).execute()
            val body = res.body?.string() ?: return@withContext null
            val torch = JsonParser.parseString(body).asJsonObject
                .getAsJsonObject("client")
                ?.getAsJsonObject("original")
                ?.getAsJsonObject("torch_data") ?: return@withContext null
            val downLabel = torch.get("total_tx_size")?.asString ?: "0 KB"
            val upLabel = torch.get("total_rx_size")?.asString ?: "0 KB"
            val txBytes = torch.get("total_tx")?.asFloat ?: 0f
            val rxBytes = torch.get("total_rx")?.asFloat ?: 0f
            TorchSpeedData(downLabel, upLabel, txBytes / 1024f, rxBytes / 1024f)
        } catch (e: Exception) {
            null
        }
    }

    suspend fun fetchLiveSession(): SessionRecord? = withContext(Dispatchers.IO) {
        try {
            val url = "$ddnBaseUrl?client_id=$clientId&client_password=$clientPassword&action=live"
            val res = client.newCall(Request.Builder().url(url).build()).execute()
            val body = res.body?.string() ?: return@withContext null
            val original = JsonParser.parseString(body).asJsonObject
                .getAsJsonObject("live_status")?.getAsJsonObject("original") ?: return@withContext null
            val onlineElem = original.get("online") ?: return@withContext null
            if (onlineElem.isJsonNull || !onlineElem.isJsonObject) return@withContext null

            val online = onlineElem.asJsonObject
            val sessionId = online.get("session-id")?.asString ?: return@withContext null
            val oltSvc = online.get("service")?.asString ?: online.get("nas-port-id")?.asString
            val ipAddr = online.get("address")?.asString ?: online.get("framed-ip-address")?.asString
            val uptime = online.get("uptime")?.asString ?: "0s"
            val downloadMb = parseSizeToMb(online.get("interface_tx_byte")?.asString)
            val uploadMb = parseSizeToMb(online.get("interface_rx_byte")?.asString)

            val now = Date()
            SessionRecord(
                userEmail = userEmail,
                sessionId = sessionId,
                month = SimpleDateFormat("yyyy-MM", Locale.US).format(now),
                date = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(now),
                uptime = uptime,
                downloadMb = String.format(Locale.US, "%.2f", downloadMb).toDouble(),
                uploadMb = String.format(Locale.US, "%.2f", uploadMb).toDouble(),
                totalMb = String.format(Locale.US, "%.2f", downloadMb + uploadMb).toDouble(),
                updatedAt = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(now),
                oltInfo = oltSvc,
                ipAddress = ipAddr
            )
        } catch (e: Exception) {
            null
        }
    }

    suspend fun fetchPaymentHistory(): List<PaymentRecord> = withContext(Dispatchers.IO) {
        try {
            val url = "$ddnBaseUrl?client_id=$clientId&client_password=$clientPassword&action=payment-history"
            val res = client.newCall(Request.Builder().url(url).build()).execute()
            val body = res.body?.string() ?: return@withContext emptyList()
            val arr = JsonParser.parseString(body).asJsonArray
            arr.map { elem ->
                val obj = elem.asJsonObject
                PaymentRecord(
                    userEmail = userEmail,
                    datetime = obj.get("transaction_datetime")?.asString ?: "",
                    amount = obj.get("advance_amount")?.asString ?: "0",
                    discount = obj.get("discount_amount")?.asString ?: "0",
                    description = obj.get("description")?.asString ?: ""
                )
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    suspend fun fetchTicketCategories(): Map<String, String> = withContext(Dispatchers.IO) {
        try {
            val url = "$ddnBaseUrl?client_id=$clientId&client_password=$clientPassword&action=ticket-categories"
            val res = client.newCall(Request.Builder().url(url).build()).execute()
            val body = res.body?.string() ?: return@withContext emptyMap()
            val cats = JsonParser.parseString(body).asJsonObject.getAsJsonObject("ticket_categories")
            val map = linkedMapOf<String, String>()
            cats?.entrySet()?.forEach { map[it.key] = it.value.asString }
            map
        } catch (e: Exception) {
            emptyMap()
        }
    }

    private suspend fun uploadJsonToBucket(filePath: String, jsonContent: String): Boolean = withContext(Dispatchers.IO) {
        try {
            val endpoint = "$SUPABASE_URL/storage/v1/object/$BUCKET_NAME/$filePath"
            val body = jsonContent.toRequestBody("application/json; charset=utf-8".toMediaType())
            val req = Request.Builder()
                .url(endpoint)
                .addHeader("apikey", SUPABASE_KEY)
                .addHeader("Authorization", "Bearer $SUPABASE_KEY")
                .addHeader("x-upsert", "true")
                .post(body)
                .build()
            client.newCall(req).execute().isSuccessful
        } catch (e: Exception) {
            false
        }
    }

    suspend fun backupSessionToSupabase(record: SessionRecord): Boolean = withContext(Dispatchers.IO) {
        try {
            if (userEmail.isBlank()) return@withContext false
            val existing = fetchCloudSessions().toMutableList()
            val idx = existing.indexOfFirst { it.sessionId == record.sessionId }
            if (idx >= 0) existing[idx] = record else existing.add(0, record)
            val filePath = "${safeEmailFolder()}/sessions_backup.json"
            uploadJsonToBucket(filePath, gson.toJson(existing))
        } catch (e: Exception) {
            false
        }
    }

    suspend fun backupPaymentsToSupabase(payments: List<PaymentRecord>): Boolean = withContext(Dispatchers.IO) {
        try {
            if (userEmail.isBlank()) return@withContext false
            val sessions = fetchCloudSessions()
            val profile = fetchProfile()
            val fullBackup = FullPortalBackup(
                userEmail = userEmail,
                lastSyncedAt = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(Date()),
                profile = profile,
                sessions = sessions,
                payments = payments
            )
            val filePath = "${safeEmailFolder()}/full_portal_backup.json"
            uploadJsonToBucket(filePath, gson.toJson(fullBackup))
        } catch (e: Exception) {
            false
        }
    }

    suspend fun fetchCloudSessions(): List<SessionRecord> = withContext(Dispatchers.IO) {
        try {
            if (userEmail.isBlank()) return@withContext emptyList()
            val filePath = "${safeEmailFolder()}/sessions_backup.json"
            val endpoint = "$SUPABASE_URL/storage/v1/object/$BUCKET_NAME/$filePath"
            val req = Request.Builder()
                .url(endpoint)
                .addHeader("apikey", SUPABASE_KEY)
                .addHeader("Authorization", "Bearer $SUPABASE_KEY")
                .get()
                .build()
            val res = client.newCall(req).execute()
            if (!res.isSuccessful) return@withContext emptyList()
            val body = res.body?.string() ?: return@withContext emptyList()
            gson.fromJson(body, Array<SessionRecord>::class.java).toList()
        } catch (e: Exception) {
            emptyList()
        }
    }
}
