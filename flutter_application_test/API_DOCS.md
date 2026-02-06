# 🔧 Dokumentasi API & Struktur Kode

---

## 📋 Table of Contents
1. [Class Reference](#class-reference)
2. [Data Models](#data-models)
3. [Navigation Flow](#navigation-flow)
4. [State Management](#state-management)
5. [Best Practices](#best-practices)

---

## Class Reference

### 1. SplashScreen
**File**: `lib/screens/splash_screen.dart`

**Deskripsi**: Menampilkan splash screen selama 3 detik sebelum navigasi ke LoginPage.

**Properties**:
```dart
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
}
```

**Methods**:
- `initState()` - Timer 3 detik untuk navigasi otomatis
- `build(context)` - Render UI dengan logo dan teks

**Usage**:
```dart
// Di main.dart
home: const SplashScreen(),
```

---

### 2. LoginPage
**File**: `lib/screens/login_screen.dart`

**Deskripsi**: Form login dengan validasi username & password.

**Properties**:
```dart
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
}
```

**Key Features**:
- ✅ Text field untuk username & password
- ✅ Toggle visibility password
- ✅ Validasi input wajib
- ✅ Button login dengan navigasi ke MyHomePage

**Usage**:
```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const LoginPage()),
);
```

---

### 3. DataSimpanan (Static Database)
**File**: `lib/screens/login_screen.dart`

**Deskripsi**: Mock database statis untuk menyimpan data stok & riwayat.

```dart
class DataSimpanan {
  // Data Stok Barang
  static List<Map<String, dynamic>> items = [
    {'name': 'Oli Mesin', 'stock': 24, 'icon': Icons.oil_barrel},
    {'name': 'Kampas Rem', 'stock': 15, 'icon': Icons.car_repair},
    {'name': 'Baut 10', 'stock': 150, 'icon': Icons.build},
    {'name': 'Baut 12', 'stock': 85, 'icon': Icons.build},
    {'name': 'Baut 15', 'stock': 40, 'icon': Icons.build},
  ];

  // Data Riwayat Mutasi (Log)
  static List<String> historyLogs = [];

  // Fungsi menambah history
  static void addLog(String log) {
    historyLogs.insert(0, log);  // Tambah di index 0 (terbaru di atas)
  }
}
```

**Methods**:
- `addLog(String log)` - Tambah entry riwayat baru

**Data Structure**:
```
items: [
  {
    'name': String,      // Nama barang
    'stock': int,        // Jumlah stok
    'icon': IconData,    // Icon untuk tampilan
  },
  ...
]

historyLogs: [
  "Petugas A mengurangi Oli Mesin sebanyak 5 untuk bus 123",
  "Petugas B menambahkan Kampas Rem sebanyak 10",
  ...
]
```

---

### 4. MyHomePage
**File**: `lib/screens/login_screen.dart`

**Deskripsi**: Main app dengan bottom navigation bar (2 tab).

```dart
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _currentIndex = 0;  // 0 = Stok, 1 = Riwayat
  final List<Widget> _pages = [
    const StockListPage(),   // Tab 1
    const MutationLogPage(), // Tab 2
  ];
}
```

**Features**:
- ✅ AppBar dengan logout button
- ✅ Bottom Navigation Bar untuk switch tab
- ✅ Dynamic title sesuai tab aktif
- ✅ Logout dialog confirmation

**Methods**:
- `_showLogoutDialog(context)` - Tampil confirmation dialog logout

**Layout**:
```
┌─────────────────────┐
│ AppBar (dengan logo)│
├─────────────────────┤
│                     │
│   _pages[_currentIndex]
│  (StockListPage     │
│   atau              │
│   MutationLogPage)  │
│                     │
├─────────────────────┤
│ BottomNavigationBar │
│ [Stok | Riwayat]   │
└─────────────────────┘
```

---

### 5. StockListPage
**File**: `lib/screens/login_screen.dart`

**Deskripsi**: Menampilkan list semua barang dengan stok real-time.

```dart
class StockListPage extends StatefulWidget {
  const StockListPage({super.key});

  @override
  State<StockListPage> createState() => _StockListPageState();
}

class _StockListPageState extends State<StockListPage> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: DataSimpanan.items.length,
      itemBuilder: (context, index) { ... }
    );
  }
}
```

**Features**:
- ✅ ListView builder dengan item cards
- ✅ Setiap item bisa diklik untuk detail
- ✅ Tampil icon, nama barang, dan stok
- ✅ Indicator panah untuk hint klik
- ✅ Auto-refresh saat kembali dari detail

**Item Card UI**:
```
┌──────────────────────────────┐
│ [Icon]  Nama Barang         │
│         Sisa stok: XX        │  ───► (clickable)
│                           ▶  │
└──────────────────────────────┘
```

---

### 6. MutationLogPage
**File**: `lib/screens/login_screen.dart`

**Deskripsi**: Menampilkan riwayat perubahan stok dalam format kalimat.

```dart
class MutationLogPage extends StatelessWidget {
  const MutationLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (DataSimpanan.historyLogs.isEmpty) {
      return Center(
        child: Text("Belum ada riwayat mutasi"),
      );
    }
    return ListView.builder(
      itemCount: DataSimpanan.historyLogs.length,
      itemBuilder: (context, index) { ... }
    );
  }
}
```

**Features**:
- ✅ List riwayat dengan newest di atas
- ✅ Empty state message
- ✅ Circular avatar dengan icon artikel
- ✅ Text riwayat dalam format kalimat natural

**Entry Format**:
```
Pengeluaran: "Petugas X mengurangi Barang Y sebanyak Z untuk kebutuhan bus B"
Pemasukan:   "Petugas X menambahkan Barang Y sebanyak Z"
```

---

### 7. DetailStockPage
**File**: `lib/screens/login_screen.dart`

**Deskripsi**: Menampilkan detail barang dan form input transaksi.

```dart
class DetailStockPage extends StatefulWidget {
  final int itemIndex;

  const DetailStockPage({super.key, required this.itemIndex});

  @override
  State<DetailStockPage> createState() => _DetailStockPageState();
}

class _DetailStockPageState extends State<DetailStockPage> {
  final TextEditingController _petugasController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();
  final TextEditingController _busController = TextEditingController();
}
```

**Key Methods**:

#### `_showTransactionDialog(bool isBarangKeluar)`
Menampilkan dialog form input transaksi.

**Parameters**:
- `isBarangKeluar` - true untuk pengeluaran, false untuk pemasukan

**Form Fields**:
```
Selalu muncul:
- Nama Petugas Jaga (TextField)
- Banyak Barang (TextField numeric only)

Hanya saat Barang Keluar:
- Nomer Bus/Penerima (TextField)
```

#### `_processTransaction(bool isBarangKeluar)`
Memproses input dan update database.

**Logika**:
```dart
1. Validasi Input
   - Cek field required
   - Cek nomor bus (hanya jika keluar)

2. Ambil Data
   - Petugas name
   - Jumlah barang (convert ke int)
   - Nama barang
   - Nomor bus (jika ada)

3. Update Stok
   if (isBarangKeluar) {
     - Cek stok cukup
     - Kurangi stok
     - Format log: "Petugas X mengurangi Y sebanyak Z untuk bus B"
   } else {
     - Tambah stok
     - Format log: "Petugas X menambahkan Y sebanyak Z"
   }

4. Notifikasi
   - Tutup dialog
   - Tampil success snackbar dengan stok baru
```

**Error Handling**:
```dart
// Stok tidak cukup
if (currentStock < amount) {
  showSnackBar("Stok tidak mencukupi!");
  return;
}

// Input kosong
if (fields are empty) {
  showSnackBar("Mohon isi data wajib!");
  return;
}
```

---

## Data Models

### Item Model
```dart
Map<String, dynamic> {
  'name': String,      // Nama barang
  'stock': int,        // Jumlah stok
  'icon': IconData,    // Icon Material
}
```

### History Log Model
```dart
String // Format kalimat natural:
// "Petugas A mengurangi Oli Mesin sebanyak 5 untuk bus 123"
// "Petugas B menambahkan Kampas Rem sebanyak 10"
```

---

## Navigation Flow

### Push (Tanpa Replace)
```dart
// DetailStockPage dari StockListPage
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => DetailStockPage(itemIndex: index),
  ),
);
// User bisa back dengan back button
```

### PushReplacement
```dart
// Login -> HomePage
Navigator.pushReplacement(
  context,
  MaterialPageRoute(builder: (context) => const MyHomePage(title: 'Stock')),
);
// Back button tidak bisa kembali ke login
```

### Navigation Map
```
SplashScreen
    ↓ (auto after 3s)
LoginPage
    ↓ (push)
MyHomePage (main app)
    ├─ StockListPage
    │  ├─ DetailStockPage (push)
    │  │  ├─ Dialog: Transaksi Keluar
    │  │  └─ Dialog: Transaksi Masuk
    │  └─ Back to StockListPage
    │
    └─ MutationLogPage
        └─ (readonly, no nav)

Logout (pushReplacement -> LoginPage)
```

---

## State Management

### Current Approach: StatefulWidget + setState()

**Advantages**:
- ✅ Simple untuk aplikasi kecil-medium
- ✅ Mudah dipelajari
- ✅ Built-in Flutter

**Implementation**:
```dart
// Trigger refresh saat kembali dari detail
await Navigator.push(...);
setState(() {});  // Refresh UI

// Update stok & history
setState(() {
  DataSimpanan.items[index]['stock'] -= amount;
  DataSimpanan.addLog(logMessage);
});
```

### Upgrade Untuk Production (Future)
- Gunakan **Provider** package untuk global state
- Atau **BLoC** pattern untuk complex state
- Atau **GetX** untuk simplicity

---

## Best Practices

### ✅ Do's

1. **Validasi Input Sebelum Proses**
   ```dart
   if (controller.text.isEmpty) {
     showError("Field tidak boleh kosong");
     return;
   }
   ```

2. **Gunakan TextEditingController.dispose()**
   ```dart
   @override
   void dispose() {
     _controller.dispose();
     super.dispose();
   }
   ```

3. **Feedback User yang Jelas**
   ```dart
   ScaffoldMessenger.of(context).showSnackBar(
     SnackBar(content: Text("Sukses!"), backgroundColor: Colors.green),
   );
   ```

4. **Async Navigation untuk Refresh**
   ```dart
   await Navigator.push(...);
   setState(() {});  // Refresh after back
   ```

### ❌ Don'ts

1. **Jangan Hardcode String**
   ```dart
   // ❌ AVOID
   Text("Logout");
   
   // ✅ PREFER
   const String logoutLabel = "Logout";
   Text(logoutLabel);
   ```

2. **Jangan Skip Validation**
   ```dart
   // ❌ AVOID
   int amount = int.parse(input);  // Crash jika input invalid
   
   // ✅ PREFER
   int? amount = int.tryParse(input);
   if (amount == null) {
     showError("Input harus angka!");
     return;
   }
   ```

3. **Jangan Block Main Thread**
   ```dart
   // ❌ AVOID
   Thread.sleep(3000);  // App frozen
   
   // ✅ PREFER
   await Future.delayed(Duration(seconds: 3));
   ```

---

## Tips Debugging

### Hot Reload
```bash
# Terminal
r  # Hot reload
R  # Hot restart
q  # Quit
```

### Print Debugging
```dart
print('Debug: itemIndex = $itemIndex');
debugPrint('Stock: ${item['stock']}');
```

### Flutter DevTools
```bash
flutter pub global activate devtools
devtools
```

### Breakpoint Debugging
```dart
// Set breakpoint dengan tap di gutter kiri
// F5 to debug, F9 to continue
```

---

## Migration Guide (Ke Database Real)

### Dari DataSimpanan (Static) ke SQLite

**Before** (Current):
```dart
class DataSimpanan {
  static List<Map<String, dynamic>> items = [...];
  static List<String> historyLogs = [];
}

// Usage
DataSimpanan.items[0]['stock'] = 10;
DataSimpanan.addLog("...");
```

**After** (SQLite):
```dart
class DatabaseService {
  late Database _db;
  
  Future<List<Item>> getItems() async {
    return await _db.query('items');
  }
  
  Future<void> updateStock(int itemId, int newStock) async {
    await _db.update('items', {'stock': newStock});
  }
  
  Future<void> addLog(String log) async {
    await _db.insert('history', {'log': log});
  }
}
```

**Migration Steps**:
1. Add `sqflite` package ke pubspec.yaml
2. Create DatabaseService class
3. Replace DataSimpanan.items dengan await getItems()
4. Replace setState() dengan async/await
5. Implement connection pooling & error handling

---

## Performance Tips

1. **Image Optimization**
   - Compress logo assets
   - Use proper image formats (WebP untuk web)

2. **Build Optimization**
   ```bash
   flutter build apk --release --split-per-abi
   flutter build apk --release --obfuscate --split-debug-info
   ```

3. **Widget Optimization**
   - Gunakan `const` constructor
   - Minimize rebuilds dengan const widget
   - Use `ListView.builder` untuk long lists

---

**Dokumentasi Last Updated**: 20 Januari 2026  
**Author**: Dev Team  
**Version**: 1.0.0
