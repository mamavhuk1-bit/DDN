package com.mamavhuk.ddnportal.pro

import android.accounts.AccountManager
import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.View
import android.view.animation.AnimationUtils
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.mamavhuk.ddnportal.pro.databinding.ActivityMainBinding
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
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

    private var activeSessionId: String = ""
    private var activeUptimeSec: Long = 0L
    private var activeDownMb: Double = 0.0
    private var activeUpMb: Double = 0.0
    private var tvLiveDurationView: TextView? = null

    private var selectedMonthForDrilldown: String? = null

    private val themeNames = arrayOf(
        "1. DDN Official Deep Purple (Default)",
        "2. Emerald Matrix Green",
        "3. Deep Ocean Blue",
        "4. Sunset Crimson Orange",
        "5. Midnight AMOLED Pure Black",
        "6. Neon Indigo Violet",
        "7. Golden Amber Dark",
        "8. Rose Magenta Dark",
        "9. Arctic Teal Slate",
        "10. Cyberpunk Electric"
    )

    private val themePalettes = listOf(
        Triple("#7E22CE", "#3B0764", "#C084FC"),
        Triple("#064E3B", "#047857", "#10B981"),
        Triple("#0C4A6E", "#0284C7", "#38BDF8"),
        Triple("#7C2D12", "#EA580C", "#F97316"),
        Triple("#000000", "#1E293B", "#64748B"),
        Triple("#312E81", "#4F46E5", "#818CF8"),
        Triple("#78350F", "#D97706", "#FBBF24"),
        Triple("#831843", "#DB2777", "#F472B6"),
        Triple("#134E4A", "#0D9488", "#2DD4BF"),
        Triple("#581C87", "#C026D3", "#E879F9")
    )

    private val gmailPickerLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        if (result.resultCode == Activity.RESULT_OK) {
            val email = result.data?.getStringExtra(AccountManager.KEY_ACCOUNT_NAME)
            if (!email.isNullOrBlank()) {
                prefs.edit().putString("USER_EMAIL", email).apply()
                updateCloudEmailUi()
                Toast.makeText(this, "Connected: $email", Toast.LENGTH_SHORT).show()
                loadAllData(forceFullBackup = true)
            }
        }
    }

    
    private fun updateConnectionStatusCard(online: Boolean) {
        binding.fiberStatusView.isOnline = online
        if (online) {
            binding.cardConnectionStatus.setBackgroundResource(R.drawable.bg_dark_card)
            binding.tvConnStatusLabel.text = "OPTICAL FIBER & LINE STATUS"
            binding.tvConnStatusLabel.setTextColor(Color.parseColor("#94A3B8"))
            binding.tvConnBigStatus.text = "ONLINE"
            binding.tvConnBigStatus.setTextColor(Color.parseColor("#34D399"))
            binding.tvConnSubStatus.text = "Internet Active • Optical Signal Normal"
            binding.tvConnSubStatus.setTextColor(Color.parseColor("#A7F3D0"))
        } else {
            binding.cardConnectionStatus.setBackgroundResource(R.drawable.bg_fiber_cut_card)
            binding.tvConnStatusLabel.text = "CRITICAL OPTICAL ALERT"
            binding.tvConnStatusLabel.setTextColor(Color.parseColor("#FCA5A5"))
            binding.tvConnBigStatus.text = "No Laser - Fiber Cut Detected"
            binding.tvConnBigStatus.setTextColor(Color.parseColor("#EF4444"))
            binding.tvConnSubStatus.text = "ইন্টারনেট বিচ্ছিন্ন • ফাইবার তার কাটা পড়েছে (LOS)"
            binding.tvConnSubStatus.setTextColor(Color.parseColor("#FECACA"))
        }
    }

    
    private fun parseDurationToMillis(uptimeStr: String): Long {
        var totalSec = 0L
        val dMatch = Regex("""(\d+)\s*d""").find(uptimeStr)
        val hMatch = Regex("""(\d+)\s*h""").find(uptimeStr)
        val mMatch = Regex("""(\d+)\s*m""").find(uptimeStr)
        val sMatch = Regex("""(\d+)\s*s""").find(uptimeStr)
        if (dMatch != null) totalSec += (dMatch.groupValues[1].toLongOrNull() ?: 0L) * 86400L
        if (hMatch != null) totalSec += (hMatch.groupValues[1].toLongOrNull() ?: 0L) * 3600L
        if (mMatch != null) totalSec += (mMatch.groupValues[1].toLongOrNull() ?: 0L) * 60L
        if (sMatch != null) totalSec += (sMatch.groupValues[1].toLongOrNull() ?: 0L)
        return totalSec * 1000L
    }

    private fun formatSessionTimeRange(uptimeStr: String, endDateStr: String?): String {
        val durMs = parseDurationToMillis(uptimeStr)
        val timeFmt = java.text.SimpleDateFormat("hh:mm a", java.util.Locale.ENGLISH)
        val dateFmt = java.text.SimpleDateFormat("dd MMM", java.util.Locale.ENGLISH)
        if (durMs <= 0L) return "Started: Just now • Active"

        return try {
            if (endDateStr.isNullOrBlank()) {
                val startMs = System.currentTimeMillis() - durMs
                "Started: ${dateFmt.format(java.util.Date(startMs))}, ${timeFmt.format(java.util.Date(startMs))} • Running"
            } else {
                val patterns = listOf("yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd'T'HH:mm:ss", "yyyy-MM-dd")
                var endMs: Long? = null
                for (p in patterns) {
                    try {
                        val sdf = java.text.SimpleDateFormat(p, java.util.Locale.ENGLISH)
                        val dt = sdf.parse(endDateStr.trim())
                        if (dt != null) {
                            endMs = if (p == "yyyy-MM-dd") dt.time + (23 * 3600 + 59 * 60 + 59) * 1000L else dt.time
                            break
                        }
                    } catch (_: Exception) {}
                }
                val finalEnd = endMs ?: System.currentTimeMillis()
                val startMs = finalEnd - durMs
                "Time: ${timeFmt.format(java.util.Date(startMs))} → ${timeFmt.format(java.util.Date(finalEnd))}"
            }
        } catch (_: Exception) {
            "Duration: $uptimeStr"
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        applySavedTheme()
        updateCloudEmailUi()
        SessionSyncWorker.schedule(this)

        binding.btnTopTheme.setOnClickListener { showThemeDialog() }
        binding.btnTopRefresh.setOnClickListener { loadAllData(forceFullBackup = false) }
        binding.btnTopLogout.setOnClickListener {
            prefs.edit().putBoolean("IS_LOGGED_IN", false).apply()
            startActivity(Intent(this, LoginActivity::class.java))
            finish()
        }

        // Bottom 6 Tabs
        binding.navHome.setOnClickListener { selectTab("HOME") }
        binding.navSpeed.setOnClickListener { selectTab("SPEED") }
        binding.navPayments.setOnClickListener { selectTab("PAYMENTS") }
        binding.navComplain.setOnClickListener { selectTab("COMPLAIN") }
        binding.navCloud.setOnClickListener {
            selectedMonthForDrilldown = null
            selectTab("CLOUD")
        }
        binding.navProfile.setOnClickListener { selectTab("PROFILE") }

        binding.btnCloudPickGmail.setOnClickListener {
            val intent = AccountManager.newChooseAccountIntent(
                null, null, arrayOf("com.google"), null, null, null, null
            )
            gmailPickerLauncher.launch(intent)
        }

        binding.btnCloudSyncNow.setOnClickListener {
            val email = prefs.getString("USER_EMAIL", "") ?: ""
            if (email.isBlank()) {
                Toast.makeText(this, "আগে Gmail বাটনে ট্যাপ করে ইমেইল সিলেক্ট করুন", Toast.LENGTH_SHORT).show()
            } else {
                loadAllData(forceFullBackup = true)
            }
        }

        binding.swipeRefresh.setOnRefreshListener { loadAllData(forceFullBackup = false) }

        selectTab("HOME")
        loadAllData(forceFullBackup = false)
        startLive1SecondCounter()
        startRealtimeTorchLoop()
    }

    private fun selectTab(tab: String) {
        val views = listOf(
            binding.viewHome, binding.viewSpeed, binding.viewPayments,
            binding.viewComplain, binding.viewCloud, binding.viewProfile
        )
        views.forEach { it.visibility = View.GONE }

        val navs = listOf(
            binding.navHome, binding.navSpeed, binding.navPayments,
            binding.navComplain, binding.navCloud, binding.navProfile
        )
        navs.forEach {
            it.setTextColor(Color.parseColor("#94A3B8"))
            it.compoundDrawableTintList = ColorStateList.valueOf(Color.parseColor("#94A3B8"))
            it.background = null
            it.setTypeface(null, android.graphics.Typeface.NORMAL)
        }

        val activeColor = Color.parseColor("#34D399")
        when (tab) {
            "HOME" -> {
                binding.viewHome.visibility = View.VISIBLE
                binding.viewHome.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navHome.setTextColor(activeColor)
                binding.navHome.compoundDrawableTintList = ColorStateList.valueOf(activeColor)
                binding.navHome.setBackgroundResource(R.drawable.bg_nav_active_pill)
                binding.navHome.setTypeface(null, android.graphics.Typeface.BOLD)
            }
            "SPEED" -> {
                binding.viewSpeed.visibility = View.VISIBLE
                binding.viewSpeed.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navSpeed.setTextColor(activeColor)
                binding.navSpeed.compoundDrawableTintList = ColorStateList.valueOf(activeColor)
                binding.navSpeed.setBackgroundResource(R.drawable.bg_nav_active_pill)
                binding.navSpeed.setTypeface(null, android.graphics.Typeface.BOLD)
                renderSpeedSessions()
            }
            "PAYMENTS" -> {
                binding.viewPayments.visibility = View.VISIBLE
                binding.viewPayments.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navPayments.setTextColor(activeColor)
                binding.navPayments.compoundDrawableTintList = ColorStateList.valueOf(activeColor)
                binding.navPayments.setBackgroundResource(R.drawable.bg_nav_active_pill)
                binding.navPayments.setTypeface(null, android.graphics.Typeface.BOLD)
                renderPayments()
            }
            "COMPLAIN" -> {
                binding.viewComplain.visibility = View.VISIBLE
                binding.viewComplain.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navComplain.setTextColor(activeColor)
                binding.navComplain.compoundDrawableTintList = ColorStateList.valueOf(activeColor)
                binding.navComplain.setBackgroundResource(R.drawable.bg_nav_active_pill)
                binding.navComplain.setTypeface(null, android.graphics.Typeface.BOLD)
                renderComplainCategories()
            }
            "CLOUD" -> {
                binding.viewCloud.visibility = View.VISIBLE
                binding.viewCloud.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navCloud.setTextColor(activeColor)
                binding.navCloud.compoundDrawableTintList = ColorStateList.valueOf(activeColor)
                binding.navCloud.setBackgroundResource(R.drawable.bg_nav_active_pill)
                binding.navCloud.setTypeface(null, android.graphics.Typeface.BOLD)
                renderCloudTab()
            }
            "PROFILE" -> {
                binding.viewProfile.visibility = View.VISIBLE
                binding.viewProfile.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navProfile.setTextColor(activeColor)
                binding.navProfile.compoundDrawableTintList = ColorStateList.valueOf(activeColor)
                binding.navProfile.setBackgroundResource(R.drawable.bg_nav_active_pill)
                binding.navProfile.setTypeface(null, android.graphics.Typeface.BOLD)
                renderProfileTab()
            }
        }
    }

    private fun showThemeDialog() {
        val cur = prefs.getInt("THEME_INDEX", 0)
        AlertDialog.Builder(this)
            .setTitle("🎨 Select DDN Portal Theme")
            .setSingleChoiceItems(themeNames, cur) { d, which ->
                prefs.edit().putInt("THEME_INDEX", which).apply()
                applySavedTheme()
                d.dismiss()
            }
            .setNegativeButton("Close", null)
            .show()
    }

    private fun applySavedTheme() {
        val idx = prefs.getInt("THEME_INDEX", 0).coerceIn(0, themePalettes.size - 1)
        val (startHex, endHex, accentHex) = themePalettes[idx]
        val grad = GradientDrawable(
            GradientDrawable.Orientation.LEFT_RIGHT,
            intArrayOf(Color.parseColor(startHex), Color.parseColor(endHex))
        ).apply {
            cornerRadius = 48f
            setStroke(2, Color.parseColor("#33FFFFFF"))
        }
        binding.cardPackageHero.background = grad
        binding.topAccentLine.setBackgroundColor(Color.parseColor(accentHex))
    }

    private fun updateCloudEmailUi() {
        val email = prefs.getString("USER_EMAIL", "") ?: ""
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        binding.tvCloudFolderPath.text = "Folder: DDN/$clientId/"
        if (email.isNotBlank()) {
            binding.tvCloudEmail.text = email
            binding.tvCloudLastSync.text = "Auto-Backup Active (DDN Bucket)"
        } else {
            binding.tvCloudEmail.text = "Gmail Not Connected"
            binding.tvCloudLastSync.text = "Tap Gmail button to link backup"
        }
    }

    // প্রতি ১ সেকেন্ডে লাইভ সেশন আপটাইম কাউন্টার আপডেট করবে
    private fun startLive1SecondCounter() {
        lifecycleScope.launch {
            while (isActive) {
                if (activeSessionId.isNotBlank()) {
                    activeUptimeSec++
                    tvLiveDurationView?.text = DataFormatter.formatSecondsToUptime(activeUptimeSec)
                }
                delay(1000)
            }
        }
    }

    // প্রতি ২ সেকেন্ডে রিয়েল-টাইম স্পিড মিটার ও গ্রাফ আপডেট
    private fun startRealtimeTorchLoop() {
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val repo = DdnRepository(clientId, password, "")

        lifecycleScope.launch {
            while (isActive) {
                val speed = repo.fetchTorchSpeed()
                if (speed != null) {
                    binding.tvHomeLiveSpeed.text = "${speed.downLabel}/s ↓"
                    binding.tvSpeedTabDown.text = "${speed.downLabel}/s"
                    binding.tvSpeedTabUp.text = "${speed.upLabel}/s"
                    binding.liveLineGraph.addSpeedSample(speed.downKbps + speed.upKbps)
                }
                delay(2000)
            }
        }
    }

    private fun loadAllData(forceFullBackup: Boolean) {
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val email = prefs.getString("USER_EMAIL", "") ?: ""

        binding.swipeRefresh.isRefreshing = true
        val repo = DdnRepository(clientId, password, email)

        lifecycleScope.launch {
            val summary = repo.fetchDashboardSummary()
            if (summary != null) {
                binding.tvHomePackageName.text = summary.packageName
                binding.tvHomeBillAmount.text = "Bal: ৳${summary.balanceAmount}"
                binding.tvHomePackagePrice.text = "Plan: ৳${summary.billPerMonth}/mo"
                binding.tvHomeExpiry.text = summary.expiry.take(10)
                updateConnectionStatusCard(summary.isActive)
                binding.tvHomeOnlineBadge.text = if (summary.isActive) "● ONLINE • Active (৳${summary.billPerMonth}/mo)" else "● OFFLINE • Inactive"
            }

            val profile = repo.fetchProfile()
            if (profile != null) {
                cachedProfile = profile
                binding.tvTopSubtitle.text = "${if (profile.isActive) "Online" else "Offline"} • ${profile.clientId}"
                binding.tvHomeExpiry.text = profile.expiry.take(10)
                binding.tvHomeOnlineBadge.text = if (profile.isActive) "● ONLINE • Active" else "● OFFLINE • Inactive"
            }

            val live = repo.fetchLiveSession()
                val prefs = getSharedPreferences("ddn_prefs", MODE_PRIVATE)
                val savedOlt = prefs.getString("last_olt_name", "") ?: ""
                if (live != null && !live.oltInfo.isNullOrBlank()) {
                    prefs.edit().putString("last_olt_name", live.oltInfo).apply()
                    binding.fiberStatusView.oltName = live.oltInfo
                } else if (savedOlt.isNotBlank()) {
                    binding.fiberStatusView.oltName = savedOlt
                }
                val isLineOnline = (live != null)
                runOnUiThread {
                    updateConnectionStatusCard(isLineOnline)
                    if (cachedProfile != null) {
                        binding.tvTopSubtitle.text = "${if (isLineOnline) "Online" else "Offline"} • ${cachedProfile!!.clientId}"
                        binding.tvHomeOnlineBadge.text = if (isLineOnline) "• ONLINE • Active" else "• OFFLINE • Fiber Cut / LOS"
                    }
                }
            if (live != null) {
                activeSessionId = live.sessionId
                    if (!live.oltInfo.isNullOrBlank()) binding.fiberStatusView.oltName = live.oltInfo
                activeUptimeSec = DataFormatter.parseUptimeToSeconds(live.uptime)
                activeDownMb = live.downloadMb
                activeUpMb = live.uploadMb
                if (email.isNotBlank()) {
                    repo.backupSessionToSupabase(live)
                }
            }

            if (live == null) {
                    activeSessionId = ""
                    activeDownMb = 0.0
                    activeUpMb = 0.0
                }
                cachedSessions = repo.fetchCloudSessions()
            cachedPayments = repo.fetchPaymentHistory()
            cachedTickets = repo.fetchTicketCategories()

            // প্যাকেজ ও বিল পেমেন্ট হিস্ট্রি থেকে আপডেট


            if (forceFullBackup && email.isNotBlank() && cachedPayments.isNotEmpty()) {
                val ok = repo.backupPaymentsToSupabase(cachedPayments)
                Toast.makeText(
                    this@MainActivity,
                    if (ok) "✅ DDN Bucket Synced Successfully!" else "⚠️ Check DDN Bucket Policy",
                    Toast.LENGTH_SHORT
                ).show()
            }

            updateHomeDashboard()
            if (binding.viewSpeed.visibility == View.VISIBLE) renderSpeedSessions()
            if (binding.viewPayments.visibility == View.VISIBLE) renderPayments()
            if (binding.viewCloud.visibility == View.VISIBLE) renderCloudTab()
            if (binding.viewProfile.visibility == View.VISIBLE) renderProfileTab()

            binding.swipeRefresh.isRefreshing = false
        }
    }

    private fun updateHomeDashboard() {
        val currentMonth = SimpleDateFormat("yyyy-MM", Locale.US).format(Date())
        val monthLabel = SimpleDateFormat("MMMM yyyy", Locale.US).format(Date())
        binding.tvChartMonthTitle.text = "Usage of $monthLabel"

        val monthSessions = cachedSessions.filter { it.month == currentMonth }
        val downMb = monthSessions.sumOf { it.downloadMb }
        val upMb = monthSessions.sumOf { it.uploadMb }
        val totalMb = downMb + upMb

        binding.tvHomeMonthTotal.text = DataFormatter.formatMbSmart(totalMb)
        binding.tvHomeMonthDown.text = DataFormatter.formatMbSmart(downMb)
        binding.tvHomeMonthUp.text = DataFormatter.formatMbSmart(upMb)

        // Daily Bar Chart ডাটা সেট
        val dailyMap = monthSessions.groupBy { it.date }.toSortedMap()
        val chartBars = dailyMap.map { (dateStr, list) ->
            val parts = dateStr.split("-")
            val shortDate = if (parts.size == 3) "${parts[2]}/${parts[1]}" else dateStr
            DailyBarItem(
                label = shortDate,
                downMb = list.sumOf { it.downloadMb }.toFloat(),
                upMb = list.sumOf { it.uploadMb }.toFloat()
            )
        }
        binding.dailyBarChart.setData(chartBars)
    }

    private fun renderSpeedSessions() {
        binding.llSpeedSessionsContainer.removeAllViews()
        tvLiveDurationView = null

        // Active Session Card (হুবহু ২য় স্ক্রিনশটের সবুজ বর্ডার কার্ডের মতো)
        if (activeSessionId.isNotBlank()) {
            val activeCard = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundResource(R.drawable.bg_active_session_card)
                setPadding(36, 32, 36, 32)
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                lp.setMargins(0, 0, 0, 24)
                layoutParams = lp
            }

            val topRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            val tvBadge = TextView(this).apply {
                text = "● ACTIVE SESSION"
                textSize = 13f
                setTextColor(Color.parseColor("#34D399"))
                setTypeface(null, android.graphics.Typeface.BOLD)
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvUsage = TextView(this).apply {
                text = "↓ ${DataFormatter.formatMbSmart(activeDownMb)}  |  ↑ ${DataFormatter.formatMbSmart(activeUpMb)}"
                textSize = 12.5f
                setTextColor(Color.WHITE)
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            topRow.addView(tvBadge)
            topRow.addView(tvUsage)

            val bottomRow = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                setPadding(0, 18, 0, 0)
            }
            val tvInfo = TextView(this).apply {
                text = "Session ID: $activeSessionId\n${formatSessionTimeRange("", null)}"
                textSize = 12.5f
                setTextColor(Color.parseColor("#94A3B8"))
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvDuration = TextView(this).apply {
                text = DataFormatter.formatSecondsToUptime(activeUptimeSec)
                textSize = 19f
                setTextColor(Color.parseColor("#34D399"))
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            tvLiveDurationView = tvDuration
            bottomRow.addView(tvInfo)
            bottomRow.addView(tvDuration)

            activeCard.addView(topRow)
            activeCard.addView(bottomRow)
            binding.llSpeedSessionsContainer.addView(activeCard)
        }

        // Previous Completed Sessions
        val pastSessions = cachedSessions.filter { it.sessionId != activeSessionId }
        for (s in pastSessions) {
            val card = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundResource(R.drawable.bg_dark_card)
                setPadding(36, 32, 36, 32)
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                lp.setMargins(0, 0, 0, 22)
                layoutParams = lp
            }

            val topRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            val tvBadge = TextView(this).apply {
                text = "COMPLETED SESSION"
                textSize = 12.5f
                setTextColor(Color.parseColor("#38BDF8"))
                setTypeface(null, android.graphics.Typeface.BOLD)
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvUsage = TextView(this).apply {
                text = "↓ ${DataFormatter.formatMbSmart(s.downloadMb)}  |  ↑ ${DataFormatter.formatMbSmart(s.uploadMb)}"
                textSize = 12.5f
                setTextColor(Color.WHITE)
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            topRow.addView(tvBadge)
            topRow.addView(tvUsage)

            val bottomRow = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                setPadding(0, 16, 0, 0)
            }
            val tvInfo = TextView(this).apply {
                text = "${formatSessionTimeRange(s.uptime, s.date)}\nDate: ${s.date} • ID: ${s.sessionId}"
                textSize = 12.5f
                setTextColor(Color.parseColor("#94A3B8"))
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvUptime = TextView(this).apply {
                text = s.uptime
                textSize = 17f
                setTextColor(Color.WHITE)
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            bottomRow.addView(tvInfo)
            bottomRow.addView(tvUptime)

            card.addView(topRow)
            card.addView(bottomRow)
            binding.llSpeedSessionsContainer.addView(card)
        }
    }

    private fun renderPayments() {
        binding.llPaymentsContainer.removeAllViews()
        binding.tvPaymentCountBadge.text = "${cachedPayments.size} Records"

        for (p in cachedPayments) {
            val isBilled = p.amount.startsWith("-")
            val card = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundResource(R.drawable.bg_dark_card)
                setPadding(36, 30, 36, 30)
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                lp.setMargins(0, 0, 0, 20)
                layoutParams = lp
            }

            val topRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            val tvTag = TextView(this).apply {
                text = if (isBilled) "BILLED   ${p.datetime}" else "RECEIVED   ${p.datetime}"
                textSize = 12f
                setTextColor(if (isBilled) Color.parseColor("#F59E0B") else Color.parseColor("#34D399"))
                setTypeface(null, android.graphics.Typeface.BOLD)
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvAmt = TextView(this).apply {
                text = if (isBilled) "৳ ${p.amount}" else "+৳ ${p.amount}"
                textSize = 15.5f
                setTextColor(if (isBilled) Color.parseColor("#F59E0B") else Color.parseColor("#34D399"))
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            topRow.addView(tvTag)
            topRow.addView(tvAmt)

            val tvDesc = TextView(this).apply {
                text = p.description
                textSize = 13.5f
                setTextColor(Color.parseColor("#E2E8F0"))
                setPadding(0, 14, 0, 0)
            }

            card.addView(topRow)
            card.addView(tvDesc)
            binding.llPaymentsContainer.addView(card)
        }
    }

    private fun renderComplainCategories() {
        binding.llTicketsContainer.removeAllViews()
        for ((id, name) in cachedTickets) {
            val card = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundResource(R.drawable.bg_dark_card)
                setPadding(36, 30, 36, 30)
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                lp.setMargins(0, 0, 0, 18)
                layoutParams = lp
                setOnClickListener {
                    AlertDialog.Builder(this@MainActivity)
                        .setTitle("🎫 $name")
                        .setMessage("Ticket Category ID: #$id\nUser ID: ${cachedProfile?.clientId}\n\nDDN সাপোর্ট নাম্বারে কল করে এই ক্যাটাগরি আইডিটি বলুন।")
                        .setPositiveButton("OK", null)
                        .show()
                }
            }
            val tv = TextView(this).apply {
                text = "🎫  #$id  •  $name"
                textSize = 15f
                setTextColor(Color.WHITE)
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            card.addView(tv)
            binding.llTicketsContainer.addView(card)
        }
    }

    // Cloud Tab: মাসের নামে ক্লিক করলে ওই মাসের Date-wise Daily Usage দেখাবে (হুবহু ৪র্থ ও ৫ম স্ক্রিনশটের মতো)
    private fun renderCloudTab() {
        binding.llCloudMonthsContainer.removeAllViews()
        val drillMonth = selectedMonthForDrilldown

        if (drillMonth == null) {
            binding.tvCloudSectionTitle.text = "Saved Monthly Usage (Tap a month to view dates)"
            val groupedMonths = cachedSessions.groupBy { it.month }.toSortedMap(reverseOrder())
            if (groupedMonths.isEmpty()) {
                val empty = TextView(this).apply {
                    text = "No cloud data yet. Connect Gmail and tap Sync."
                    setTextColor(Color.parseColor("#94A3B8"))
                }
                binding.llCloudMonthsContainer.addView(empty)
                return
            }

            for ((monthKey, list) in groupedMonths) {
                val downMb = list.sumOf { it.downloadMb }
                val upMb = list.sumOf { it.uploadMb }
                val totalMb = downMb + upMb
                val daysCount = list.map { it.date }.distinct().size

                val card = LinearLayout(this).apply {
                    orientation = LinearLayout.VERTICAL
                    setBackgroundResource(R.drawable.bg_dark_card)
                    setPadding(36, 32, 36, 32)
                    val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                    lp.setMargins(0, 0, 0, 22)
                    layoutParams = lp
                    setOnClickListener {
                        selectedMonthForDrilldown = monthKey
                        renderCloudTab()
                    }
                }

                val row1 = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
                val tvM = TextView(this).apply {
                    text = " $monthKey"
                    textSize = 16.5f
                    setTextColor(Color.WHITE)
                    setTypeface(null, android.graphics.Typeface.BOLD)
                    layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                }
                val tvTot = TextView(this).apply {
                    text = "${DataFormatter.formatMbSmart(totalMb)}  >"
                    textSize = 16f
                    setTextColor(Color.parseColor("#34D399"))
                    setTypeface(null, android.graphics.Typeface.BOLD)
                }
                row1.addView(tvM)
                row1.addView(tvTot)

                val tvSub = TextView(this).apply {
                    text = "↓ Download: ${DataFormatter.formatMbSmart(downMb)}     ↑ Upload: ${DataFormatter.formatMbSmart(upMb)}\n$daysCount days recorded • Tap to see daily dates"
                    textSize = 12.5f
                    setTextColor(Color.parseColor("#38BDF8"))
                    setPadding(0, 14, 0, 0)
                    setLineSpacing(6f, 1f)
                }

                card.addView(row1)
                card.addView(tvSub)
                binding.llCloudMonthsContainer.addView(card)
            }
        } else {
            // Month Drilldown View (Date-wise Daily Usage)
            binding.tvCloudSectionTitle.text = "← Back to Months  |  Daily Usage ($drillMonth)"
            binding.tvCloudSectionTitle.setOnClickListener {
                selectedMonthForDrilldown = null
                binding.tvCloudSectionTitle.setOnClickListener(null)
                renderCloudTab()
            }

            val monthSessions = cachedSessions.filter { it.month == drillMonth }
            val byDate = monthSessions.groupBy { it.date }.toSortedMap(reverseOrder())

            for ((dateStr, dayList) in byDate) {
                val dDown = dayList.sumOf { it.downloadMb }
                val dUp = dayList.sumOf { it.uploadMb }
                val dTot = dDown + dUp

                val card = LinearLayout(this).apply {
                    orientation = LinearLayout.VERTICAL
                    setBackgroundResource(R.drawable.bg_dark_card)
                    setPadding(36, 28, 36, 28)
                    val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                    lp.setMargins(0, 0, 0, 18)
                    layoutParams = lp
                }

                val row1 = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
                val tvD = TextView(this).apply {
                    text = " $dateStr"
                    textSize = 15.5f
                    setTextColor(Color.WHITE)
                    setTypeface(null, android.graphics.Typeface.BOLD)
                    layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                }
                val tvT = TextView(this).apply {
                    text = "Total: ${DataFormatter.formatMbSmart(dTot)}"
                    textSize = 14.5f
                    setTextColor(Color.parseColor("#34D399"))
                    setTypeface(null, android.graphics.Typeface.BOLD)
                }
                row1.addView(tvD)
                row1.addView(tvT)

                val tvSub = TextView(this).apply {
                    text = "↓ Download: ${DataFormatter.formatMbSmart(dDown)}          ↑ Upload: ${DataFormatter.formatMbSmart(dUp)}"
                    textSize = 12.5f
                    setTextColor(Color.parseColor("#38BDF8"))
                    setPadding(0, 12, 0, 0)
                }

                card.addView(row1)
                card.addView(tvSub)
                binding.llCloudMonthsContainer.addView(card)
            }
        }
    }

    // Profile & About Tab (হুবহু ৬ষ্ঠ স্ক্রিনশটের মতো কপি আইকনসহ কার্ড + About)
        private fun formatFiberTechnicalDetails(raw: String): String {
        val keys = listOf(
            "Package", "OTC", "M/R", "Fiber M", "Fiber Team Leader",
            "Onu Brand", "Onu S/N", "Onu Mac", "Splitter id",
            "Splitter core color", "Splitter location", "User cable id",
            "user cable color", "User cable color", "Support", "Date"
        )
        var formatted = raw.trim().replace(Regex("\\s+"), " ")
        for (k in keys) {
            formatted = formatted.replace(
                Regex("(?i)(?<!^)(?<!\\n)\\b(" + Regex.escape(k) + ")\\s*:"),
                "\n• $1:"
            )
        }
        if (!formatted.startsWith("• ") && formatted.contains(":")) {
            formatted = "• " + formatted.replaceFirst(Regex("\\s*:"), ":")
        }
        return formatted.trim()
    }

    private fun renderProfileTab() {
        binding.llProfileDetailsContainer.removeAllViews()
        val p = cachedProfile
        if (p != null) {
            binding.tvProfName.text = p.fullName.uppercase(Locale.US)
            binding.tvProfEmail.text = p.email.ifBlank { prefs.getString("USER_EMAIL", "") }

            addProfileItemCard("🪪", "User ID", p.clientId, copyable = true)
            addProfileItemCard("📱", "Mobile Number", p.phone, copyable = true)
            addProfileItemCard("🏠", "Connection Address", p.address, copyable = false)
            addProfileItemCard("🔌", "Fiber & ONU Technical Details", formatFiberTechnicalDetails(p.details), copyable = false)
        }

        // Animated About Card (Visual Studio Code, Gemini AI, GitHub)
        val aboutCard = addProfileItemCard(
            "🚀",
            "About DDN USER PORTAL",
            "এই অ্যাপটি Visual Studio Code (VS Code), Gemini AI এবং GitHub Actions-এর অত্যাধুনিক প্রযুক্তির সমন্বয়ে তৈরি করা হয়েছে। ক্লাউড ব্যাকআপের জন্য Supabase DDN Bucket যুক্ত রয়েছে।",
            copyable = false
        )
        aboutCard.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
    }

    private fun addProfileItemCard(icon: String, label: String, value: String, copyable: Boolean): LinearLayout {
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = android.view.Gravity.CENTER_VERTICAL
            setBackgroundResource(R.drawable.bg_dark_card)
            setPadding(36, 30, 36, 30)
            val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
            lp.setMargins(0, 0, 0, 20)
            layoutParams = lp
            if (copyable) {
                setOnClickListener {
                    val cb = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                    cb.setPrimaryClip(ClipData.newPlainText(label, value))
                    Toast.makeText(this@MainActivity, "$label copied!", Toast.LENGTH_SHORT).show()
                }
            }
        }

        val tvIcon = TextView(this).apply {
            text = icon
            textSize = 22f
            setPadding(0, 0, 28, 0)
        }

        val col = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        val tvLbl = TextView(this).apply {
            text = label
            textSize = 12f
            setTextColor(Color.parseColor("#94A3B8"))
        }
        val tvVal = TextView(this).apply {
            text = value
            textSize = 14.5f
            setTextColor(Color.WHITE)
            setTypeface(null, android.graphics.Typeface.BOLD)
            setPadding(0, 4, 0, 0)
            setLineSpacing(4f, 1f)
        }
        col.addView(tvLbl)
        col.addView(tvVal)
        card.addView(tvIcon)
        card.addView(col)

        if (copyable) {
            val tvCopy = TextView(this).apply {
                text = "📋"
                textSize = 18f
            }
            card.addView(tvCopy)
        }

        binding.llProfileDetailsContainer.addView(card)
        return card
    }
}
