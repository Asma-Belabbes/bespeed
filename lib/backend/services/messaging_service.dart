// lib/backend/services/messaging_service.dart
import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MessagingService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final StreamController<Map<String, dynamic>> _messageController = StreamController.broadcast();

  Stream<Map<String, dynamic>> get onMessageStream => _messageController.stream;

  Future<void> init() async {
    // Request permissions (iOS)
    await _fcm.requestPermission();

    // Handle token refresh
    _fcm.onTokenRefresh.listen((token) {
      // token should be saved to user doc by caller when signed in
    });

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
      if (msg.data.isNotEmpty) {
        _messageController.add(msg.data);
      }
    });

    // When app opened from a terminated state via notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
      if (msg.data.isNotEmpty) {
        _messageController.add(msg.data);
      }
    });
  }

  Future<String?> getToken() async {
    return await _fcm.getToken();
  }

  Future<void> saveTokenForUser(String uid) async {
    final token = await getToken();
    if (token == null) return;
    final userRef = _db.collection('users').doc(uid);
    await userRef.set({'fcmTokens': FieldValue.arrayUnion([token])}, SetOptions(merge: true));
  }

  Future<void> subscribeDriversTopic() async {
    await _fcm.subscribeToTopic('drivers');
  }

  Future<void> unsubscribeDriversTopic() async {
    await _fcm.unsubscribeFromTopic('drivers');
  }

  void dispose() {
    _messageController.close();
  }
}
