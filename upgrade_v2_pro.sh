#!/bin/bash
set -e

echo "✨ DDN USER PORTAL Pro (60fps + 10 Themes + Live Graph + HTML Splash) তৈরি হচ্ছে..."

mkdir -p app/src/main/java/com/akter/ddntracker
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/anim
mkdir -p app/src/main/assets

# লোগো কপি নিশ্চিত করা
if [ -f "image.png" ]; then
    cp "image.png" app/src/main/res/drawable/app_logo.png
    cp "image.png" app/src/main/assets/logo.png
fi

# 1. Smooth 60fps Animations (res/anim)
cat << 'INNER' > app/src/main/res/anim/fade_slide_up.xml
<?xml version="1.0" encoding="utf-8"?>
<set xmlns:android="http://schemas.android.com/apk/res/android"
    android:interpolator="@android:anim/decelerate_interpolator">
    <translate
        android:fromYDelta="40dp"
        android:toYDelta="0dp"
        android:duration="450" />
    <alpha
        android:fromAlpha="0.0"
        android:toAlpha="1.0"
        android:duration="450" />
</set>
INNER

cat << 'INNER' > app/src/main/res/anim/pulse_scale.xml
<?xml version="1.0" encoding="utf-8"?>
<scale xmlns:android="http://schemas.android.com/apk/res/android"
    android:fromXScale="0.96"
    android:toXScale="1.02"
    android:fromYScale="0.96"
    android:toYScale="1.02"
    android:pivotX="50%"
    android:pivotY="50%"
    android:duration="900"
    android:repeatMode="reverse"
    android:repeatCount="infinite" />
INNER

# 2. High-Resolution HTML Welcome Screen (assets/welcome.html)
cat << 'INNER' > app/src/main/assets/welcome.html
<!DOCTYPE html>
<html lang="bn">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=no">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Segoe UI', Roboto, sans-serif; }
  body {
    height: 100vh;
    width: 100vw;
    overflow: hidden;
    background: linear-gradient(145deg, #E3F2FD 0%, #EDE7F6 50%, #F3E5F5 100%);
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
    padding: 28px;
    position: relative;
  }
  .circle1 {
    position: absolute; top: -60px; right: -60px;
    width: 240px; height: 240px; border-radius: 50%;
    background: radial-gradient(circle, rgba(106,27,154,0.18), transparent 70%);
    animation: float 4s ease-in-out infinite;
  }
  .circle2 {
    position: absolute; bottom: -80px; left: -60px;
    width: 280px; height: 280px; border-radius: 50%;
    background: radial-gradient(circle, rgba(2,136,209,0.18), transparent 70%);
    animation: float 5s ease-in-out infinite reverse;
  }
  @keyframes float {
    0%, 100% { transform: translateY(0px); }
    50% { transform: translateY(-18px); }
  }
  .logo-box {
    width: 96px; height: 96px; border-radius: 26px;
    background: #fff; box-shadow: 0 12px 30px rgba(74, 20, 140, 0.18);
    display: flex; align-items: center; justify-content: center;
    margin-bottom: 24px; overflow: hidden;
    animation: popIn 0.7s cubic-bezier(0.22, 1, 0.36, 1);
  }
  .logo-box img { width: 100%; height: 100%; object-fit: cover; }
  .badge {
    background: #FFFFFF;
    color: #4A148C;
    padding: 8px 18px;
    border-radius: 50px;
    font-size: 14px;
    font-weight: 700;
    box-shadow: 0 4px 15px rgba(0,0,0,0.06);
    margin-bottom: 20px;
    animation: slideUp 0.8s ease forwards;
  }
  .slogan {
    text-align: center;
    color: #1A237E;
    font-size: 38px;
    font-weight: 900;
    line-height: 1.25;
    letter-spacing: -0.5px;
    animation: slideUp 0.95s ease forwards;
  }
  .slogan span {
    background: linear-gradient(90deg, #6A1B9A, #0288D1);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    border-bottom: 4px solid #FFB300;
    padding-bottom: 2px;
  }
  .pill-btn {
    margin-top: 28px;
    background: linear-gradient(90deg, #7B1FA2, #512DA8);
    color: #fff;
    padding: 12px 28px;
    border-radius: 50px;
    font-size: 16px;
    font-weight: 700;
    box-shadow: 0 10px 25px rgba(123, 31, 162, 0.35);
    animation: pulse 1.6s infinite;
  }
  .loader-wrap {
    position: absolute; bottom: 42px; width: 65%;
    height: 5px; background: rgba(106,27,154,0.15);
    border-radius: 10px; overflow: hidden;
  }
  .loader-bar {
    height: 100%; width: 40%;
    background: linear-gradient(90deg, #6A1B9A, #00ACC1);
    border-radius: 10px;
    animation: loading 1.4s ease-in-out infinite;
  }
  @keyframes popIn { from { transform: scale(0.6); opacity: 0; } to { transform: scale(1); opacity: 1; } }
  @keyframes slideUp { from { transform: translateY(25px); opacity: 0; } to { transform: translateY(0); opacity: 1; } }
  @keyframes pulse { 0%, 100% { transform: scale(1); } 50% { transform: scale(1.04); } }
  @keyframes loading { 0% { transform: translateX(-100%); } 100% { transform: translateX(280%); } }
</style>
</head>
<body>
  <div class="circle1"></div>
  <div class="circle2"></div>
  <div class="logo-box"><img src="logo.png" alt="DDN"></div>
  <div class="badge">চট্টগ্রাম এর ১ নম্বর নেটওয়ার্ক</div>
  <div class="slogan">বাধাহীন<br>গতির <span>সেরা</span><br>অভিজ্ঞতা</div>
  <div class="pill-btn">DDN USER PORTAL</div>
  <div class="loader-wrap"><div class="loader-bar"></div></div>
</body>
</html>
INNER

# 3. activity_splash.xml (WebView HTML Splash)
cat << 'INNER' > app/src/main/res/layout/activity_splash.xml
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent">

    <WebView
        android:id="@+id/webSplash"
        android:layout_width="match_parent"
        android:layout_height="match_parent" />
</FrameLayout>
INNER

# 4. SplashActivity.kt
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/SplashActivity.kt
package com.akter.ddntracker

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.webkit.WebView
import androidx.appcompat.app.AppCompatActivity

class SplashActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_splash)

        val webView = findViewById<WebView>(R.id.webSplash)
        webView.settings.javaScriptEnabled = true
        webView.loadUrl("file:///android_asset/welcome.html")

        Handler(Looper.getMainLooper()).postDelayed({
            val prefs = getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE)
            val isLoggedIn = prefs.getBoolean("IS_LOGGED_IN", false)
            val nextIntent = if (isLoggedIn) {
                Intent(this, MainActivity::class.java)
            } else {
                Intent(this, LoginActivity::class.java)
            }
            startActivity(nextIntent)
            overridePendingTransition(android.R.anim.fade_in, android.R.anim.fade_out)
            finish()
        }, 2300)
    }
}
INNER

