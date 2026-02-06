import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  // Koneksi ke koleksi 'items' dan 'mutations' di Firebase
  final CollectionReference itemsCollection = FirebaseFirestore.instance.collection('items');
  final CollectionReference mutationCollection = FirebaseFirestore.instance.collection('mutations');

  // 1. STREAM: Untuk mengambil data stok secara Real-time
  Stream<QuerySnapshot> getItems() {
    return itemsCollection.orderBy('name').snapshots();
  }

  // 2. STREAM: Untuk mengambil riwayat mutasi
  Stream<QuerySnapshot> getMutations() {
    return mutationCollection.orderBy('timestamp', descending: true).snapshots();
  }

  // 3. FUNGSI TRANSAKSI: Menambah/Mengurangi Stok & Catat Log
  Future<void> updateStock({
    required String docId,
    required String itemName,
    required int currentStock,
    required int quantity,
    required String petugas,
    required bool isMasuk,
    String? busNumber,
  }) async {
    // Hitung stok baru
    int newStock = isMasuk ? (currentStock + quantity) : (currentStock - quantity);

    // Update Stok Barang
    await itemsCollection.doc(docId).update({'stock': newStock});

    // Catat Riwayat Mutasi
    String logMessage;
    if (isMasuk) {
      logMessage = "$petugas menambahkan $itemName sebanyak $quantity";
    } else {
      logMessage = "$petugas mengurangi $itemName sebanyak $quantity untuk bus $busNumber";
    }

    await mutationCollection.add({
      'log': logMessage,
      'timestamp': FieldValue.serverTimestamp(), // Waktu otomatis server
      'type': isMasuk ? 'IN' : 'OUT',
    });
  }
}