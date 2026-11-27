#!/bin/bash
set -e

echo "🔧 সব ফাইল সিঙ্ক করে নতুন কালারফুল DDN USER PORTAL তৈরি হচ্ছে..."

mkdir -p app/src/main/java/com/akter/ddntracker
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/mipmap-xxxhdpi
mkdir -p .github/workflows

# লোগো এবং ওয়েলকাম স্ক্রিন কপি
if [ -f "image.png" ]; then
    cp "image.png" app/src/main/res/drawable/app_logo.png
    cp "image.png" app/src/main/res/mipmap-xxxhdpi/ic_launcher.png
    cp "image.png" app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png
fi

if [ -f "open/open.png" ]; then
    cp "open/open.png" app/src/main/res/drawable/welcome_screen.png
fi

# 1. AndroidManifest.xml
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
    </application>
</manifest>
INNER

# 2. Drawable Gradients
cat << 'INNER' > app/src/main/res/drawable/bg_header_gradient.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="135"
        android:startColor="#4A00E0"
        android:centerColor="#7B1FA2"
        android:endColor="#C2185B"
        android:type="linear" />
    <corners
        android:bottomLeftRadius="28dp"
        android:bottomRightRadius="28dp" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_login_gradient.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="135"
        android:startColor="#1A237E"
        android:centerColor="#6A1B9A"
        android:endColor="#AD1457"
        android:type="linear" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_card_blue.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="45"
        android:startColor="#0288D1"
        android:endColor="#00ACC1" />
    <corners android:radius="18dp" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_card_emerald.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="45"
        android:startColor="#00796B"
        android:endColor="#43A047" />
    <corners android:radius="18dp" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_card_sunset.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="45"
        android:startColor="#E65100"
        android:endColor="#F57C00" />
    <corners android:radius="18dp" />
</shape>
INNER

# 3. activity_splash.xml
cat << 'INNER' > app/src/main/res/layout/activity_splash.xml
<?xml version="1.0" encoding="utf-8"?>
<RelativeLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#12002F">

    <ImageView
        android:id="@+id/ivWelcomeScreen"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:scaleType="centerCrop"
        android:src="@drawable/welcome_screen" />

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_alignParentBottom="true"
        android:background="#88000000"
        android:gravity="center"
        android:orientation="vertical"
        android:padding="24dp">

        <ProgressBar
            android:layout_width="36dp"
            android:layout_height="36dp"
            android:indeterminateTint="#FFFFFF" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="8dp"
            android:text="DDN USER PORTAL"
            android:textColor="#FFFFFF"
            android:textSize="18sp"
            android:textStyle="bold"
            android:letterSpacing="0.1" />
    </LinearLayout>
</RelativeLayout>
INNER