# 5. activity_login.xml (No default DAG27393, No Gmail Button before login)
cat << 'INNER' > app/src/main/res/layout/activity_login.xml
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/bg_login_gradient"
    android:fillViewport="true">

    <LinearLayout
        android:id="@+id/loginRootLayout"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:gravity="center"
        android:orientation="vertical"
        android:padding="24dp">

        <com.google.android.material.card.MaterialCardView
            android:id="@+id/cardLoginLogo"
            android:layout_width="100dp"
            android:layout_height="100dp"
            app:cardCornerRadius="50dp"
            app:cardElevation="10dp">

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
            android:textSize="25sp"
            android:textStyle="bold"
            android:letterSpacing="0.06" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="4dp"
            android:text="চট্টগ্রাম এর ১ নম্বর নেটওয়ার্ক"
            android:textColor="#E1BEE7"
            android:textSize="13sp" />

        <com.google.android.material.card.MaterialCardView
            android:id="@+id/cardLoginForm"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="26dp"
            app:cardCornerRadius="26dp"
            app:cardElevation="12dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:padding="24dp">

                <com.google.android.material.textfield.TextInputLayout
                    style="@style/Widget.MaterialComponents.TextInputLayout.OutlinedBox"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:hint="আপনার DDN USER ID লিখুন">

                    <com.google.android.material.textfield.TextInputEditText
                        android:id="@+id/etLoginClientId"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:inputType="text" />
                </com.google.android.material.textfield.TextInputLayout>

                <com.google.android.material.textfield.TextInputLayout
                    style="@style/Widget.MaterialComponents.TextInputLayout.OutlinedBox"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="16dp"
                    android:hint="আপনার পাসওয়ার্ড লিখুন"
                    app:endIconMode="password_toggle">

                    <com.google.android.material.textfield.TextInputEditText
                        android:id="@+id/etLoginPassword"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:inputType="textPassword" />
                </com.google.android.material.textfield.TextInputLayout>

                <Button
                    android:id="@+id/btnLoginSubmit"
                    android:layout_width="match_parent"
                    android:layout_height="56dp"
                    android:layout_marginTop="22dp"
                    android:backgroundTint="#6A1B9A"
                    android:text="LOGIN TO PORTAL"
                    android:textColor="#FFFFFF"
                    android:textSize="16sp"
                    android:textStyle="bold"
                    app:cornerRadius="16dp" />

            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>
    </LinearLayout>
