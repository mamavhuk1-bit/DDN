#!/bin/bash
set -e

echo "🚀 DDN Portal v3 (Separate Windows + Live 1s Uptime + Auto GB + Monthly Daily Breakdown) তৈরি হচ্ছে..."

mkdir -p app/src/main/java/com/akter/ddntracker
mkdir -p app/src/main/res/layout

# 1. AndroidManifest.xml (SubPageActivity যোগ করা হলো)
cat << 'INNER' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

    <application
        android:allowBackup="true"
        android:icon="@mipmap/ic_launcher"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:label="DDN"
        android:supportsRtl="true"
        android:theme="@style/Theme.MaterialComponents.DayNight.NoActionBar"
        android:usesCleartextTraffic="true">

        <activity
            android:name=".SplashActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <activity
            android:name=".LoginActivity"
            android:exported="false" />

        <activity
            android:name=".MainActivity"
            android:exported="false" />

        <activity
            android:name=".SubPageActivity"
            android:exported="false" />
    </application>
</manifest>
INNER

# 2. activity_sub_page.xml (সব বাটনের জন্য আলাদা সুন্দর উইন্ডো লেআউট)
cat << 'INNER' > app/src/main/res/layout/activity_sub_page.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/subRootLayout"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#EEF2F6"
    android:orientation="vertical">

    <!-- Top Gradient Toolbar with Back Button -->
    <LinearLayout
        android:id="@+id/subHeaderBanner"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="@drawable/bg_header_gradient"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingHorizontal="14dp"
        android:paddingVertical="16dp">

        <Button
            android:id="@+id/btnBackSub"
            style="@style/Widget.MaterialComponents.Button.TextButton"
            android:layout_width="wrap_content"
            android:layout_height="40dp"
            android:text="← Back"
            android:textAllCaps="false"
            android:textColor="#FFFFFF"
            android:textSize="15sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/tvSubPageTitle"
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="8dp"
            android:layout_weight="1"
            android:text="Details"
            android:textColor="#FFFFFF"
            android:textSize="19sp"
            android:textStyle="bold" />
    </LinearLayout>

    <androidx.swiperefreshlayout.widget.SwipeRefreshLayout
        android:id="@+id/subSwipeRefresh"
        android:layout_width="match_parent"
        android:layout_height="match_parent">

        <androidx.core.widget.NestedScrollView
            android:layout_width="match_parent"
            android:layout_height="match_parent">

            <LinearLayout
                android:id="@+id/llSubContainer"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:padding="16dp" />
        </androidx.core.widget.NestedScrollView>
    </androidx.swiperefreshlayout.widget.SwipeRefreshLayout>
</LinearLayout>
INNER

