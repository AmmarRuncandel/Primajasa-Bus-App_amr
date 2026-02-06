import 'package:cloud_firestore/cloud_firestore.dart';

class Bus {
  final String id;
  final String number; // "001", "002", etc
  final String route; // "Tasikmalaya - Jakarta"
  final DateTime? createdAt;

  Bus({
    required this.id,
    required this.number,
    required this.route,
    this.createdAt,
  });

  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      id: json['id'] ?? '', // Handle jika id null
      number: json['number'] ?? 'Unknown',
      route: json['route'] ?? '-',
      // FIX: Handle Timestamp
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'route': route,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}