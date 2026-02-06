# ✅ MUTATION FLOW CHECKLIST - Perbaikan Alur Riwayat

**Status**: 🔧 SELESAI DIPERBAIKI  
**Tanggal**: 23 Januari 2026  
**Tujuan**: Memastikan SEMUA mutasi (masuk, keluar, request approved) ditampilkan di program

---

## 📋 ALUR YANG TELAH DIPERBAIKI

### 1️⃣ **PEMASUKAN BARANG (Masuk Manual)**
```
Warehouse → Detail Stock → [Tombol +Masuk] → Input Form
    ↓
Detail Stock Page mencatat via DatabaseService.addMutation()
    ↓
Mutation dengan type='IN' tersimpan di collection 'mutations'
    ↓
MutationLogPage menampilkan dengan icon 📥 warna HIJAU
```
✅ **Status**: Sudah Diperbaiki (pakai DatabaseService, bukan FirestoreService)

---

### 2️⃣ **PENGELUARAN BARANG (Keluar Manual)**
```
Warehouse → Detail Stock → [Tombol -Keluar] → Input Form
    ↓
Detail Stock Page mencatat via DatabaseService.addMutation()
    ↓
Mutation dengan type='OUT' tersimpan di collection 'mutations'
    ↓
MutationLogPage menampilkan dengan icon 📤 warna MERAH
```
✅ **Status**: Sudah Diperbaiki (pakai DatabaseService, bukan FirestoreService)

---

### 3️⃣ **REQUEST DARI BUS OPERATOR (Keluaran Otomatis)**
```
Bus Operator → Request Form → Submit Request
    ↓
BusRequest disimpan di collection 'busRequests' dengan status='PENDING'
    ↓
    ↓
Warehouse → Request Tab → [Tombol Setujui/Tolak]
    ↓
Jika APPROVED:
  - Update request status → 'APPROVED'
  - OTOMATIS kurangi stok di collection 'items'
  - OTOMATIS catat Mutation dengan type='OUT' + busName
    ↓
MutationLogPage menampilkan dengan icon 📤 warna MERAH (sama seperti keluar manual)
```
✅ **Status**: Sudah Benar (DatabaseService.updateRequestStatus() sudah handle ini)

---

## 🔍 VERIFIKASI TEKNIS

### ✅ DatabaseService
```dart
// getMutationsStream() - MENARIK SEMUA MUTATIONS
Stream<List<Mutation>> getMutationsStream() {
  return _firestore
      .collection('mutations')
      .orderBy('createdAt', descending: true)  // TERBARU DI ATAS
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

// addMutation() - CATAT MUTATIONS BARU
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

// updateRequestStatus() - OTOMATIS CATAT MUTATION SAAT REQUEST DISETUJUI
Future<bool> updateRequestStatus(String requestId, String status, String? notes, String approverId) {
  if (status == 'APPROVED') {
    // ... cari item, bus, update stok, LALU:
    final newMutation = Mutation(
      itemId: itemDoc.id,
      itemName: itemName,
      type: 'OUT',
      quantity: qty,
      userId: approverId,
      busName: busName,
      notes: notes ?? 'Request Approved',
      createdAt: DateTime.now(),
    );
    await addMutation(newMutation);  // CATAT!
  }
}
```

### ✅ DetailStockPage
```dart
// Sebelum: Menggunakan FirestoreService (struktur lain)
// Sesudah: Menggunakan DatabaseService + Mutation model

Future<void> _processTransaction(bool isBarangKeluar) async {
  // ... validasi ...
  
  // 1. Update stok
  await _databaseService.updateItemStock(widget.docId, newStock);
  
  // 2. Buat & catat mutation dengan struktur lengkap
  final newMutation = Mutation(
    itemId: widget.docId,
    itemName: widget.itemData.name,
    type: mutationType,  // 'IN' atau 'OUT'
    quantity: jumlah,
    userId: _petugasController.text,
    busName: isBarangKeluar ? _busController.text : null,
    notes: isBarangKeluar ? 'Pengeluaran untuk Bus ${_busController.text}' : 'Pemasukan barang',
    createdAt: DateTime.now(),
  );
  
  // 3. Simpan
  await _databaseService.addMutation(newMutation);
}
```

