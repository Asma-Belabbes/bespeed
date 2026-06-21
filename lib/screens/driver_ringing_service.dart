// lib/screens/driver_ringing_service.dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:beespeed/backend/services/messaging_service.dart';

class DriverRingingService {
  StreamSubscription<Map<String, dynamic>>? _msgSub;
  StreamSubscription<QuerySnapshot>? _ordersSub;
  String? _ringingOrderId;

  void start() {
    // Listen to FCM messages (foreground/background tapped)
    _msgSub = MessagingService().onMessageStream.listen((data) {
      if (data['action'] == 'ring' && data['orderId'] != null) {
        _startRinging(data['orderId']);
      } else if (data['action'] == 'stop' && data['orderId'] != null) {
        if (_ringingOrderId == data['orderId']) _stopRinging();
      }
    });

    // Listen to pending orders via Firestore realtime to cover new orders
    _ordersSub = FirebaseFirestore.instance
        .collection('orders')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          _startRinging(change.doc.id);
        }
      }
    });

    // Also watch the currently ringing order to stop when accepted/changed
    FirebaseFirestore.instance.collection('orders').snapshots().listen((snapshot) {
      if (_ringingOrderId != null) {
        final doc = snapshot.docs.firstWhere((d) => d.id == _ringingOrderId, orElse: () => null as QueryDocumentSnapshot<Object?>);
        if (doc != null) {
          final status = doc.data()?['status'];
          if (status != 'pending') {
            _stopRinging();
          }
        }
      }
    });
  }

  void _startRinging(String orderId) {
    if (_ringingOrderId != null) return;
    _ringingOrderId = orderId;
    FlutterRingtonePlayer.play(fromAsset: null, asAlarm: true, looping: true);
  }

  void _stopRinging() {
    _ringingOrderId = null;
    FlutterRingtonePlayer.stop();
  }

  void dispose() {
    _msgSub?.cancel();
    _ordersSub?.cancel();
    _stopRinging();
  }
}