</ScrollView>
INNER

# 6. LoginActivity.kt (Direct login without Gmail picker before dashboard)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/LoginActivity.kt
package com.akter.ddntracker

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.animation.AnimationUtils
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.akter.ddntracker.databinding.ActivityLoginBinding
import kotlinx.coroutines.launch

class LoginActivity : AppCompatActivity() {

    private lateinit var binding: ActivityLoginBinding
    private val prefs by lazy { getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityLoginBinding.inflate(layoutInflater)
        setContentView(binding.root)

        binding.cardLoginLogo.startAnimation(AnimationUtils.loadAnimation(this, R.anim.pulse_scale))
        binding.cardLoginForm.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))

        binding.btnLoginSubmit.setOnClickListener {
            val clientId = binding.etLoginClientId.text.toString().trim()
            val password = binding.etLoginPassword.text.toString().trim()

            if (clientId.isBlank() || password.isBlank()) {
                Toast.makeText(this, "আপনার DDN USER ID এবং পাসওয়ার্ড লিখুন", Toast.LENGTH_SHORT).show()
                return@setOnClickListener
            }

            binding.btnLoginSubmit.isEnabled = false
            binding.btnLoginSubmit.text = "LOGGING IN..."

            val repo = DdnRepository(clientId, password, "")
            lifecycleScope.launch {
                val profile = repo.fetchProfile()
                if (profile != null) {
                    prefs.edit()
                        .putBoolean("IS_LOGGED_IN", true)
                        .putString("CLIENT_ID", clientId)
                        .putString("CLIENT_PASS", password)
                        .apply()

                    Toast.makeText(this@LoginActivity, "স্বাগতম, ${profile.fullName}!", Toast.LENGTH_SHORT).show()
                    startActivity(Intent(this@LoginActivity, MainActivity::class.java))
                    overridePendingTransition(android.R.anim.fade_in, android.R.anim.fade_out)
                    finish()
                } else {
                    binding.btnLoginSubmit.isEnabled = true
                    binding.btnLoginSubmit.text = "LOGIN TO PORTAL"
                    Toast.makeText(this@LoginActivity, "ইউজার আইডি বা পাসওয়ার্ড ভুল হয়েছে!", Toast.LENGTH_LONG).show()
                }
            }
        }
    }
}
INNER

# 7. Real-Time 60fps Live Speed Graph View (SpeedGraphView.kt)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/SpeedGraphView.kt
package com.akter.ddntracker

import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.View
import kotlin.math.max

class SpeedGraphView @JvmOverloads constructor(
    context: Context, attrs: AttributeSet? = null
) : View(context, attrs) {

    private val downHistory = ArrayDeque<Float>(25)
    private val upHistory = ArrayDeque<Float>(25)

    private val downLinePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#00E676")
        strokeWidth = 6f
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
    }

    private val upLinePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#FFEA00")
        strokeWidth = 5f
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
    }

    private val gridPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#33FFFFFF")
        strokeWidth = 2f
    }

    private val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    init {
        repeat(20) {
            downHistory.addLast(0f)
            upHistory.addLast(0f)
        }
    }

    fun addSpeedSample(downKbps: Float, upKbps: Float) {
        if (downHistory.size >= 20) downHistory.removeFirst()
        if (upHistory.size >= 20) upHistory.removeFirst()
        downHistory.addLast(downKbps)
        upHistory.addLast(upKbps)
        postInvalidateOnAnimation()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        if (w <= 0f || h <= 0f) return

        // Subtle Grid Lines
        for (i in 1..3) {
            val y = h * i / 4f
            canvas.drawLine(0f, y, w, y, gridPaint)
        }

        val maxVal = max(100f, max(downHistory.maxOrNull() ?: 100f, upHistory.maxOrNull() ?: 100f) * 1.2f)

        drawSmoothCurve(canvas, downHistory.toList(), maxVal, w, h, downLinePaint, true)
        drawSmoothCurve(canvas, upHistory.toList(), maxVal, w, h, upLinePaint, false)
    }

    private fun drawSmoothCurve(
        canvas: Canvas,
        data: List<Float>,
        maxVal: Float,
        w: Float,
        h: Float,
        paint: Paint,
        withFill: Boolean
    ) {
        if (data.size < 2) return
        val path = Path()
        val stepX = w / (data.size - 1)

        var prevX = 0f
        var prevY = h - (data[0] / maxVal) * (h - 16f) - 8f
        path.moveTo(prevX, prevY)

        for (i in 1 until data.size) {
            val curX = i * stepX
            val curY = h - (data[i] / maxVal) * (h - 16f) - 8f
            val midX = (prevX + curX) / 2f
            path.cubicTo(midX, prevY, midX, curY, curX, curY)
            prevX = curX
            prevY = curY
        }

        if (withFill) {
            val fillPath = Path(path)
            fillPath.lineTo(w, h)
            fillPath.lineTo(0f, h)
            fillPath.close()
            fillPaint.shader = LinearGradient(
                0f, 0f, 0f, h,
                Color.parseColor("#5500E676"),
                Color.TRANSPARENT,
                Shader.TileMode.CLAMP
            )
            canvas.drawPath(fillPath, fillPaint)
        }

        canvas.drawPath(path, paint)
    }
}
INNER

