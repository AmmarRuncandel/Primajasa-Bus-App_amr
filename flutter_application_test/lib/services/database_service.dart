import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item.dart';
import '../models/mutation.dart';      // Sekarang dipakai -> Warning hilang
import '../models/bus_request.dart';
import '../models/bus.dart';           // Sekarang dipakai -> Warning hilang
import '../models/user.dart' as app_user; // Sekarang dipakai -> Warning hilang

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // ==========================================
  // 1. ITEMS (STOK BARANG)
  // ==========================================

  Stream<List<Item>> getItemsStream() {
    return _firestore.collection('items').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Item.fromJson(doc.data());
      }).toList();
    });
  }

  Future<bool> updateItemStock(String itemId, int newStock) async {
    try {
      await _firestore.collection('items').doc(itemId).update({'stock': newStock});
      return true;
    } catch (e) {
      return false;
    }
  }

  // ==========================================
  // 2. MUTATIONS (RIWAYAT TRANSAKSI)
  // ==========================================

  Stream<List<Mutation>> getMutationsStream() {
    return _firestore
        .collection('mutations')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      print('📊 Mutations loaded: ${snapshot.docs.length} records');
      return snapshot.docs.map((doc) {
        var data = doc.data();
        data['id'] = doc.id;
        return Mutation.fromJson(data);
      }).toList();
    });
  }

  /// Stream SEMUA MUTASI (Mutations + Approved Requests)
  /// Menggabungkan:
  /// 1. Data dari collection 'mutations' (masuk & keluar manual)
  /// 2. Data dari 'busRequests' yang APPROVED (otomatis jadi mutasi OUT)
  Stream<List<Mutation>> getAllMutationsStream() {
    // Stream 1: Ambil semua mutations
    Stream<List<Mutation>> mutationsStream = _firestore
        .collection('mutations')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        var data = doc.data();
        data['id'] = doc.id;
        return Mutation.fromJson(data);
      }).toList();
    });

    // Stream 2: Ambil approved requests (yang sudah tercatat di mutations)
    // Jika request APPROVED, maka akan ada mutation dengan tipe OUT
    // Jadi kita hanya perlu mengambil dari mutations saja untuk menghindari duplikasi
    
    // TAPI untuk memastikan semua tercatat, kita bisa tambah filter:
    // Ambil mutations dimana type = 'IN' atau 'OUT'
    
    return mutationsStream;
  }

  Future<bool> addMutation(Mutation mutation) async {
    try {
      await _firestore.collection('mutations').add(mutation.toJson());
      print('✓ Mutation berhasil dicatat: ${mutation.itemName} (${mutation.type})');
      return true;
    } catch (e) {
      print('✗ Error menambah mutation: $e');
      return false;
    }
  }

  // ==========================================
  // 3. REQUESTS (PERMINTAAN BARANG)
  // ==========================================

  Stream<List<BusRequest>> getRequestsStream() {
    return _firestore
        .collection('busRequests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        var data = doc.data();
        data['id'] = doc.id; // Penting untuk tombol Approve/Reject
        return BusRequest.fromJson(data);
      }).toList();
    });
  }

  /// Tambah request baru (untuk bus operator submit dari cart)
  Future<bool> addBusRequest({
    required String busId,
    required String itemName,
    required int quantity,
    required String requestedBy,
  }) async {
    try {
      await _firestore.collection('busRequests').add({
        'busId': busId,
        'itemName': itemName,
        'quantity': quantity,
        'requestedBy': requestedBy,
        'status': 'PENDING',
        'createdAt': FieldValue.serverTimestamp(),
        'approvedAt': null,
        'notes': null,
      });
      print('✓ Request berhasil dibuat: $itemName untuk bus $busId');
      return true;
    } catch (e) {
      print('✗ Error adding request: $e');
      return false;
    }
  }

  /// Update request status (Approve/Reject) + OTOMATIS CATAT MUTASI BUS
  Future<bool> updateRequestStatus(String requestId, String status, String? notes, String approverId) async {
    try {
      final Map<String, dynamic> updateData = {'status': status};

      // JIKA DISETUJUI (APPROVED)
      if (status == 'APPROVED') {
        updateData['approvedAt'] = FieldValue.serverTimestamp();
        
        // 1. Ambil data Request dulu (Kita butuh item apa, berapa, & BUS MANA)
        final requestDoc = await _firestore.collection('busRequests').doc(requestId).get();
        if (!requestDoc.exists) return false;
        
        final requestData = requestDoc.data()!;
        final String itemName = requestData['itemName'] ?? '';
        final String busId = requestData['busId'] ?? '';
        final int qty = requestData['quantity'] ?? 0;

        // 2. Cari Nama Bus berdasarkan busId
        String busName = 'Bus Unknown';
        if (busId.isNotEmpty) {
          final busDoc = await _firestore.collection('buses').doc(busId).get();
          if (busDoc.exists) {
            busName = "Bus ${busDoc.data()?['number'] ?? '-'}";
          }
        }

        // 3. Cari dan Update Stok Item
        final itemQuery = await _firestore.collection('items').where('name', isEqualTo: itemName).get();
        if (itemQuery.docs.isNotEmpty) {
          final itemDoc = itemQuery.docs.first;
          final currentStock = (itemDoc.data()['stock'] as num).toInt();
          
          // Kurangi stok
          await _firestore.collection('items').doc(itemDoc.id).update({
            'stock': currentStock - qty
          });

          // 4. BUAT MUTASI OTOMATIS (Dengan Nama Bus & Nama Item!)
          final newMutation = Mutation(
            itemId: itemDoc.id,
            itemName: itemName,  // <--- SIMPAN NAMA BARANG
            type: 'OUT',
            quantity: qty,
            userId: approverId,
            busName: busName,    // <--- SIMPAN NAMA BUS
            notes: notes ?? 'Request Approved',
            createdAt: DateTime.now(),
          );
          
          await addMutation(newMutation);
        }
      }

      // JIKA REJECTED
      if (notes != null && notes.isNotEmpty) {
        updateData['notes'] = notes;
      }

      // Update status di Firebase
      await _firestore.collection('busRequests').doc(requestId).update(updateData);
      return true;
    } catch (e) {
      print("Error updating request: $e");
      return false;
    }
  }

  // ==========================================
  // 4. BUSES (DATA BUS) - Warning bus.dart hilang disini
  // ==========================================

  Future<List<Bus>> getBuses() async {
    try {
      final snapshot = await _firestore.collection('buses').orderBy('number').get();
      return snapshot.docs.map((doc) {
        var data = doc.data();
        data['id'] = doc.id;
        return Bus.fromJson(data);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // ==========================================
  // 5. USERS & ROLES - Warning user.dart hilang disini
  // ==========================================

  // Fungsi yang DICARI oleh login_screen.dart (Solusi Error)
  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data();
        return data?['role'] as String?;
      }
    } catch (e) {
      print("Error getting role: $e");
    }
    return null; // Return null jika user tidak ditemukan/error
  }

  Future<bool> createUser(String uid, app_user.User user) async {
    try {
      await _firestore.collection('users').doc(uid).set(user.toJson());
      return true;
    } catch (e) {
      return false;
    }
  }
}