### ✅ MutationLogPage
```dart
StreamBuilder<List<Mutation>>(
  stream: _databaseService.getMutationsStream(),
  builder: (context, snapshot) {
    final mutations = snapshot.data!;
    
    return ListView.builder(
      itemCount: mutations.length,
      itemBuilder: (context, index) {
        final mutation = mutations[index];
        final type = mutation.type;  // 'IN' atau 'OUT'
        final color = type == 'IN' ? Colors.green : Colors.red;
        
        // TAMPILKAN SEMUA JENIS MUTATIONS
        return Card(
          child: ListTile(
            title: Text(mutation.itemName),
            subtitle: Text("Tipe: $type, Qty: ${mutation.quantity}"),
            trailing: Text(mutation.type == 'IN' ? '📥' : '📤'),
          ),
        );
      },
    );
  },
)
```

---

## 🧪 TESTING CHECKLIST

Gunakan checklist ini untuk memastikan semuanya berfungsi:

### Test 1: Pemasukan Manual
- [ ] Buka halaman Warehouse → Stock
- [ ] Klik detail barang
- [ ] Klik tombol **[+Masuk]**
- [ ] Isi form: Nama Petugas, Jumlah
- [ ] Submit
- [ ] **Verifikasi**: Riwayat Mutasi menampilkan item baru dengan icon 📥 HIJAU

### Test 2: Pengeluaran Manual
- [ ] Buka halaman Warehouse → Stock
- [ ] Klik detail barang
- [ ] Klik tombol **[-Keluar]**
- [ ] Isi form: Nama Petugas, Jumlah, Nomor Bus
- [ ] Submit
- [ ] **Verifikasi**: Riwayat Mutasi menampilkan item baru dengan icon 📤 MERAH

### Test 3: Request & Approve (Keluaran Otomatis)
- [ ] Buka halaman Bus Operator → Request Form
- [ ] Submit request barang
- [ ] Switch ke Warehouse role
- [ ] Buka tab Request Barang
- [ ] Lihat request yang berstatus PENDING
- [ ] Klik **[Setujui]**
- [ ] **Verifikasi**: Riwayat Mutasi menampilkan item baru dengan icon 📤 MERAH
- [ ] **Verifikasi**: Stok barang berkurang sesuai quantity request

### Test 4: Debug Logs
- [ ] Buka Flutter Debug Console
- [ ] Lakukan Test 1-3 di atas
- [ ] **Verifikasi**: Lihat logs:
  - `✓ Mutation berhasil dicatat: ...`
  - `📊 Mutations loaded: X records`
  - Tidak ada error logs

---

## 🐛 DEBUGGING TIPS

Jika riwayat masih tidak tampil:

1. **Cek console logs:**
   ```
   ✓ Mutation berhasil dicatat: ...
   ```
   Jika tidak ada → error saat menyimpan ke Firebase

2. **Cek Firestore di Firebase Console:**
   - Buka collection `mutations`
   - Pastikan ada data dengan field: `itemName`, `type`, `quantity`, `createdAt`

3. **Cek struktur Mutation model:**
   - Field `createdAt` HARUS DateTime
   - Field `type` HARUS 'IN' atau 'OUT'
   - Field `itemName` HARUS non-null

4. **Cek ordering:**
   - Riwayat harus sorted by `createdAt` descending (terbaru di atas)

5. **Cek type string:**
   - Jangan ada spasi atau huruf kapital yang aneh
   - Harus case-sensitive: 'IN' atau 'OUT' (bukan 'in', 'out', 'masuk', 'keluar')

---

## 📝 RINGKASAN PERUBAHAN

| File | Perubahan | Alasan |
|------|-----------|--------|
| `database_service.dart` | ✅ Tambah logging | Debug mutasi |
| `detail_stock_page.dart` | ✅ DatabaseService + Mutation model | Konsistensi data |
| `mutation_log_page.dart` | ✅ Tidak perlu ubah | Sudah benar |
| `request_list_page.dart` | ✅ Tidak perlu ubah | Sudah benar |
| `firestore_service.dart` | ⚠️ Deprecated | Ganti dengan DatabaseService |

---

## 🎯 HASIL YANG DIHARAPKAN

Setelah perbaikan, halaman **Riwayat Mutasi** akan menampilkan:

1. ✅ Semua pemasukan barang (📥 Hijau)
2. ✅ Semua pengeluaran barang manual (📤 Merah)
3. ✅ Semua request yang approved (📤 Merah dengan nama bus)
4. ✅ Diurutkan dari terbaru ke terlama
5. ✅ Setiap item menampilkan: nama barang, jumlah, waktu, tipe, nama bus (jika ada)

---

**Status Perbaikan**: ✅ SELESAI  
**Siap untuk Testing**: YES
