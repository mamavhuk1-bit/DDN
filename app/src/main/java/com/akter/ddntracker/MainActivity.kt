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

    private var cachedSessions: List<SessionRecord> = emptyList()
    private var cachedPayments: List<PaymentRecord> = emptyList()
    private var cachedProfile: ClientProfile? = null
    private var cachedTickets: Map<String, String> = emptyMap()
    private var activeTab = "SESSIONS"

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
        Triple("#4A00E0", "#8E2DE2", "#EEF2F6"), // 1. Royal Purple
        Triple("#006064", "#00ACC1", "#E0F7FA"), // 2. Ocean Cyan
        Triple("#1B5E20", "#43A047", "#E8F5E9"), // 3. Emerald
        Triple("#BF360C", "#F57C00", "#FFF3E0"), // 4. Sunset
        Triple("#121212", "#263238", "#181A20"), // 5. Midnight Dark
        Triple("#880E4F", "#E91E63", "#FCE4EC"), // 6. Crimson
        Triple("#E65100", "#FFB300", "#FFF8E1"), // 7. Golden
        Triple("#1A237E", "#3949AB", "#E8EAF6"), // 8. Indigo
        Triple("#004D40", "#00897B", "#E0F2F1"), // 9. Teal
        Triple("#6A1B9A", "#D500F9", "#F3E5F5")  // 10. Cyber Magenta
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

        // Smooth 60fps Entry Animations
        binding.cardLiveGraph.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
        binding.rowUsageCards.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))

        binding.btnConnectGmailDash.setOnClickListener {
            val intent = AccountManager.newChooseAccountIntent(
                null, null, arrayOf("com.google"), null, null, null, null
            )
            gmailPickerLauncher.launch(intent)
        }

        binding.btnThemes.setOnClickListener {
            showThemePickerDialog()
        }

        binding.btnLogout.setOnClickListener {
            prefs.edit().putBoolean("IS_LOGGED_IN", false).apply()
            startActivity(Intent(this, LoginActivity::class.java))
            finish()
        }

        binding.btnTabSessions.setOnClickListener { switchTab("SESSIONS") }
        binding.btnTabProfile.setOnClickListener { switchTab("PROFILE") }
        binding.btnTabPayments.setOnClickListener { switchTab("PAYMENTS") }
        binding.btnTabTickets.setOnClickListener { switchTab("TICKETS") }
        binding.btnTabAbout.setOnClickListener { switchTab("ABOUT") }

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
        startRealtimeTorchLoop()
    }

    private fun switchTab(tab: String) {
        activeTab = tab
        binding.llDynamicContainer.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
        renderActiveTab()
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

    private fun startRealtimeTorchLoop() {
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val repo = DdnRepository(clientId, password, "")

        lifecycleScope.launch {
            while (isActive) {
                val speed = repo.fetchTorchSpeed()
                if (speed != null) {
                    binding.tvTorchSpeed.text = "↓ ${speed.downLabel}/s   ↑ ${speed.upLabel}/s"
                    binding.speedGraphView.addSpeedSample(speed.downKbps, speed.upKbps)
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
                cachedProfile = profile
                binding.tvHeaderUser.text = "${profile.fullName} • ${profile.clientId}"
                binding.tvAccountStatus.text = if (profile.isActive) "ACTIVE" else "EXPIRED"
                binding.tvAccountStatus.setTextColor(if (profile.isActive) Color.parseColor("#A5D6A7") else Color.parseColor("#FFCDD2"))
                binding.tvExpiryDate.text = profile.expiry.take(10)
            }

            val live = repo.fetchLiveSession()
            if (live != null) {
                val synced = if (email.isNotBlank()) repo.backupSessionToSupabase(live) else false
                val statusStr = when {
                    email.isBlank() -> "⚠️ Connect Gmail above to save cloud backup"
                    synced -> "✅ Auto-Backed up to DDN Bucket"
                    else -> "⚠️ Cloud sync pending"
                }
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

            if (forceBackupAll && email.isNotBlank() && cachedPayments.isNotEmpty()) {
                val payBackedUp = repo.backupPaymentsToSupabase(cachedPayments)
                Toast.makeText(
                    this@MainActivity,
                    if (payBackedUp) "✅ Full Portal Backup saved in DDN Bucket!" else "⚠️ Check DDN Bucket Policy",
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
                    addCard("No Cloud Sessions Yet", "Connect Gmail above and pull down to backup live sessions.", "#6A1B9A")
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
            "PROFILE" -> {
                binding.tvSectionHeading.text = "👤 My DDN User Profile"
                val p = cachedProfile
                if (p == null) {
                    addCard("Profile Unavailable", "Pull down to refresh profile data.", "#6A1B9A")
                } else {
                    addCard(
                        "🪪 Personal & Account Information",
                        "Name: ${p.fullName}\nClient ID: ${p.clientId}\nPrimary Phone: ${p.phone}\nAlt Phone: ${p.phone2}\nEmail: ${p.email}\nJoining Date: ${p.joiningDate}\nExpiry Date: ${p.expiry}",
                        "#6A1B9A"
                    )
                    addCard(
                        "🏠 Connection Address & Fiber Line",
                        "Address: ${p.address}\n\nTechnical Details:\n${p.details}",
                        "#00897B"
                    )
                }
            }
            "PAYMENTS" -> {
                binding.tvSectionHeading.text = "💳 Billing & Payment History (${cachedPayments.size})"
                if (cachedPayments.isEmpty()) {
                    addCard("No Payment History", "Pull down to refresh billing records.", "#00897B")
                } else {
                    for (p in cachedPayments) {
                        val isCharge = p.amount.startsWith("-")
                        val accent = if (isCharge) "#D84315" else "#2E7D32"
                        val label = if (isCharge) "Bill Deducted: ৳${p.amount.removePrefix("-")}" else "Payment Received: ৳${p.amount}"
                        addCard("💳 $label", "🗓 Date: ${p.datetime}\n📝 ${p.description}", accent)
                    }
                }
            }
            "TICKETS" -> {
                binding.tvSectionHeading.text = "🎫 Support Ticket Categories"
                for ((id, name) in cachedTickets) {
                    addCard("🎫 Category #$id: $name", "Tap to view support instructions for $name", "#E65100") {
                        AlertDialog.Builder(this)
                            .setTitle("Support: $name")
                            .setMessage("Category ID: $id\nUser ID: ${cachedProfile?.clientId}\n\nContact DDN Support with this Category ID for priority resolution.")
                            .setPositiveButton("OK", null)
                            .show()
                    }
                }
            }
            "ABOUT" -> {
                binding.tvSectionHeading.text = "ℹ️ About DDN User Portal"
                val card = addCard(
                    "🚀 Engineered with Modern AI & Dev Stack",
                    "এই অ্যাপ্লিকেশনটি অত্যাধুনিক প্রযুক্তির সমন্বয়ে ডেভেলপ করা হয়েছে:\n\n" +
                    "💻 Visual Studio Code (VS Code): সম্পূর্ণ প্রজেক্ট আর্কিটেকচার, Kotlin কোডিং এবং UI ডিজাইন এডিটিং পরিবেশ।\n\n" +
                    "🤖 Gemini AI: রিয়েল-টাইম API ইন্টিগ্রেশন, 60fps লাইভ গ্রাফ লজিক এবং স্মার্ট অটোমেশন কোড জেনারেশন।\n\n" +
                    "🐙 GitHub & GitHub Actions: সোর্স কোড ভার্সন কন্ট্রোল এবং অটোমেটেড ক্লাউড APK বিল্ড পাইপলাইন।\n\n" +
                    "☁️ Supabase Cloud Storage: নিরাপদ ও আজীবন স্থায়ী DDN বাকেট ব্যাকআপ সিস্টেম।",
                    "#4A00E0"
                )
                card.startAnimation(AnimationUtils.loadAnimation(this, R.anim.pulse_scale))
            }
        }
    }

    private fun addCard(title: String, body: String, stripeColorHex: String, onClick: (() -> Unit)? = null): MaterialCardView {
        val card = MaterialCardView(this).apply {
            radius = 28f
            cardElevation = 4f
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
        return card
    }
}
