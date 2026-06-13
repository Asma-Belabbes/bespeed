// lib/backend/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String phone;
  final String? fullName;
  final String role; // 'client' or 'driver'
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.phone,
    this.fullName,
    this.role = 'client',
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      id: documentId,
      phone: data['phone'] ?? '',
      fullName: data['fullName'],
      role: data['role'] ?? 'client',
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'phone': phone,
      'fullName': fullName,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
