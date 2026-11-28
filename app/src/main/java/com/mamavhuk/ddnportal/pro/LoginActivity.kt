package com.mamavhuk.ddnportal.pro

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.animation.AnimationUtils
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.mamavhuk.ddnportal.pro.databinding.ActivityLoginBinding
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
