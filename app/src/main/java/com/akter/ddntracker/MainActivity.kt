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
