import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String? id;
  final String username;
  final String role; // "GUDANG", "BUS_OPERATOR", "ADMIN"
  final String fullName;
  final DateTime createdAt;

  User({
    this.id,
    required this.username,
    required this.role,
    required this.fullName,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String?,
      username: json['username'] ?? '',
      role: json['role'] ?? 'GUDANG',
      fullName: json['fullName'] ?? '',
      // FIX: Handle Timestamp
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'role': role,
      'fullName': fullName,
      'createdAt': createdAt,
    };
  }
}