# 4. activity_login.xml
cat << 'INNER' > app/src/main/res/layout/activity_login.xml
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/bg_login_gradient"
    android:fillViewport="true">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:gravity="center"
        android:orientation="vertical"
        android:padding="24dp">

        <com.google.android.material.card.MaterialCardView
            android:layout_width="96dp"
            android:layout_height="96dp"
            app:cardCornerRadius="48dp"
            app:cardElevation="8dp">

            <ImageView
                android:layout_width="match_parent"
                android:layout_height="match_parent"
                android:scaleType="centerCrop"
                android:src="@drawable/app_logo" />
        </com.google.android.material.card.MaterialCardView>

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="16dp"
            android:text="DDN USER PORTAL"
            android:textColor="#FFFFFF"
            android:textSize="24sp"
            android:textStyle="bold"
            android:letterSpacing="0.06" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="4dp"
            android:text="Sign in to access live usage &amp; cloud backup"
            android:textColor="#E1BEE7"
            android:textSize="13sp" />

        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="24dp"
            app:cardCornerRadius="24dp"
            app:cardElevation="10dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:padding="24dp">

                <com.google.android.material.textfield.TextInputLayout
                    style="@style/Widget.MaterialComponents.TextInputLayout.OutlinedBox"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:hint="DDN Client ID (e.g. DAG27393)">

                    <com.google.android.material.textfield.TextInputEditText
                        android:id="@+id/etLoginClientId"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:inputType="text"
                        android:text="DAG27393" />
                </com.google.android.material.textfield.TextInputLayout>

                <com.google.android.material.textfield.TextInputLayout
                    style="@style/Widget.MaterialComponents.TextInputLayout.OutlinedBox"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="14dp"
                    android:hint="Password"
                    app:endIconMode="password_toggle">

                    <com.google.android.material.textfield.TextInputEditText
                        android:id="@+id/etLoginPassword"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:inputType="textPassword" />
                </com.google.android.material.textfield.TextInputLayout>

                <Button
                    android:id="@+id/btnSelectBackupGmail"
                    style="@style/Widget.MaterialComponents.Button.OutlinedButton"
                    android:layout_width="match_parent"
                    android:layout_height="52dp"
                    android:layout_marginTop="16dp"
                    android:text="Select Gmail for Cloud Backup"
                    android:textAllCaps="false"
                    android:textColor="#6A1B9A"
                    app:cornerRadius="14dp"
                    app:strokeColor="#6A1B9A" />

                <Button
                    android:id="@+id/btnLoginSubmit"
                    android:layout_width="match_parent"
                    android:layout_height="56dp"
                    android:layout_marginTop="16dp"
                    android:backgroundTint="#6A1B9A"
                    android:text="LOGIN TO PORTAL"
                    android:textColor="#FFFFFF"
                    android:textSize="16sp"
                    android:textStyle="bold"
                    app:cornerRadius="14dp" />

            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>
    </LinearLayout>
</ScrollView>
INNER

