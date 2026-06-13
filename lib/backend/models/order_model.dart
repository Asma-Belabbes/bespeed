// lib/backend/models/order_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String clientId;
  final String? driverId;
  final String packageType; // 'صغير', 'متوسط', 'كبير', 'كبير جداً'
  final String description;
  final String address;
  final String status; // 'pending', 'accepted', 'in_transit', 'delivered', 'cancelled'
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.clientId,
    this.driverId,
    required this.packageType,
    required this.description,
    required this.address,
    this.status = 'pending',
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> data, String documentId) {
    return OrderModel(
      id: documentId,
      clientId: data['clientId'] ?? '',
      driverId: data['driverId'],
      packageType: data['packageType'] ?? '',
      description: data['description'] ?? '',
      address: data['address'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'driverId': driverId,
      'packageType': packageType,
      'description': description,
      'address': address,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