# 8. activity_main.xml (60fps Live Graph, Connect Gmail in Dashboard, 10 Themes, Profile, About)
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

                <!-- Status & Expiry Row -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:background="#1F000000"
                    android:orientation="horizontal"
                    android:padding="12dp"
                    android:weightSum="2">

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_weight="1"
                        android:orientation="vertical">
                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="CONNECTION STATUS"
                            android:textColor="#E1BEE7"
                            android:textSize="10.5sp" />
                        <TextView
                            android:id="@+id/tvAccountStatus"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="ACTIVE"
                            android:textColor="#A5D6A7"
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
                            android:text="PACKAGE EXPIRES ON"
                            android:textColor="#E1BEE7"
                            android:textSize="10.5sp" />
                        <TextView
                            android:id="@+id/tvExpiryDate"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="--"
                            android:textColor="#FFFFFF"
                            android:textSize="14sp"
                            android:textStyle="bold" />
                    </LinearLayout>
                </LinearLayout>
            </LinearLayout>

            <!-- 5 Feature Navigation Buttons -->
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
                        android:id="@+id/btnTabSessions"
                        android:layout_width="wrap_content"
                        android:layout_height="44dp"
                        android:layout_marginEnd="6dp"
                        android:backgroundTint="#0288D1"
                        android:text="📊 Sessions"
                        android:textAllCaps="false"
                        android:textColor="#FFFFFF"
                        android:textSize="12sp"
                        app:cornerRadius="12dp" />

                    <Button
                        android:id="@+id/btnTabProfile"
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
                        android:id="@+id/btnTabPayments"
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
                        android:id="@+id/btnTabTickets"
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
                        android:id="@+id/btnTabAbout"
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

            <!-- Daily & Monthly Usage Cards -->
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
                        android:text="0.00 GB"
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
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="6dp"
                    android:layout_weight="1"
                    android:background="@drawable/bg_card_sunset"
                    android:orientation="vertical"
                    android:padding="15dp">

                    <TextView
                        android:id="@+id/tvMonthlyLabel"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="MONTHLY USAGE"
                        android:textColor="#FFF3E0"
                        android:textSize="11.5sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvMonthlyTotal"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="5dp"
                        android:text="0.00 GB"
                        android:textColor="#FFFFFF"
                        android:textSize="21sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/tvMonthlyBreakdown"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="4dp"
                        android:text="↓ 0 GB  ↑ 0 GB (0)"
                        android:textColor="#FFE0B2"
                        android:textSize="11.5sp" />
                </LinearLayout>
            </LinearLayout>

            <!-- Section Heading & Backup Button -->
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
                    android:text="DDN Bucket Session History"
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

# 9. DdnRepository.kt (Added numeric speed parser + email field for profile)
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
INNER

# 10. MainActivity.kt (60fps Live Torch Loop + 10 Themes + Dashboard Gmail Connect + Profile + Animated About)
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
INNER

rm -f fix_and_build_all.sh
git add .
git commit -m "Upgrade to DDN Portal Pro: HTML welcome screen, 60fps live graph, 10 themes, profile & animated about"
git push
echo "🎉 সফলভাবে পুশ হয়েছে! GitHub Actions থেকে নতুন প্রিমিয়াম APK ডাউনলোড করে নাও।"
