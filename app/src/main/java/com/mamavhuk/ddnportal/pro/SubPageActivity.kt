package com.mamavhuk.ddnportal.pro

import android.content.Context
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.animation.AnimationUtils
import android.widget.LinearLayout
import android.widget.TextView
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.mamavhuk.ddnportal.pro.databinding.ActivitySubPageBinding
import com.google.android.material.card.MaterialCardView
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.*

class SubPageActivity : AppCompatActivity() {

    private lateinit var binding: ActivitySubPageBinding
    private val prefs by lazy { getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE) }
    private var pageType: String = "SESSIONS"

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

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivitySubPageBinding.inflate(layoutInflater)
        setContentView(binding.root)

        pageType = intent.getStringExtra("PAGE_TYPE") ?: "SESSIONS"
        applyTheme()

        binding.btnBackSub.setOnClickListener {
            finish()
            overridePendingTransition(android.R.anim.slide_in_left, android.R.anim.slide_out_right)
        }

        binding.subSwipeRefresh.setOnRefreshListener {
            loadPageContent()
        }

        loadPageContent()
    }

    private fun applyTheme() {
        val idx = prefs.getInt("THEME_INDEX", 0).coerceIn(0, themePalettes.size - 1)
        val (startHex, endHex, bgHex) = themePalettes[idx]
        val grad = GradientDrawable(
            GradientDrawable.Orientation.TL_BR,
            intArrayOf(Color.parseColor(startHex), Color.parseColor(endHex))
        ).apply {
            cornerRadii = floatArrayOf(0f, 0f, 0f, 0f, 56f, 56f, 56f, 56f)
        }
        binding.subHeaderBanner.background = grad
        binding.subRootLayout.setBackgroundColor(Color.parseColor(bgHex))
    }

    private fun loadPageContent() {
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val email = prefs.getString("USER_EMAIL", "") ?: ""
        val repo = DdnRepository(clientId, password, email)

        binding.subSwipeRefresh.isRefreshing = true
        binding.llSubContainer.removeAllViews()

        lifecycleScope.launch {
            when (pageType) {
                "SESSIONS" -> {
                    binding.tvSubPageTitle.text = "📊 All Cloud Sessions"
                    val sessions = repo.fetchCloudSessions()
                    if (sessions.isEmpty()) {
                        addInfoCard("No Cloud Sessions Found", "Connect Gmail on Dashboard and sync live sessions.", "#0288D1")
                    } else {
                        for (s in sessions) {
                            addInfoCard(
                                "📅 ${s.date}   •   Session #${s.sessionId}",
                                "⏱ Uptime: ${s.uptime}\n⬇️ Download: ${DataFormatter.formatMbSmart(s.downloadMb)}   |   ⬆️ Upload: ${DataFormatter.formatMbSmart(s.uploadMb)}\n📊 Total Used: ${DataFormatter.formatMbSmart(s.totalMb)}",
                                "#0288D1"
                            )
                        }
                    }
                }
                "MONTHLY_DAILY" -> {
                    val currentMonth = SimpleDateFormat("yyyy-MM", Locale.US).format(Date())
                    binding.tvSubPageTitle.text = "📅 Daily Usage ($currentMonth)"
                    val sessions = repo.fetchCloudSessions().filter { it.month == currentMonth }
                    if (sessions.isEmpty()) {
                        addInfoCard("No Data for $currentMonth", "Connect Gmail and backup sessions to view daily breakdown.", "#E65100")
                    } else {
                        // তারিখ অনুযায়ী গ্রুপ করে দৈনিক হিসাব বের করা
                        val groupedByDate = sessions.groupBy { it.date }.toSortedMap(reverseOrder())
                        for ((date, daySessions) in groupedByDate) {
                            val dayDown = daySessions.sumOf { it.downloadMb }
                            val dayUp = daySessions.sumOf { it.uploadMb }
                            val dayTotal = dayDown + dayUp
                            addInfoCard(
                                "📆 Date: $date  (${daySessions.size} Sessions)",
                                "📊 Total Daily Usage: ${DataFormatter.formatMbSmart(dayTotal)}\n⬇️ Download: ${DataFormatter.formatMbSmart(dayDown)}   |   ⬆️ Upload: ${DataFormatter.formatMbSmart(dayUp)}",
                                "#00897B"
                            )
                        }
                    }
                }
                "PROFILE" -> {
                    binding.tvSubPageTitle.text = "👤 My DDN Profile"
                    val p = repo.fetchProfile()
                    if (p == null) {
                        addInfoCard("Profile Unavailable", "Check network connection and pull down to retry.", "#6A1B9A")
                    } else {
                        addInfoCard(
                            "🪪 Subscriber Information",
                            "Full Name: ${p.fullName}\nClient ID: ${p.clientId}\nStatus: ${if (p.isActive) "ACTIVE ✅" else "INACTIVE ❌"}\nPrimary Phone: ${p.phone}\nSecondary Phone: ${p.phone2}\nEmail: ${p.email}\nJoining Date: ${p.joiningDate}\nPackage Expiry: ${p.expiry}",
                            "#6A1B9A"
                        )
                        addInfoCard(
                            "🔌 Fiber, ONU & Splitter Technical Info",
                            "Address: ${p.address}\n\n${p.details}",
                            "#00897B"
                        )
                    }
                }
                "PAYMENTS" -> {
                    binding.tvSubPageTitle.text = "💳 Billing & Payments"
                    val payments = repo.fetchPaymentHistory()
                    if (payments.isEmpty()) {
                        addInfoCard("No Payment History", "Pull down to refresh billing records.", "#00897B")
                    } else {
                        for (p in payments) {
                            val isCharge = p.amount.startsWith("-")
                            val accent = if (isCharge) "#D84315" else "#2E7D32"
                            val label = if (isCharge) "Bill Deducted: ৳${p.amount.removePrefix("-")}" else "Payment Received: ৳${p.amount}"
                            addInfoCard("💳 $label", "🗓 Date: ${p.datetime}\n📝 ${p.description}", accent)
                        }
                    }
                }
                "TICKETS" -> {
                    binding.tvSubPageTitle.text = "🎫 Support Tickets"
                    val tickets = repo.fetchTicketCategories()
                    for ((id, name) in tickets) {
                        addInfoCard("🎫 Category #$id: $name", "Tap to view support instructions for $name", "#E65100") {
                            AlertDialog.Builder(this@SubPageActivity)
                                .setTitle("Support: $name")
                                .setMessage("Category ID: $id\nClient ID: $clientId\n\nContact DDN Support with this Category ID for priority assistance.")
                                .setPositiveButton("OK", null)
                                .show()
                        }
                    }
                }
                "ABOUT" -> {
                    binding.tvSubPageTitle.text = "ℹ️ About DDN Portal"
                    val c1 = addInfoCard(
                        "🚀 DDN USER PORTAL (Pro Edition)",
                        "চট্টগ্রাম এর ১ নম্বর নেটওয়ার্ক DDN-এর ইউজারদের জন্য নির্মিত একটি স্মার্ট ও রিয়েল-টাইম নেটওয়ার্ক মনিটরিং এবং ক্লাউড ব্যাকআপ অ্যাপ্লিকেশন।",
                        "#4A00E0"
                    )
                    val c2 = addInfoCard(
                        "💻 Built with Visual Studio Code (VS Code)",
                        "সম্পূর্ণ প্রজেক্টের আর্কিটেকচার, Kotlin সোর্স কোড, 60fps কাস্টম গ্রাফ এবং আধুনিক Material UI ডিজাইন Visual Studio Code (VS Code)-এ ডেভেলপ ও অপ্টিমাইজ করা হয়েছে।",
                        "#0288D1"
                    )
                    val c3 = addInfoCard(
                        "🤖 Powered by Gemini AI",
                        "রিয়েল-টাইম API ইন্টিগ্রেশন, স্মার্ট ডেটা ক্যালকুলেশন লজিক এবং অ্যানিমেটেড ইন্টারফেস তৈরিতে Gemini AI-এর বুদ্ধিমত্তা ব্যবহার করা হয়েছে।",
                        "#00897B"
                    )
                    val c4 = addInfoCard(
                        "🐙 GitHub & Supabase Cloud",
                        "সোর্স কোড হোস্টিং ও অটোমেটেড APK বিল্ড পাইপলাইনের জন্য GitHub এবং আজীবন স্থায়ী সেশন ব্যাকআপের জন্য Supabase Storage (DDN Bucket) যুক্ত রয়েছে।",
                        "#E65100"
                    )
                    c1.startAnimation(AnimationUtils.loadAnimation(this@SubPageActivity, R.anim.fade_slide_up))
                    c2.startAnimation(AnimationUtils.loadAnimation(this@SubPageActivity, R.anim.fade_slide_up))
                    c3.startAnimation(AnimationUtils.loadAnimation(this@SubPageActivity, R.anim.fade_slide_up))
                    c4.startAnimation(AnimationUtils.loadAnimation(this@SubPageActivity, R.anim.fade_slide_up))
                }
            }
            binding.subSwipeRefresh.isRefreshing = false
        }
    }

    private fun addInfoCard(title: String, body: String, stripeHex: String, onClick: (() -> Unit)? = null): MaterialCardView {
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

        val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        val bar = android.view.View(this).apply {
            layoutParams = LinearLayout.LayoutParams(16, LinearLayout.LayoutParams.MATCH_PARENT)
            setBackgroundColor(Color.parseColor(stripeHex))
        }
        val col = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(32, 26, 32, 26)
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        val tvT = TextView(this).apply {
            text = title
            textSize = 15f
            setTextColor(Color.parseColor("#111827"))
            setTypeface(null, android.graphics.Typeface.BOLD)
        }
        val tvB = TextView(this).apply {
            text = body
            textSize = 13.5f
            setTextColor(Color.parseColor("#374151"))
            setPadding(0, 10, 0, 0)
            setLineSpacing(5f, 1f)
        }
        col.addView(tvT)
        col.addView(tvB)
        row.addView(bar)
        row.addView(col)
        card.addView(row)
        binding.llSubContainer.addView(card)
        return card
    }
}
