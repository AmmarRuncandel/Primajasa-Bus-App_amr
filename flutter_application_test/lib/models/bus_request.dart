import 'package:cloud_firestore/cloud_firestore.dart';

class BusRequest {
  final String id;
  final String busId;
  final String busNumber;  // ← TAMBAH: Nomor bus dari input user
  final String itemName;
  final int quantity;
  final String requestedBy;
  final String status;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final String? notes;

  BusRequest({
    required this.id,
    required this.busId,
    required this.busNumber,
    required this.itemName,
    required this.quantity,
    required this.requestedBy,
    this.status = 'PENDING',
    required this.createdAt,
    this.approvedAt,
    this.notes,
  });

  // 1. Factory untuk Firestore (Optimasi Baru)
  factory BusRequest.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return BusRequest(
      id: doc.id,
      busId: data['busId'] ?? '',
      busNumber: data['busNumber'] ?? '',
      itemName: data['itemName'] ?? '',
      quantity: (data['quantity'] ?? 0).toInt(),
      requestedBy: data['requestedBy'] ?? 'Unknown',
      status: data['status'] ?? 'PENDING',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      approvedAt: (data['approvedAt'] as Timestamp?)?.toDate(),
      notes: data['notes'],
    );
  }

  // 2. Factory untuk JSON Biasa (Untuk Database Service Lama)
  factory BusRequest.fromJson(Map<String, dynamic> json) {
    return BusRequest(
      id: json['id'] ?? '',
      busId: json['busId'] ?? '',
      busNumber: json['busNumber'] ?? '',
      itemName: json['itemName'] ?? '',
      quantity: json['quantity'] ?? 0,
      requestedBy: json['requestedBy'] ?? '',
      status: json['status'] ?? 'PENDING',
      // Handle konversi String/Timestamp ke DateTime
      createdAt: json['createdAt'] is Timestamp 
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now(),
      approvedAt: json['approvedAt'] != null 
          ? (json['approvedAt'] is Timestamp 
              ? (json['approvedAt'] as Timestamp).toDate() 
              : DateTime.tryParse(json['approvedAt'].toString()))
          : null,
      notes: json['notes'],
    );
  }

  // 3. Konversi ke JSON (Untuk Database Service Lama)
  Map<String, dynamic> toJson() {
    return {
      'busId': busId,
      'busNumber': busNumber,
      'itemName': itemName,
      'quantity': quantity,
      'requestedBy': requestedBy,
      'status': status,
      'createdAt': createdAt, // Firestore bisa baca DateTime langsung
      'approvedAt': approvedAt,
      'notes': notes,
    };
  }

  // 4. CopyWith (Untuk Request Service Lama)
  BusRequest copyWith({
    String? id,
    String? busId,
    String? busNumber,
    String? itemName,
    int? quantity,
    String? requestedBy,
    String? status,
    DateTime? createdAt,
    DateTime? approvedAt,
    String? notes,
  }) {
    return BusRequest(
      id: id ?? this.id,
      busId: busId ?? this.busId,
      busNumber: busNumber ?? this.busNumber,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      requestedBy: requestedBy ?? this.requestedBy,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      notes: notes ?? this.notes,
    );
  }
}