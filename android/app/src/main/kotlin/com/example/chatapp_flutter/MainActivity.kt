package com.example.chatapp_flutter

import android.content.pm.PackageManager
import android.os.Bundle
import android.util.Base64
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Print Facebook Key Hash for debugging
        printKeyHash()
    }
    
    private fun printKeyHash() {
        try {
            @Suppress("DEPRECATION")
            val info = packageManager.getPackageInfo(
                "com.example.chatapp_flutter",
                PackageManager.GET_SIGNATURES
            )
            
            @Suppress("DEPRECATION")
            val signatures = info.signatures
            
            if (signatures != null) {
                for (signature in signatures) {
                    val md = MessageDigest.getInstance("SHA")
                    md.update(signature.toByteArray())
                    val keyHash = Base64.encodeToString(md.digest(), Base64.DEFAULT)
                    
                    Log.d("FacebookKeyHash", "==========================================")
                    Log.d("FacebookKeyHash", "Key Hash: $keyHash")
                    Log.d("FacebookKeyHash", "==========================================")
                    
                    // Also print to console for easier viewing
                    println("==========================================")
                    println("FACEBOOK KEY HASH: $keyHash")
                    println("==========================================")
                }
            } else {
                Log.e("FacebookKeyHash", "Signatures is null")
            }
        } catch (e: Exception) {
            Log.e("FacebookKeyHash", "Error generating key hash", e)
        }
    }
}