# 5. activity_main.xml
cat << 'INNER' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<androidx.swiperefreshlayout.widget.SwipeRefreshLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/swipeRefresh"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#EEF2F6">

    <androidx.core.widget.NestedScrollView
        android:layout_width="match_parent"
        android:layout_height="match_parent">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:paddingBottom="28dp">

            <!-- Top Gradient Banner: DDN USER PORTAL -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:background="@drawable/bg_header_gradient"
                android:orientation="vertical"
                android:padding="20dp">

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
                            android:textSize="20sp"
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
                        android:id="@+id/btnLogout"
                        style="@style/Widget.MaterialComponents.Button.TextButton"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Logout"
                        android:textColor="#FFCDD2"
                        android:textSize="12sp" />
                </LinearLayout>

                <!-- Profile & Package Summary Box -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="16dp"
                    android:background="#26FFFFFF"
                    android:orientation="horizontal"
                    android:padding="14dp"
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
                            android:textSize="11sp" />
                        <TextView
                            android:id="@+id/tvAccountStatus"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="ACTIVE"
                            android:textColor="#A5D6A7"
                            android:textSize="15sp"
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
                            android:textSize="11sp" />
                        <TextView
                            android:id="@+id/tvExpiryDate"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="--"
                            android:textColor="#FFFFFF"
                            android:textSize="14sp"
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
                            android:text="BACKUP GMAIL"
                            android:textColor="#E1BEE7"
                            android:textSize="11sp" />
                        <TextView
                            android:id="@+id/tvCloudBadge"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:ellipsize="end"
                            android:maxLines="1"
                            android:text="Synced"
                            android:textColor="#FFE082"
                            android:textSize="13sp"
                            android:textStyle="bold" />
                    </LinearLayout>
                </LinearLayout>
            </LinearLayout>

            <!-- Feature Action Buttons Grid -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginHorizontal="14dp"
                android:layout_marginTop="14dp"
                android:orientation="horizontal"
                android:weightSum="4">

                <Button
                    android:id="@+id/btnTabDashboard"
                    android:layout_width="0dp"
                    android:layout_height="46dp"
                    android:layout_marginEnd="4dp"
                    android:layout_weight="1"
                    android:backgroundTint="#6A1B9A"
                    android:padding="0dp"
                    android:text="Dashboard"
                    android:textAllCaps="false"
                    android:textColor="#FFFFFF"
                    android:textSize="12sp"
                    app:cornerRadius="12dp" />

                <Button
                    android:id="@+id/btnTabSessions"
                    android:layout_width="0dp"
                    android:layout_height="46dp"
                    android:layout_marginHorizontal="4dp"
                    android:layout_weight="1"
                    android:backgroundTint="#0288D1"
                    android:padding="0dp"
                    android:text="Sessions"
                    android:textAllCaps="false"
                    android:textColor="#FFFFFF"
                    android:textSize="12sp"
                    app:cornerRadius="12dp" />

                <Button
                    android:id="@+id/btnTabPayments"
                    android:layout_width="0dp"
                    android:layout_height="46dp"
                    android:layout_marginHorizontal="4dp"
                    android:layout_weight="1"
                    android:backgroundTint="#00897B"
                    android:padding="0dp"
                    android:text="Payments"
                    android:textAllCaps="false"
                    android:textColor="#FFFFFF"
                    android:textSize="12sp"
                    app:cornerRadius="12dp" />

                <Button
                    android:id="@+id/btnTabTickets"
                    android:layout_width="0dp"
                    android:layout_height="46dp"
                    android:layout_marginStart="4dp"
                    android:layout_weight="1"
                    android:backgroundTint="#E65100"
                    android:padding="0dp"
                    android:text="Ticket/Info"
                    android:textAllCaps="false"
                    android:textColor="#FFFFFF"
                    android:textSize="12sp"
                    app:cornerRadius="12dp" />
            </LinearLayout>

            <!-- Live Router & Real-Time Speed Card -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginHorizontal="14dp"
                android:layout_marginTop="14dp"
                android:background="@drawable/bg_card_blue"
                android:orientation="vertical"
                android:padding="18dp">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="horizontal">
                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_weight="1"
                        android:text="LIVE ROUTER &amp; TORCH SPEED"
                        android:textColor="#E0F7FA"
                        android:textSize="13sp"
                        android:textStyle="bold" />
                    <TextView
                        android:id="@+id/tvTorchSpeed"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="↓ 0 KB/s  ↑ 0 KB/s"
                        android:textColor="#FFFFFF"
                        android:textSize="13sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <TextView
                    android:id="@+id/tvLiveSessionDetails"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:lineSpacingExtra="4dp"
                    android:text="Fetching live PPPoE session..."
                    android:textColor="#FFFFFF"
                    android:textSize="14sp" />
            </LinearLayout>

            <!-- Daily & Monthly Usage Cards -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginHorizontal="14dp"
                android:layout_marginTop="14dp"
                android:orientation="horizontal"
                android:weightSum="2">

                <LinearLayout
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginEnd="6dp"
                    android:layout_weight="1"
                    android:background="@drawable/bg_card_emerald"
                    android:orientation="vertical"
                    android:padding="16dp">

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="TODAY'S USAGE"
                        android:textColor="#E8F5E9"
                        android:textSize="12sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvDailyTotal"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="6dp"
                        android:text="0.00 GB"
                        android:textColor="#FFFFFF"
                        android:textSize="22sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvDailyBreakdown"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="4dp"
                        android:text="↓ 0 MB  ↑ 0 MB"
                        android:textColor="#C8E6C9"
                        android:textSize="12sp" />
                </LinearLayout>

                <LinearLayout
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="6dp"
                    android:layout_weight="1"
                    android:background="@drawable/bg_card_sunset"
                    android:orientation="vertical"
                    android:padding="16dp">

                    <TextView
                        android:id="@+id/tvMonthlyLabel"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="MONTHLY USAGE"
                        android:textColor="#FFF3E0"
                        android:textSize="12sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvMonthlyTotal"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="6dp"
                        android:text="0.00 GB"
                        android:textColor="#FFFFFF"
                        android:textSize="22sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvMonthlyBreakdown"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="4dp"
                        android:text="↓ 0 GB  ↑ 0 GB (0)"
                        android:textColor="#FFE0B2"
                        android:textSize="12sp" />
                </LinearLayout>
            </LinearLayout>

            <!-- Dynamic Content Section Title -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginHorizontal="16dp"
                android:layout_marginTop="18dp"
                android:layout_marginBottom="8dp"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <TextView
                    android:id="@+id/tvSectionHeading"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="Cloud Session History"
                    android:textColor="#1F2937"
                    android:textSize="16sp"
                    android:textStyle="bold" />

                <Button
                    android:id="@+id/btnBackupNow"
                    style="@style/Widget.MaterialComponents.Button.OutlinedButton"
                    android:layout_width="wrap_content"
                    android:layout_height="38dp"
                    android:text="Backup All Now"
                    android:textAllCaps="false"
                    android:textColor="#6A1B9A"
                    android:textSize="12sp"
                    app:cornerRadius="10dp"
                    app:strokeColor="#6A1B9A" />
            </LinearLayout>

            <!-- Dynamic List Container -->
            <LinearLayout
                android:id="@+id/llDynamicContainer"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginHorizontal="14dp"
                android:orientation="vertical" />

        </LinearLayout>
    </androidx.core.widget.NestedScrollView>
