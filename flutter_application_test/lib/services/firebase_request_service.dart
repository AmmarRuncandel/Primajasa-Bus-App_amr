import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // PENTING: Untuk debugPrint
import '../models/bus_request.dart';

class FirebaseRequestService {
  static final FirebaseRequestService _instance = FirebaseRequestService._internal();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'busRequests';

  factory FirebaseRequestService() => _instance;
  FirebaseRequestService._internal();

  /// Tambah request baru
  Future<bool> addRequest(String busId, String itemName, int quantity, String requestedBy, {String busNumber = ''}) async {
    try {
      await _firestore.collection(_collection).add({
        'busId': busId,
        'busNumber': busNumber,
        'itemName': itemName,
        'quantity': quantity,
        'requestedBy': requestedBy,
        'status': 'PENDING',
        'createdAt': FieldValue.serverTimestamp(),
        'approvedAt': null,
        'notes': null,
      });
      return true;
    } catch (e) {
      debugPrint('Error adding request: $e'); // debugPrint sudah aman sekarang
      return false;
    }
  }

  /// Stream Semua Request (Gudang)
  Stream<List<BusRequest>> getAllRequestsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BusRequest.fromFirestore(doc))
            .toList());
  }

  /// Stream Request per Bus (Operator)
  Stream<List<BusRequest>> getRequestsByBusStream(String busId) {
    return _firestore
        .collection(_collection)
        .where('busId', isEqualTo: busId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BusRequest.fromFirestore(doc))
            .toList());
  }

  /// Approve Request (Solusi error approveRequest)
  Future<bool> approveRequest(String requestId, String notes) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': 'APPROVED',
        'approvedAt': FieldValue.serverTimestamp(),
        'notes': notes,
      });
      return true;
    } catch (e) {
      debugPrint('Error approving request: $e');
      return false;
    }
  }

  /// Reject Request (Solusi error rejectRequest)
  Future<bool> rejectRequest(String requestId, String notes) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': 'REJECTED',
        'notes': notes,
      });
      return true;
    } catch (e) {
      debugPrint('Error rejecting request: $e');
      return false;
    }
  }
}