# 3. activity_main.xml (মাসের কার্ড ক্লিকেবল + লাইভ ক্লক/আপটাইম)
cat << 'INNER' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<androidx.swiperefreshlayout.widget.SwipeRefreshLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/swipeRefresh"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#EEF2F6">

    <androidx.core.widget.NestedScrollView
        android:id="@+id/nestedScroll"
        android:layout_width="match_parent"
        android:layout_height="match_parent">

        <LinearLayout
            android:id="@+id/mainRootLayout"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:paddingBottom="32dp">

            <!-- Top Dynamic Theme Banner: DDN USER PORTAL -->
            <LinearLayout
                android:id="@+id/headerBanner"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:background="@drawable/bg_header_gradient"
                android:orientation="vertical"
                android:padding="18dp">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <com.google.android.material.card.MaterialCardView
                        android:layout_width="46dp"
                        android:layout_height="46dp"
                        app:cardCornerRadius="23dp"
                        app:cardElevation="4dp">
                        <ImageView
                            android:layout_width="match_parent"
                            android:layout_height="match_parent"
                            android:scaleType="centerCrop"
                            android:src="@drawable/app_logo" />
                    </com.google.android.material.card.MaterialCardView>

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="12dp"
                        android:layout_weight="1"
                        android:orientation="vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="DDN USER PORTAL"
                            android:textColor="#FFFFFF"
                            android:textSize="19sp"
                            android:textStyle="bold"
                            android:letterSpacing="0.04" />

                        <TextView
                            android:id="@+id/tvHeaderUser"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="Loading profile..."
                            android:textColor="#F3E5F5"
                            android:textSize="12sp" />
                    </LinearLayout>

                    <Button
                        android:id="@+id/btnThemes"
                        style="@style/Widget.MaterialComponents.Button.OutlinedButton"
                        android:layout_width="wrap_content"
                        android:layout_height="38dp"
                        android:layout_marginEnd="4dp"
                        android:text="🎨 Theme"
                        android:textAllCaps="false"
                        android:textColor="#FFFFFF"
                        android:textSize="12sp"
                        app:cornerRadius="12dp"
                        app:strokeColor="#FFFFFF" />

                    <Button
                        android:id="@+id/btnLogout"
                        style="@style/Widget.MaterialComponents.Button.TextButton"
                        android:layout_width="wrap_content"
                        android:layout_height="38dp"
                        android:padding="4dp"
                        android:text="Logout"
                        android:textColor="#FFCDD2"
                        android:textSize="12sp" />
                </LinearLayout>

                <!-- Gmail Cloud Connect Strip inside Dashboard -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="12dp"
                    android:background="#26FFFFFF"
                    android:gravity="center_vertical"
                    android:orientation="horizontal"
                    android:paddingHorizontal="12dp"
                    android:paddingVertical="8dp">

                    <TextView
                        android:id="@+id/tvGmailStatusBanner"
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_weight="1"
                        android:ellipsize="end"
                        android:maxLines="1"
                        android:text="☁️ Cloud Backup: Not Connected"
                        android:textColor="#FFE082"
                        android:textSize="12.5sp"
                        android:textStyle="bold" />

                    <Button
                        android:id="@+id/btnConnectGmailDash"
                        android:layout_width="wrap_content"
                        android:layout_height="34dp"
                        android:backgroundTint="#FFFFFF"
                        android:paddingHorizontal="12dp"
                        android:paddingVertical="0dp"
                        android:text="Connect Gmail"
                        android:textAllCaps="false"
                        android:textColor="#4A00E0"
                        android:textSize="11.5sp"
                        android:textStyle="bold"
                        app:cornerRadius="10dp" />
                </LinearLayout>

                <!-- Status, Expiry & Live Clock Row -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:background="#1F000000"
                    android:orientation="horizontal"
                    android:padding="12dp"
                    android:weightSum="3">

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_weight="1"
                        android:orientation="vertical">
                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="STATUS"
                            android:textColor="#E1BEE7"
                            android:textSize="10sp" />
                        <TextView
                            android:id="@+id/tvAccountStatus"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="ACTIVE"
                            android:textColor="#A5D6A7"
                            android:textSize="13.5sp"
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
                            android:text="EXPIRES ON"
                            android:textColor="#E1BEE7"
                            android:textSize="10sp" />
                        <TextView
                            android:id="@+id/tvExpiryDate"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="--"
                            android:textColor="#FFFFFF"
                            android:textSize="13.5sp"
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
                            android:text="LIVE TIME"
                            android:textColor="#E1BEE7"
                            android:textSize="10sp" />
                        <TextView
                            android:id="@+id/tvLiveClock"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="--:--:--"
                            android:textColor="#80DEEA"
                            android:textSize="13.5sp"
                            android:textStyle="bold" />
                    </LinearLayout>
                </LinearLayout>
            </LinearLayout>

            <!-- 5 Feature Buttons (Opens New Separate Windows) -->
            <HorizontalScrollView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:paddingHorizontal="12dp"
                android:scrollbars="none">

                <LinearLayout
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:orientation="horizontal">

                    <Button
                        android:id="@+id/btnOpenSessions"
                        android:layout_width="wrap_content"
                        android:layout_height="44dp"
                        android:layout_marginEnd="6dp"
                        android:backgroundTint="#0288D1"
                        android:text="📊 All Sessions"
                        android:textAllCaps="false"
                        android:textColor="#FFFFFF"
                        android:textSize="12sp"
                        app:cornerRadius="12dp" />

                    <Button
                        android:id="@+id/btnOpenProfile"
                        android:layout_width="wrap_content"
                        android:layout_height="44dp"
                        android:layout_marginEnd="6dp"
                        android:backgroundTint="#6A1B9A"
                        android:text="👤 Profile"
                        android:textAllCaps="false"
                        android:textColor="#FFFFFF"
                        android:textSize="12sp"
                        app:cornerRadius="12dp" />

                    <Button
                        android:id="@+id/btnOpenPayments"
                        android:layout_width="wrap_content"
                        android:layout_height="44dp"
                        android:layout_marginEnd="6dp"
                        android:backgroundTint="#00897B"
                        android:text="💳 Payments"
                        android:textAllCaps="false"
                        android:textColor="#FFFFFF"
                        android:textSize="12sp"
                        app:cornerRadius="12dp" />

                    <Button
                        android:id="@+id/btnOpenTickets"
                        android:layout_width="wrap_content"
                        android:layout_height="44dp"
                        android:layout_marginEnd="6dp"
                        android:backgroundTint="#E65100"
                        android:text="🎫 Tickets"
                        android:textAllCaps="false"
                        android:textColor="#FFFFFF"
                        android:textSize="12sp"
                        app:cornerRadius="12dp" />

                    <Button
                        android:id="@+id/btnOpenAbout"
                        android:layout_width="wrap_content"
                        android:layout_height="44dp"
                        android:backgroundTint="#37474F"
                        android:text="ℹ️ About"
                        android:textAllCaps="false"
                        android:textColor="#FFFFFF"
                        android:textSize="12sp"
                        app:cornerRadius="12dp" />
                </LinearLayout>
            </HorizontalScrollView>

            <!-- 60fps Live Router & Real-Time Speed Graph Card -->
            <LinearLayout
                android:id="@+id/cardLiveGraph"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginHorizontal="14dp"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card_blue"
                android:orientation="vertical"
                android:padding="16dp">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">
                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_weight="1"
                        android:text="⚡ LIVE SPEED METER (60FPS)"
                        android:textColor="#E0F7FA"
                        android:textSize="12.5sp"
                        android:textStyle="bold" />
                    <TextView
                        android:id="@+id/tvTorchSpeed"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="↓ 0.0 KB/s   ↑ 0.0 KB/s"
                        android:textColor="#FFFFFF"
                        android:textSize="14sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <com.akter.ddntracker.SpeedGraphView
                    android:id="@+id/speedGraphView"
                    android:layout_width="match_parent"
                    android:layout_height="95dp"
                    android:layout_marginTop="10dp" />

                <TextView
                    android:id="@+id/tvLiveSessionDetails"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:lineSpacingExtra="4dp"
                    android:text="Fetching live PPPoE session..."
                    android:textColor="#FFFFFF"
                    android:textSize="13.5sp" />
            </LinearLayout>

            <!-- Daily & Monthly Usage Cards (Monthly card is clickable for Daily Breakdown) -->
            <LinearLayout
                android:id="@+id/rowUsageCards"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginHorizontal="14dp"
                android:layout_marginTop="12dp"
                android:orientation="horizontal"
                android:weightSum="2">

                <LinearLayout
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginEnd="6dp"
                    android:layout_weight="1"
                    android:background="@drawable/bg_card_emerald"
                    android:orientation="vertical"
                    android:padding="15dp">

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="TODAY'S USAGE"
                        android:textColor="#E8F5E9"
                        android:textSize="11.5sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvDailyTotal"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="5dp"
                        android:text="0.00 MB"
                        android:textColor="#FFFFFF"
                        android:textSize="21sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvDailyBreakdown"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="4dp"
                        android:text="↓ 0 MB  ↑ 0 MB"
                        android:textColor="#C8E6C9"
                        android:textSize="11.5sp" />
                </LinearLayout>

                <LinearLayout
                    android:id="@+id/cardMonthlyClickable"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="6dp"
                    android:layout_weight="1"
                    android:background="@drawable/bg_card_sunset"
                    android:clickable="true"
                    android:focusable="true"
                    android:orientation="vertical"
                    android:padding="15dp">

                    <TextView
                        android:id="@+id/tvMonthlyLabel"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="MONTH (Tap for Daily) ↗"
                        android:textColor="#FFF3E0"
                        android:textSize="11sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvMonthlyTotal"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="5dp"
                        android:text="0.00 MB"
                        android:textColor="#FFFFFF"
                        android:textSize="21sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvMonthlyBreakdown"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="4dp"
                        android:text="↓ 0 MB  ↑ 0 MB (0)"
                        android:textColor="#FFE0B2"
                        android:textSize="11.5sp" />
                </LinearLayout>
            </LinearLayout>

            <!-- Dashboard Clean Session History Section (Always shows Sessions only) -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginHorizontal="16dp"
                android:layout_marginTop="16dp"
                android:layout_marginBottom="8dp"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <TextView
                    android:id="@+id/tvSectionHeading"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="Recent Cloud Sessions"
                    android:textColor="#1F2937"
                    android:textSize="15.5sp"
                    android:textStyle="bold" />

                <Button
                    android:id="@+id/btnBackupNow"
                    style="@style/Widget.MaterialComponents.Button.OutlinedButton"
                    android:layout_width="wrap_content"
                    android:layout_height="36dp"
                    android:text="☁️ Backup Now"
                    android:textAllCaps="false"
                    android:textColor="#6A1B9A"
                    android:textSize="11.5sp"
                    app:cornerRadius="10dp"
                    app:strokeColor="#6A1B9A" />
            </LinearLayout>

            <!-- Dashboard Sessions Container -->
            <LinearLayout
                android:id="@+id/llDashboardSessions"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginHorizontal="14dp"
                android:orientation="vertical" />

        </LinearLayout>
    </androidx.core.widget.NestedScrollView>