</androidx.swiperefreshlayout.widget.SwipeRefreshLayout>
INNER

# 6. SplashActivity.kt
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/SplashActivity.kt
package com.akter.ddntracker

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.appcompat.app.AppCompatActivity

class SplashActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_splash)

        Handler(Looper.getMainLooper()).postDelayed({
            val prefs = getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE)
            val isLoggedIn = prefs.getBoolean("IS_LOGGED_IN", false)
            val nextIntent = if (isLoggedIn) {
                Intent(this, MainActivity::class.java)
            } else {
                Intent(this, LoginActivity::class.java)
            }
            startActivity(nextIntent)
            finish()
        }, 1800)
    }
}
INNER

# 7. LoginActivity.kt
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/LoginActivity.kt
package com.akter.ddntracker

import android.accounts.AccountManager
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.akter.ddntracker.databinding.ActivityLoginBinding
import kotlinx.coroutines.launch

class LoginActivity : AppCompatActivity() {

    private lateinit var binding: ActivityLoginBinding
    private val prefs by lazy { getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE) }
    private var selectedEmail: String = ""

    private val accountPickerLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        if (result.resultCode == Activity.RESULT_OK) {
            val email = result.data?.getStringExtra(AccountManager.KEY_ACCOUNT_NAME)
            if (!email.isNullOrBlank()) {
                selectedEmail = email
                binding.btnSelectBackupGmail.text = "Backup Gmail: $email"
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityLoginBinding.inflate(layoutInflater)
        setContentView(binding.root)

        selectedEmail = prefs.getString("USER_EMAIL", "") ?: ""
        if (selectedEmail.isNotBlank()) {
            binding.btnSelectBackupGmail.text = "Backup Gmail: $selectedEmail"
        }

        binding.btnSelectBackupGmail.setOnClickListener {
            val intent = AccountManager.newChooseAccountIntent(
                null, null, arrayOf("com.google"), null, null, null, null
            )
            accountPickerLauncher.launch(intent)
        }

        binding.btnLoginSubmit.setOnClickListener {
            val clientId = binding.etLoginClientId.text.toString().trim()
            val password = binding.etLoginPassword.text.toString().trim()

            if (clientId.isBlank() || password.isBlank()) {
                Toast.makeText(this, "Enter DDN Client ID & Password", Toast.LENGTH_SHORT).show()
                return@setOnClickListener
            }
            if (selectedEmail.isBlank()) {
                Toast.makeText(this, "Please select a Gmail for Cloud Backup", Toast.LENGTH_SHORT).show()
                return@setOnClickListener
            }

            binding.btnLoginSubmit.isEnabled = false
            binding.btnLoginSubmit.text = "VERIFYING..."

            val repo = DdnRepository(clientId, password, selectedEmail)
            lifecycleScope.launch {
                val profile = repo.fetchProfile()
                if (profile != null) {
                    prefs.edit()
                        .putBoolean("IS_LOGGED_IN", true)
                        .putString("CLIENT_ID", clientId)
                        .putString("CLIENT_PASS", password)
                        .putString("USER_EMAIL", selectedEmail)
                        .apply()

                    Toast.makeText(this@LoginActivity, "Welcome, ${profile.fullName}!", Toast.LENGTH_SHORT).show()
                    startActivity(Intent(this@LoginActivity, MainActivity::class.java))
                    finish()
                } else {
                    binding.btnLoginSubmit.isEnabled = true
                    binding.btnLoginSubmit.text = "LOGIN TO PORTAL"
                    Toast.makeText(this@LoginActivity, "Invalid Client ID/Password or Network Error", Toast.LENGTH_LONG).show()
                }
            }
        }
    }
}
INNER

