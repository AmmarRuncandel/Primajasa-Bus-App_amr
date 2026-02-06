import 'package:cloud_firestore/cloud_firestore.dart';

class Mutation {
  final String? id;
  final String itemId;
  final String itemName; // Nama barang (readable untuk UI)
  final String type; // "IN" (masuk) atau "OUT" (keluar)
  final int quantity;
  final String userId; // Siapa yang melakukan transaksi
  final String? notes;
  final String? busName; // Nama bus untuk tracking audit (null jika barang masuk)
  final DateTime createdAt;

  Mutation({
    this.id,
    required this.itemId,
    required this.itemName,
    required this.type,
    required this.quantity,
    required this.userId,
    this.notes,
    this.busName,
    required this.createdAt,
  });

  factory Mutation.fromJson(Map<String, dynamic> json) {
    return Mutation(
      id: json['id'] as String?,
      itemId: json['itemId'] as String,
      itemName: json['itemName'] as String? ?? 'Unknown Item',
      type: json['type'] as String,
      quantity: (json['quantity'] as num).toInt(), // Aman untuk int/double
      userId: json['userId'] as String,
      notes: json['notes'] as String?,
      busName: json['busName'] as String?,
      // FIX: Handle Timestamp dari Firebase
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'type': type,
      'quantity': quantity,
      'userId': userId,
      'notes': notes,
      'busName': busName,
      'createdAt': createdAt, // Firebase otomatis ubah ke Timestamp
    };
  }
}