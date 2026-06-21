package com.beespeed.app

import android.content.Intent
import android.util.Log
import androidx.core.content.ContextCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

class MyFirebaseMessagingService : FirebaseMessagingService() {
    private val TAG = "MyFirebaseMsgService"

    override fun onMessageReceived(remoteMessage: RemoteMessage) {
        Log.d(TAG, "From: ${remoteMessage.from}")
        val data = remoteMessage.data
        val action = data["action"]
        val orderId = data["orderId"]

        if (action == "ring") {
            val intent = Intent(this, RingtoneForegroundService::class.java).apply {
                putExtra("orderId", orderId)
                this.action = "com.beespeed.app.ACTION_START_RING"
            }
            ContextCompat.startForegroundService(this, intent)
        } else if (action == "stop") {
            val intent = Intent(this, RingtoneForegroundService::class.java).apply {
                putExtra("orderId", orderId)
                this.action = "com.beespeed.app.ACTION_STOP_RING"
            }
            startService(intent)
        }
    }

    override fun onNewToken(token: String) {
        super.onNewToken(token)
        Log.d(TAG, "Refreshed token: $token")
        // The Flutter side saves tokens for the signed-in user; optionally send here if needed.
    }
}
