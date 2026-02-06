import '../models/bus_request.dart';

/// Service untuk manage requests barang (mock database)
/// Nanti akan ganti dengan Firebase Firestore
class RequestService {
  static final RequestService _instance = RequestService._internal();

  factory RequestService() {
    return _instance;
  }

  RequestService._internal();

  // Mock storage untuk requests
  static final List<BusRequest> _requests = [];
  static int _nextId = 1;

  /// Tambah request baru
  static void addRequest(
    String busId,
    String itemName,
    int quantity,
    String requestedBy, {
    String busNumber = '',
  }) {
    final request = BusRequest(
      id: 'REQ-${_nextId++}',
      busId: busId,
      itemName: itemName,
      quantity: quantity,
      requestedBy: requestedBy,
      busNumber: busNumber,
      status: 'PENDING',
      createdAt: DateTime.now(),
    );
    _requests.add(request);
  }

  /// Dapatkan semua requests (untuk Gudang)
  static List<BusRequest> getAllRequests() {
    return List.from(_requests);
  }

  /// Dapatkan requests untuk bus tertentu
  static List<BusRequest> getRequestsByBus(String busId) {
    return _requests.where((r) => r.busId == busId).toList();
  }

  /// Approve request
  static void approveRequest(String requestId, String notes) {
    try {
      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _requests[index] = _requests[index].copyWith(
          status: 'APPROVED',
          approvedAt: DateTime.now(),
          notes: notes,
        );
      }
    } catch (e) {
      print('Error approving request: $e');
    }
  }

  /// Reject request
  static void rejectRequest(String requestId, String notes) {
    try {
      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _requests[index] = _requests[index].copyWith(
          status: 'REJECTED',
          notes: notes,
        );
      }
    } catch (e) {
      print('Error rejecting request: $e');
    }
  }

  /// Clear semua requests (untuk testing)
  static void clearAll() {
    _requests.clear();
    _nextId = 1;
  }
}
