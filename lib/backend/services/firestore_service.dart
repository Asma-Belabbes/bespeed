// lib/backend/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // User Operations
  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.id).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    var doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Future<void> updateUserRole(String uid, String role) async {
    await _db.collection('users').doc(uid).update({'role': role});
  }

  // Order Operations
  Future<String> createOrder(OrderModel order) async {
    var docRef = await _db.collection('orders').add(order.toMap());
    return docRef.id;
  }

  Stream<List<OrderModel>> getClientOrders(String clientId) {
    return _db
        .collection('orders')
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<OrderModel>> getAvailableOrders() {
    return _db
        .collection('orders')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<OrderModel>> getDriverOrders(String driverId) {
    return _db
        .collection('orders')
        .where('driverId', isEqualTo: driverId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<OrderModel?> getOrderStream(String orderId) {
    return _db.collection('orders').doc(orderId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return OrderModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  Future<void> updateOrderStatus(String orderId, String status, {String? driverId}) async {
    Map<String, dynamic> data = {'status': status};
    if (driverId != null) {
      data['driverId'] = driverId;
    }
    await _db.collection('orders').doc(orderId).update(data);
  }

  /// Ensure default zones collection exists (12 zones)
  Future<void> ensureZonesExist() async {
    final snapshot = await _db.collection('zones').limit(1).get();
    if (snapshot.docs.isEmpty) {
      final Map<String, double> zonePrices = {
        'Zone 1': 10.0,
        'Zone 2': 12.0,
        'Zone 3': 14.0,
        'Zone 4': 16.0,
        'Zone 5': 18.0,
        'Zone 6': 20.0,
        'Zone 7': 22.0,
        'Zone 8': 24.0,
        'Zone 9': 26.0,
        'Zone 10': 28.0,
        'Zone 11': 30.0,
        'Zone 12': 32.0,
      };
      final WriteBatch batch = _db.batch();
      zonePrices.forEach((name, price) {
        final docRef = _db.collection('zones').doc(name.replaceAll(' ', '_').toLowerCase());
        batch.set(docRef, {'name': name, 'price': price});
      });
      await batch.commit();
    }
  }

  // Check if a user is admin by reading their users document role field
  Future<bool> isAdmin(String uid) async {
    if (uid.isEmpty) return false;
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return false;
    final data = doc.data()! as Map<String, dynamic>;
    return (data['role'] ?? '') == 'admin';
  }

  // Stream all users for admin UI
  Stream<List<UserModel>> getUsersStream() {
    return _db.collection('users').orderBy('createdAt', descending: true).snapshots().map((snap) =>
        snap.docs.map((d) => UserModel.fromMap(d.data() as Map<String, dynamic>, d.id)).toList());
  }

  // Stream all orders for admin dashboard
  Stream<List<OrderModel>> getAllOrders() {
    return _db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Zones stream (id, data)
  Stream<List<Map<String, dynamic>>> getZonesStream() {
    return _db.collection('zones').snapshots().map((snap) => snap.docs
        .map((d) => {'id': d.id, ...?d.data() as Map<String, dynamic>}).toList());
  }

  Future<void> setZonePrice(String zoneId, double price) async {
    await _db.collection('zones').doc(zoneId).update({'price': price});
  }
}