</androidx.swiperefreshlayout.widget.SwipeRefreshLayout>
INNER

# 4. DataFormatter.kt (1024 MB পার হলেই অটোমেটিক GB দেখাবে + Live Uptime Ticker)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/DataFormatter.kt
package com.akter.ddntracker

import java.util.Locale

object DataFormatter {
    fun formatMbSmart(mb: Double): String {
        return if (mb >= 1024.0) {
            String.format(Locale.US, "%.2f GB", mb / 1024.0)
        } else {
            String.format(Locale.US, "%.2f MB", mb)
        }
    }

    fun parseUptimeToSeconds(uptime: String): Long {
        var total = 0L
        val dMatch = Regex("(\\d+)d").find(uptime)
        val hMatch = Regex("(\\d+)h").find(uptime)
        val mMatch = Regex("(\\d+)m").find(uptime)
        val sMatch = Regex("(\\d+)s").find(uptime)
        if (dMatch != null) total += dMatch.groupValues[1].toLong() * 86400
        if (hMatch != null) total += hMatch.groupValues[1].toLong() * 3600
        if (mMatch != null) total += mMatch.groupValues[1].toLong() * 60
        if (sMatch != null) total += sMatch.groupValues[1].toLong()
        return total
    }

    fun formatSecondsToUptime(totalSec: Long): String {
        val d = totalSec / 86400
        val h = (totalSec % 86400) / 3600
        val m = (totalSec % 3600) / 60
        val s = totalSec % 60
        return buildString {
            if (d > 0) append("${d}d ")
            if (h > 0 || d > 0) append("${h}h ")
            append("${m}m ${s}s")
        }
    }
}
INNER

# 5. SubPageActivity.kt (Separate Window for Sessions, Profile, Payments, Tickets, About & Monthly Daily Breakdown)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/SubPageActivity.kt
package com.akter.ddntracker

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
import com.akter.ddntracker.databinding.ActivitySubPageBinding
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
INNER

# 6. MainActivity.kt (Separate Windows + Live 1s Clock & Uptime Ticker + Auto GB >= 1024MB + Clickable Month Card)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/MainActivity.kt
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
INNER

rm -f upgrade_v2_pro.sh
git add .
git commit -m "Add separate windows, live 1s uptime/clock, auto GB >= 1024MB, and monthly daily breakdown"
git push
echo "🎉 সফলভাবে পুশ হয়েছে! GitHub Actions থেকে নতুন APK ডাউনলোড করে ইনস্টল করো।"