# 8. DdnRepository.kt (Supabase DDN Storage Bucket)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/DdnRepository.kt
package com.akter.ddntracker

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

data class ClientProfile(
    val fullName: String,
    val clientId: String,
    val phone: String,
    val address: String,
    val details: String,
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
    @SerializedName("updated_at") val updatedAt: String? = null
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
                address = c.get("present_address")?.asString ?: "",
                details = c.get("details")?.asString ?: "",
                expiry = c.get("service_end_datetime")?.asString ?: "--",
                isActive = (c.get("service_status")?.asInt ?: 0) == 1
            )
        } catch (e: Exception) {
            null
        }
    }

    suspend fun fetchTorchSpeed(): Pair<String, String>? = withContext(Dispatchers.IO) {
        try {
            val url = "$ddnBaseUrl?client_id=$clientId&client_password=$clientPassword&action=torch"
            val res = client.newCall(Request.Builder().url(url).build()).execute()
            val body = res.body?.string() ?: return@withContext null
            val torch = JsonParser.parseString(body).asJsonObject
                .getAsJsonObject("client")
                ?.getAsJsonObject("original")
                ?.getAsJsonObject("torch_data") ?: return@withContext null
            val down = torch.get("total_tx_size")?.asString ?: "0 KB"
            val up = torch.get("total_rx_size")?.asString ?: "0 KB"
            Pair(down, up)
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
                updatedAt = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(now)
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
            val res = client.newCall(req).execute()
            res.isSuccessful
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    suspend fun backupSessionToSupabase(record: SessionRecord): Boolean = withContext(Dispatchers.IO) {
        try {
            val existing = fetchCloudSessions().toMutableList()
            val idx = existing.indexOfFirst { it.sessionId == record.sessionId }
            if (idx >= 0) {
                existing[idx] = record
            } else {
                existing.add(0, record)
            }
            val filePath = "${safeEmailFolder()}/sessions_backup.json"
            uploadJsonToBucket(filePath, gson.toJson(existing))
        } catch (e: Exception) {
            false
        }
    }

    suspend fun backupPaymentsToSupabase(payments: List<PaymentRecord>): Boolean = withContext(Dispatchers.IO) {
        try {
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
INNER

# 9. SessionSyncWorker.kt (3 arguments matching DdnRepository)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/SessionSyncWorker.kt
package com.akter.ddntracker

import android.content.Context
import androidx.work.*
import java.util.concurrent.TimeUnit

class SessionSyncWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        val prefs = applicationContext.getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE)
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val email = prefs.getString("USER_EMAIL", "") ?: ""

        if (clientId.isBlank() || email.isBlank()) return Result.retry()

        val repo = DdnRepository(clientId, password, email)
        val live = repo.fetchLiveSession() ?: return Result.retry()
        val ok = repo.backupSessionToSupabase(live)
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
                "DDN_SUPA_AUTO_BACKUP",
                ExistingPeriodicWorkPolicy.KEEP,
                req
            )
        }
    }
}
INNER

# 10. MainActivity.kt (3 arguments matching DdnRepository)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/MainActivity.kt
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
INNER

rm -f upgrade_ddn_portal.sh switch_to_ddn_bucket.sh
git add .
git commit -m "Fix constructor mismatch and deploy full colorful DDN USER PORTAL with DDN bucket backup"
git push
echo "🎉 সব ফাইল ঠিক হয়ে GitHub-এ পুশ হয়েছে! এখন Actions ট্যাবে গিয়ে সবুজ বিল্ড থেকে APK ডাউনলোড করো।"
