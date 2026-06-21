package com.beespeed.app

import android.app.*
import android.content.Context
import android.content.Intent
import android.media.MediaPlayer
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore

class RingtoneForegroundService : Service() {
    private var mediaPlayer: MediaPlayer? = null
    private var ringingOrderId: String? = null
    private val CHANNEL_ID = "orders_channel"
    private val NOTIF_ID = 9988

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        val orderId = intent?.getStringExtra("orderId")

        when (action) {
            "com.beespeed.app.ACTION_START_RING" -> {
                if (ringingOrderId == null) {
                    ringingOrderId = orderId
                    startRingtone()
                    startForeground(NOTIF_ID, buildNotification(orderId))
                }
            }
            "com.beespeed.app.ACTION_STOP_RING" -> {
                stopRingtone()
                stopSelf()
            }
            "com.beespeed.app.ACTION_ACCEPT" -> {
                // Driver accepted, update Firestore
                if (orderId != null) {
                    try {
                        val user = FirebaseAuth.getInstance().currentUser
                        val firestore = FirebaseFirestore.getInstance()
                        val updates = hashMapOf<String, Any>("status" to "accepted")
                        if (user != null) updates["driverId"] = user.uid
                        firestore.collection("orders").document(orderId).update(updates)
                    } catch (e: Exception) {
                        e.printStackTrace()
                    }
                }
                stopRingtone()
                stopSelf()
            }
            else -> {
                // unknown
            }
        }

        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    private fun startRingtone() {
        try {
            // Try multiple possible resource names, fallback to default alarm ringtone
            val candidates = arrayOf("alert_ring", "alert_rin", "alert_ring_mp3", "alert_ring_ogg", "alert")
            var resId = 0
            for (name in candidates) {
                resId = resources.getIdentifier(name, "raw", packageName)
                if (resId != 0) break
            }

            if (resId != 0) {
                mediaPlayer = MediaPlayer.create(this, resId)
            } else {
                // fallback to system alarm sound
                val alarmUri = android.media.RingtoneManager.getDefaultUri(android.media.RingtoneManager.TYPE_ALARM)
                mediaPlayer = MediaPlayer.create(this, alarmUri)
            }

            mediaPlayer?.isLooping = true
            mediaPlayer?.start()
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun stopRingtone() {
        try {
            mediaPlayer?.stop()
            mediaPlayer?.release()
        } catch (e: Exception) {
            e.printStackTrace()
        } finally {
            mediaPlayer = null
            ringingOrderId = null
        }
    }

    private fun buildNotification(orderId: String?): Notification {
        val acceptIntent = Intent(this, RingtoneForegroundService::class.java).apply {
            action = "com.beespeed.app.ACTION_ACCEPT"
            putExtra("orderId", orderId)
        }
        val stopIntent = Intent(this, RingtoneForegroundService::class.java).apply {
            action = "com.beespeed.app.ACTION_STOP_RING"
            putExtra("orderId", orderId)
        }

        val acceptPending = PendingIntent.getService(this, 0, acceptIntent, pendingFlags())
        val stopPending = PendingIntent.getService(this, 1, stopIntent, pendingFlags())

        val title = "Nouveau ordre / طلب جديد"
        val text = "Nouvelle commande dans votre zone / طلب جديد في منطقتك"

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(text)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .addAction(android.R.drawable.ic_menu_send, "Accepter / قبول", acceptPending)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Arrêter / إيقاف", stopPending)
            .setOngoing(true)
            .build()
    }

    private fun pendingFlags(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT else PendingIntent.FLAG_UPDATE_CURRENT
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val name = "Orders"
            val importance = NotificationManager.IMPORTANCE_HIGH
            val channel = NotificationChannel(CHANNEL_ID, name, importance).apply {
                description = "Notifications for incoming orders"
                setSound(null, null)
            }
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(channel)
        }
    }
}
