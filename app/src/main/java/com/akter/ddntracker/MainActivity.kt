package com.akter.ddntracker

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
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

    private var cachedSessions: List<SessionRecord> = emptyList()
    private var cachedPayments: List<PaymentRecord> = emptyList()
    private var cachedProfile: ClientProfile? = null
    private var cachedTickets: Map<String, String> = emptyMap()
    private var activeTab = "SESSIONS"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        SessionSyncWorker.schedule(this)

        binding.btnLogout.setOnClickListener {
            prefs.edit().putBoolean("IS_LOGGED_IN", false).apply()
            startActivity(Intent(this, LoginActivity::class.java))
            finish()
        }

        binding.btnTabDashboard.setOnClickListener {
            activeTab = "SESSIONS"
            renderActiveTab()
        }
        binding.btnTabSessions.setOnClickListener {
            activeTab = "SESSIONS"
            renderActiveTab()
        }
        binding.btnTabPayments.setOnClickListener {
            activeTab = "PAYMENTS"
            renderActiveTab()
        }
        binding.btnTabTickets.setOnClickListener {
            activeTab = "TICKETS"
            renderActiveTab()
        }

        binding.btnBackupNow.setOnClickListener {
            Toast.makeText(this, "Saving full backup to DDN bucket...", Toast.LENGTH_SHORT).show()
            loadAllPortalData(forceBackupAll = true)
        }

        binding.swipeRefresh.setOnRefreshListener {
            loadAllPortalData(forceBackupAll = false)
        }

        loadAllPortalData(forceBackupAll = false)
    }

    private fun loadAllPortalData(forceBackupAll: Boolean) {
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val email = prefs.getString("USER_EMAIL", "") ?: ""

        binding.tvCloudBadge.text = email
        binding.swipeRefresh.isRefreshing = true

        val repo = DdnRepository(clientId, password, email)

        lifecycleScope.launch {
            val profile = repo.fetchProfile()
            if (profile != null) {
                cachedProfile = profile
                binding.tvHeaderUser.text = "${profile.fullName} (${profile.clientId})"
                binding.tvAccountStatus.text = if (profile.isActive) "ACTIVE" else "EXPIRED"
                binding.tvAccountStatus.setTextColor(if (profile.isActive) Color.parseColor("#A5D6A7") else Color.parseColor("#FFCDD2"))
                binding.tvExpiryDate.text = profile.expiry.take(10)
            }

            val speed = repo.fetchTorchSpeed()
            if (speed != null) {
                binding.tvTorchSpeed.text = "↓ ${speed.first}/s   ↑ ${speed.second}/s"
            }

            val live = repo.fetchLiveSession()
            if (live != null) {
                val synced = repo.backupSessionToSupabase(live)
                val statusStr = if (synced) "✅ Backed up to DDN Bucket" else "⚠️ Check DDN Bucket Policy"
                binding.tvLiveSessionDetails.text = """
                    Session ID: ${live.sessionId}   •   Uptime: ${live.uptime}
                    Session Down: ${live.downloadMb} MB   |   Session Up: ${live.uploadMb} MB
                    $statusStr
                """.trimIndent()
            } else {
                binding.tvLiveSessionDetails.text = "Not on DDN Wi-Fi right now (Showing DDN Bucket Backup)"
            }

            cachedSessions = repo.fetchCloudSessions()
            updateDailyAndMonthlyStats(cachedSessions)

            cachedPayments = repo.fetchPaymentHistory()
            cachedTickets = repo.fetchTicketCategories()

            if (forceBackupAll && cachedPayments.isNotEmpty()) {
                val payBackedUp = repo.backupPaymentsToSupabase(cachedPayments)
                Toast.makeText(
                    this@MainActivity,
                    if (payBackedUp) "✅ Full Portal Backup saved in DDN Bucket!" else "⚠️ Check DDN Bucket Policy in Supabase",
                    Toast.LENGTH_SHORT
                ).show()
            }

            renderActiveTab()
            binding.swipeRefresh.isRefreshing = false
        }
    }

    private fun updateDailyAndMonthlyStats(sessions: List<SessionRecord>) {
        val todayStr = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val monthStr = SimpleDateFormat("yyyy-MM", Locale.US).format(Date())

        val todayList = sessions.filter { it.date == todayStr }
        val todayDownMb = todayList.sumOf { it.downloadMb }
        val todayUpMb = todayList.sumOf { it.uploadMb }
        val todayTotalGb = (todayDownMb + todayUpMb) / 1024.0

        binding.tvDailyTotal.text = String.format(Locale.US, "%.2f GB", todayTotalGb)
        binding.tvDailyBreakdown.text = String.format(Locale.US, "↓ %.0f MB  ↑ %.0f MB", todayDownMb, todayUpMb)

        val monthList = sessions.filter { it.month == monthStr }
        val monthDownGb = monthList.sumOf { it.downloadMb } / 1024.0
        val monthUpGb = monthList.sumOf { it.uploadMb } / 1024.0
        val monthTotalGb = monthDownGb + monthUpGb

        binding.tvMonthlyLabel.text = "MONTH ($monthStr)"
        binding.tvMonthlyTotal.text = String.format(Locale.US, "%.2f GB", monthTotalGb)
        binding.tvMonthlyBreakdown.text = String.format(Locale.US, "↓ %.2fG  ↑ %.2fG (%d)", monthDownGb, monthUpGb, monthList.size)
    }

    private fun renderActiveTab() {
        binding.llDynamicContainer.removeAllViews()
        when (activeTab) {
            "SESSIONS" -> {
                binding.tvSectionHeading.text = "DDN Bucket Session History (${cachedSessions.size})"
                if (cachedSessions.isEmpty()) {
                    addCard("No Sessions Found", "Connect to DDN Wi-Fi and pull down to sync.", "#6A1B9A")
                } else {
                    for (s in cachedSessions) {
                        addCard(
                            "📅 ${s.date}   •   Session #${s.sessionId}",
                            "⏱ Uptime: ${s.uptime}\n⬇️ Download: ${s.downloadMb} MB   |   ⬆️ Upload: ${s.uploadMb} MB\n📊 Total Used: ${s.totalMb} MB",
                            "#0288D1"
                        )
                    }
                }
            }
            "PAYMENTS" -> {
                binding.tvSectionHeading.text = "Billing & Payment History (${cachedPayments.size})"
                if (cachedPayments.isEmpty()) {
                    addCard("No Payment History", "Pull down to refresh billing records.", "#00897B")
                } else {
                    for (p in cachedPayments) {
                        val isCharge = p.amount.startsWith("-")
                        val accent = if (isCharge) "#D84315" else "#2E7D32"
                        val label = if (isCharge) "Bill Deducted: ৳${p.amount.removePrefix("-")}" else "Payment Received: ৳${p.amount}"
                        addCard(
                            "💳 $label",
                            "🗓 Date: ${p.datetime}\n📝 ${p.description}",
                            accent
                        )
                    }
                }
            }
            "TICKETS" -> {
                binding.tvSectionHeading.text = "Support Categories & Line Info"
                cachedProfile?.let { prof ->
                    addCard(
                        "🔌 Fiber & ONU Technical Details",
                        "Address: ${prof.address}\nPhone: ${prof.phone}\n\n${prof.details}",
                        "#4A00E0"
                    )
                }
                for ((id, name) in cachedTickets) {
                    addCard(
                        "🎫 Ticket Category #$id: $name",
                        "Tap to view support details for $name",
                        "#E65100"
                    ) {
                        AlertDialog.Builder(this)
                            .setTitle("Support Ticket: $name")
                            .setMessage("Category ID: $id\nAccount: ${cachedProfile?.clientId}\n\nCall DDN Support with this Category ID for faster service.")
                            .setPositiveButton("OK", null)
                            .show()
                    }
                }
            }
        }
    }

    private fun addCard(title: String, body: String, stripeColorHex: String, onClick: (() -> Unit)? = null) {
        val card = MaterialCardView(this).apply {
            radius = 28f
            cardElevation = 3f
            val params = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
            params.setMargins(0, 0, 0, 22)
            layoutParams = params
            if (onClick != null) setOnClickListener { onClick() }
        }

        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
        }

        val colorBar = android.view.View(this).apply {
            layoutParams = LinearLayout.LayoutParams(16, LinearLayout.LayoutParams.MATCH_PARENT)
            setBackgroundColor(Color.parseColor(stripeColorHex))
        }

        val textCol = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(32, 26, 32, 26)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }

        val tvTitle = TextView(this).apply {
            text = title
            textSize = 14.5f
            setTextColor(Color.parseColor("#111827"))
            setTypeface(null, android.graphics.Typeface.BOLD)
        }

        val tvBody = TextView(this).apply {
            text = body
            textSize = 13f
            setTextColor(Color.parseColor("#4B5563"))
            setPadding(0, 10, 0, 0)
            setLineSpacing(4f, 1f)
        }

        textCol.addView(tvTitle)
        textCol.addView(tvBody)
        row.addView(colorBar)
        row.addView(textCol)
        card.addView(row)
        binding.llDynamicContainer.addView(card)
    }
}
