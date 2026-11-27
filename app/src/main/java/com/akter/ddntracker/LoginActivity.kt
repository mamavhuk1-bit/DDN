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
