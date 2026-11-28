package com.mamavhuk.ddnportal.pro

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
