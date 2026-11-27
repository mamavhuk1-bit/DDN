package com.akter.ddntracker

import android.accounts.AccountManager
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.animation.AnimationUtils
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.akter.ddntracker.databinding.ActivityMainBinding
import com.google.android.material.card.MaterialCardView
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.*

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private val prefs by lazy { getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE) }

    private var liveSessionId: String = ""
    private var liveUptimeSeconds: Long = 0L
    private var liveDownMb: Double = 0.0
    private var liveUpMb: Double = 0.0
    private var liveSyncBadge: String = "Fetching..."

    private val themeNames = arrayOf(
        "1. Royal Purple (Default)",
        "2. Ocean Cyan Blue",
        "3. Emerald Forest",
        "4. Sunset Flame",
        "5. Midnight AMOLED Dark",
        "6. Crimson Ruby",
        "7. Golden Amber",
        "8. Indigo Neon",
        "9. Deep Teal Mint",
        "10. Cyber Magenta"
    )

    private val themePalettes = listOf(
        Triple("#4A00E0", "#8E2DE2", "#EEF2F6"),
        Triple("#006064", "#00ACC1", "#E0F7FA"),
        Triple("#1B5E20", "#43A047", "#E8F5E9"),
        Triple("#BF360C", "#F57C00", "#FFF3E0"),
        Triple("#121212", "#263238", "#181A20"),
        Triple("#880E4F", "#E91E63", "#FCE4EC"),
        Triple("#E65100", "#FFB300", "#FFF8E1"),
        Triple("#1A237E", "#3949AB", "#E8EAF6"),
        Triple("#004D40", "#00897B", "#E0F2F1"),
        Triple("#6A1B9A", "#D500F9", "#F3E5F5")
    )

    private val gmailPickerLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        if (result.resultCode == Activity.RESULT_OK) {
            val email = result.data?.getStringExtra(AccountManager.KEY_ACCOUNT_NAME)
            if (!email.isNullOrBlank()) {
                prefs.edit().putString("USER_EMAIL", email).apply()
                updateGmailUi()
                Toast.makeText(this, "Connected: $email", Toast.LENGTH_SHORT).show()
                loadAllPortalData(forceBackupAll = true)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        applySavedTheme()
        updateGmailUi()
        SessionSyncWorker.schedule(this)

        binding.cardLiveGraph.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
        binding.rowUsageCards.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))

        binding.btnConnectGmailDash.setOnClickListener {
            val intent = AccountManager.newChooseAccountIntent(
                null, null, arrayOf("com.google"), null, null, null, null
            )
            gmailPickerLauncher.launch(intent)
        }

        binding.btnThemes.setOnClickListener { showThemePickerDialog() }

        binding.btnLogout.setOnClickListener {
            prefs.edit().putBoolean("IS_LOGGED_IN", false).apply()
            startActivity(Intent(this, LoginActivity::class.java))
            finish()
        }

        // প্রতিটি বাটনের জন্য আলাদা নতুন উইন্ডো খুলবে
        binding.btnOpenSessions.setOnClickListener { openSubWindow("SESSIONS") }
        binding.btnOpenProfile.setOnClickListener { openSubWindow("PROFILE") }
        binding.btnOpenPayments.setOnClickListener { openSubWindow("PAYMENTS") }
        binding.btnOpenTickets.setOnClickListener { openSubWindow("TICKETS") }
        binding.btnOpenAbout.setOnClickListener { openSubWindow("ABOUT") }

        // মাসের কার্ডে ক্লিক করলে ওই মাসের দৈনিক (Daily) ব্যবহার দেখাবে
        binding.cardMonthlyClickable.setOnClickListener {
            openSubWindow("MONTHLY_DAILY")
        }

        binding.btnBackupNow.setOnClickListener {
            val email = prefs.getString("USER_EMAIL", "") ?: ""
            if (email.isBlank()) {
                Toast.makeText(this, "আগে ওপর থেকে Connect Gmail চাপুন!", Toast.LENGTH_SHORT).show()
            } else {
                Toast.makeText(this, "DDN বাকেটে সব ব্যাকআপ সেভ হচ্ছে...", Toast.LENGTH_SHORT).show()
                loadAllPortalData(forceBackupAll = true)
            }
        }

        binding.swipeRefresh.setOnRefreshListener {
            loadAllPortalData(forceBackupAll = false)
        }

        loadAllPortalData(forceBackupAll = false)
        startLive1SecondTicker()
        startRealtimeTorchLoop()
    }

    private fun openSubWindow(pageType: String) {
        val intent = Intent(this, SubPageActivity::class.java)
        intent.putExtra("PAGE_TYPE", pageType)
        startActivity(intent)
        overridePendingTransition(android.R.anim.slide_in_left, android.R.anim.slide_out_right)
    }

    private fun showThemePickerDialog() {
        val currentIdx = prefs.getInt("THEME_INDEX", 0)
        AlertDialog.Builder(this)
            .setTitle("🎨 ১০টি প্রিমিয়াম থিম থেকে বাছুন")
            .setSingleChoiceItems(themeNames, currentIdx) { dialog, which ->
                prefs.edit().putInt("THEME_INDEX", which).apply()
                applySavedTheme()
                dialog.dismiss()
            }
            .setNegativeButton("Close", null)
            .show()
    }

    private fun applySavedTheme() {
        val idx = prefs.getInt("THEME_INDEX", 0).coerceIn(0, themePalettes.size - 1)
        val (startHex, endHex, bgHex) = themePalettes[idx]

        val headerGrad = GradientDrawable(
            GradientDrawable.Orientation.TL_BR,
            intArrayOf(Color.parseColor(startHex), Color.parseColor(endHex))
        ).apply {
            cornerRadii = floatArrayOf(0f, 0f, 0f, 0f, 64f, 64f, 64f, 64f)
        }
        binding.headerBanner.background = headerGrad
        binding.swipeRefresh.setBackgroundColor(Color.parseColor(bgHex))
        binding.tvSectionHeading.setTextColor(if (idx == 4) Color.WHITE else Color.parseColor("#1F2937"))
    }

    private fun updateGmailUi() {
        val email = prefs.getString("USER_EMAIL", "") ?: ""
        if (email.isNotBlank()) {
            binding.tvGmailStatusBanner.text = "☁️ Cloud: $email"
            binding.btnConnectGmailDash.text = "Change"
        } else {
            binding.tvGmailStatusBanner.text = "☁️ Cloud Backup: Not Connected"
            binding.btnConnectGmailDash.text = "Connect Gmail"
        }
    }

    // প্রতি ১ সেকেন্ডে লাইভ সময় (Clock) এবং লাইভ Uptime আপডেট করবে
    private fun startLive1SecondTicker() {
        val clockFormat = SimpleDateFormat("hh:mm:ss a", Locale.US)
        lifecycleScope.launch {
            while (isActive) {
                binding.tvLiveClock.text = clockFormat.format(Date())
                if (liveSessionId.isNotBlank()) {
                    liveUptimeSeconds++
                    val uptimeStr = DataFormatter.formatSecondsToUptime(liveUptimeSeconds)
                    binding.tvLiveSessionDetails.text = """
                        Session ID: $liveSessionId   •   Uptime: $uptimeStr
                        Session Down: ${DataFormatter.formatMbSmart(liveDownMb)}   |   Session Up: ${DataFormatter.formatMbSmart(liveUpMb)}
                        $liveSyncBadge
                    """.trimIndent()
                }
                delay(1000)
            }
        }
    }

    // প্রতি ২ সেকেন্ডে লাইভ স্পিড গ্রাফ এবং প্রতি ১০ সেকেন্ডে সার্ভার থেকে আসল সেশন ডেটা রিফ্রেশ
    private fun startRealtimeTorchLoop() {
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val email = prefs.getString("USER_EMAIL", "") ?: ""
        val repo = DdnRepository(clientId, password, email)

        lifecycleScope.launch {
            var tickCount = 0
            while (isActive) {
                val speed = repo.fetchTorchSpeed()
                if (speed != null) {
                    binding.tvTorchSpeed.text = "↓ ${speed.downLabel}/s   ↑ ${speed.upLabel}/s"
                    binding.speedGraphView.addSpeedSample(speed.downKbps, speed.upKbps)
                }
                tickCount++
                if (tickCount % 5 == 0) {
                    val live = repo.fetchLiveSession()
                    if (live != null) {
                        liveSessionId = live.sessionId
                        liveUptimeSeconds = DataFormatter.parseUptimeToSeconds(live.uptime)
                        liveDownMb = live.downloadMb
                        liveUpMb = live.uploadMb
                    }
                }
                delay(2000)
            }
        }
    }

    private fun loadAllPortalData(forceBackupAll: Boolean) {
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val email = prefs.getString("USER_EMAIL", "") ?: ""

        binding.swipeRefresh.isRefreshing = true
        val repo = DdnRepository(clientId, password, email)

        lifecycleScope.launch {
            val profile = repo.fetchProfile()
            if (profile != null) {
                binding.tvHeaderUser.text = "${profile.fullName} • ${profile.clientId}"
                binding.tvAccountStatus.text = if (profile.isActive) "ACTIVE" else "EXPIRED"
                binding.tvAccountStatus.setTextColor(if (profile.isActive) Color.parseColor("#A5D6A7") else Color.parseColor("#FFCDD2"))
                binding.tvExpiryDate.text = profile.expiry.take(10)
            }

            val live = repo.fetchLiveSession()
            if (live != null) {
                liveSessionId = live.sessionId
                liveUptimeSeconds = DataFormatter.parseUptimeToSeconds(live.uptime)
                liveDownMb = live.downloadMb
                liveUpMb = live.uploadMb

                val synced = if (email.isNotBlank()) repo.backupSessionToSupabase(live) else false
                liveSyncBadge = when {
                    email.isBlank() -> "⚠️ Connect Gmail above to save cloud backup"
                    synced -> "✅ Auto-Backed up to DDN Bucket"
                    else -> "⚠️ Cloud sync pending"
                }
                binding.tvLiveSessionDetails.text = """
                    Session ID: $liveSessionId   •   Uptime: ${DataFormatter.formatSecondsToUptime(liveUptimeSeconds)}
                    Session Down: ${DataFormatter.formatMbSmart(liveDownMb)}   |   Session Up: ${DataFormatter.formatMbSmart(liveUpMb)}
                    $liveSyncBadge
                """.trimIndent()
            } else {
                liveSessionId = ""
                binding.tvLiveSessionDetails.text = "Not on DDN Wi-Fi right now (Showing DDN Bucket Backup)"
            }

            val sessions = repo.fetchCloudSessions()
            updateDailyAndMonthlyStats(sessions)
            renderDashboardSessionsOnly(sessions)

            if (forceBackupAll && email.isNotBlank()) {
                val payments = repo.fetchPaymentHistory()
                if (payments.isNotEmpty()) {
                    val ok = repo.backupPaymentsToSupabase(payments)
                    Toast.makeText(
                        this@MainActivity,
                        if (ok) "✅ Full Portal Backup saved in DDN Bucket!" else "⚠️ Check DDN Bucket Policy",
                        Toast.LENGTH_SHORT
                    ).show()
                }
            }

            binding.swipeRefresh.isRefreshing = false
        }
    }

    private fun updateDailyAndMonthlyStats(sessions: List<SessionRecord>) {
        val todayStr = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val monthStr = SimpleDateFormat("yyyy-MM", Locale.US).format(Date())

        val todayList = sessions.filter { it.date == todayStr }
        val todayDownMb = todayList.sumOf { it.downloadMb }
        val todayUpMb = todayList.sumOf { it.uploadMb }
        val todayTotalMb = todayDownMb + todayUpMb

        binding.tvDailyTotal.text = DataFormatter.formatMbSmart(todayTotalMb)
        binding.tvDailyBreakdown.text = "↓ ${DataFormatter.formatMbSmart(todayDownMb)}  ↑ ${DataFormatter.formatMbSmart(todayUpMb)}"

        val monthList = sessions.filter { it.month == monthStr }
        val monthDownMb = monthList.sumOf { it.downloadMb }
        val monthUpMb = monthList.sumOf { it.uploadMb }
        val monthTotalMb = monthDownMb + monthUpMb

        binding.tvMonthlyLabel.text = "MONTH ($monthStr) ↗"
        binding.tvMonthlyTotal.text = DataFormatter.formatMbSmart(monthTotalMb)
        binding.tvMonthlyBreakdown.text = "↓ ${DataFormatter.formatMbSmart(monthDownMb)}  ↑ ${DataFormatter.formatMbSmart(monthUpMb)} (${monthList.size})"
    }

    // ড্যাশবোর্ডের নিচে সবসময় শুধু সেশন হিস্ট্রি দেখাবে (অন্য বাটনগুলো আলাদা উইন্ডোতে খুলবে)
    private fun renderDashboardSessionsOnly(sessions: List<SessionRecord>) {
        binding.llDashboardSessions.removeAllViews()
        binding.tvSectionHeading.text = "Recent Cloud Sessions (${sessions.size})"

        if (sessions.isEmpty()) {
            addSessionCard("No Cloud Sessions Yet", "Connect Gmail above and pull down to backup live sessions.", "#6A1B9A")
            return
        }

        for (s in sessions.take(5)) {
            addSessionCard(
                "📅 ${s.date}   •   Session #${s.sessionId}",
                "⏱ Uptime: ${s.uptime}\n⬇️ Download: ${DataFormatter.formatMbSmart(s.downloadMb)}   |   ⬆️ Upload: ${DataFormatter.formatMbSmart(s.uploadMb)}\n📊 Total Used: ${DataFormatter.formatMbSmart(s.totalMb)}",
                "#0288D1"
            )
        }
    }

    private fun addSessionCard(title: String, body: String, stripeColorHex: String) {
        val card = MaterialCardView(this).apply {
            radius = 28f
            cardElevation = 4f
            val params = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
            params.setMargins(0, 0, 0, 22)
            layoutParams = params
            setOnClickListener { openSubWindow("SESSIONS") }
        }

        val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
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
        binding.llDashboardSessions.addView(card)
    }
}
