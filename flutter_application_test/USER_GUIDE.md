# PANDUAN PENGGUNAAN - Flutter Application Test
## Aplikasi Manajemen Stok Barang - Primajasa Maintenance Bus

---

## 📋 Daftar Isi
1. [Instalasi & Setup](#instalasi--setup)
2. [Cara Menggunakan](#cara-menggunakan)
3. [Fitur Utama](#fitur-utama)
4. [Troubleshooting](#troubleshooting)

---

## Instalasi & Setup

### Prerequisites
- Flutter SDK 3.10.4+ ([Download](https://flutter.dev))
- Dart 3.10.4+
- Android SDK atau iOS SDK (sesuai platform target)

### Langkah Setup

```bash
# 1. Clone / Copy project ke folder
cd path/to/flutter_application_test

# 2. Install dependencies
flutter pub get

# 3. Run aplikasi di emulator/device
flutter run

# 4. Build APK (Android)
flutter build apk --release

# 5. Build untuk iOS
flutter build ios --release
```

---

## Cara Menggunakan

### 1️⃣ Splash Screen (3 detik)
- Tampilan pertama dengan logo dan nama aplikasi
- Otomatis pindah ke halaman login setelah 3 detik

### 2️⃣ Login Page
```
Username: Bisa apa saja (misal: admin, user, dll)
Password: Bisa apa saja
```
- **Validasi**: Username dan Password wajib diisi
- **Catatan**: Saat ini authentication bersifat mock (tidak ada backend)
- Klik tombol **"Login"** untuk masuk ke aplikasi

### 3️⃣ Main App - Halaman Stok Barang (Tab 1)

**Fitur:**
- Daftar barang dengan ikon dan stok real-time
- Klik setiap item untuk melihat detail

#### Detail Barang - Pengeluaran Barang (Tombol Merah)
```
Input Form:
- Nama Petugas Jaga: [text field]
- Banyak Barang: [angka]
- Nomer Bus (Penerima): [text field]

Logika:
✓ Cek stok cukup atau tidak
✓ Kurangi stok dari database
✓ Catat di riwayat: "Petugas X mengurangi Barang Y sebanyak Z untuk bus A"
```

#### Detail Barang - Pemasukan Barang (Tombol Hijau)
```
Input Form:
- Nama Petugas Jaga: [text field]
- Banyak Barang: [angka]

Logika:
✓ Tambah stok ke database
✓ Catat di riwayat: "Petugas X menambahkan Barang Y sebanyak Z"
```

### 4️⃣ Riwayat Mutasi (Tab 2)

**Fitur:**
- List riwayat perubahan stok dalam format kalimat
- Riwayat terbaru di bagian atas
- Jika belum ada riwayat, tampil pesan "Belum ada riwayat mutasi"

### 5️⃣ Logout

**Cara:**
- Klik ikon **"Logout"** di pojok kanan atas
- Klik "Keluar" untuk potifikasi
- Kembali ke halaman Login

---

## Fitur Utama

### ✅ Inventory Management
- Lihat stok barang real-time
- Input pengeluaran barang (-stok)
- Input pemasukan barang (+stok)

### ✅ Tracking & History
- Riwayat lengkap setiap mutasi
- Format kalimat yang mudah dibaca
- Trace siapa, berapa, dan untuk apa

### ✅ Data Validation
- Validasi input wajib (tidak boleh kosong)
- Cek stok mencukupi sebelum pengeluaran
- Notifikasi sukses/error yang jelas

### ✅ Responsive Design
- Material Design 3
- Kompatibel Android & iOS
- Layout mobile-first

---

## Troubleshooting

### ❌ Aplikasi crash saat login
**Solusi:**
```bash
flutter clean
flutter pub get
flutter run
```

### ❌ APK tidak bisa install
**Solusi:**
- Uninstall versi lama terlebih dahulu
- Pastikan Android 5.0+ (API level 21)
- Build ulang dengan: `flutter build apk --release`

### ❌ Tombol tidak merespons
**Solusi:**
- Hot reload: `r` di terminal
- Hot restart: `R` di terminal
- Full restart: Stop dan `flutter run` ulang

### ❌ Import error / Undefined reference
**Solusi:**
```bash
flutter pub get
flutter pub upgrade
flutter clean
flutter run
```

### ❌ Build failed karena gradle
**Solusi:**
```bash
# Android
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

---

## Data Dummy

Aplikasi sudah terisi data dummy barang:
- 🛢️ **Oli Mesin** - 24 unit
- 🔧 **Kampas Rem** - 15 unit  
- ⚙️ **Baut 10** - 150 unit
- ⚙️ **Baut 12** - 85 unit
- ⚙️ **Baut 15** - 40 unit

Setiap transaksi akan mengubah stok ini secara real-time.

---

## Struktur File

```
lib/
├── main.dart                 # Entry point app
└── screens/
    ├── splash_screen.dart    # Splash (3 detik)
    └── login_screen.dart     # Login page + Semua halaman utama
```

---

## Tips & Tricks

💡 **Stok Terbatas?**
- Jika stok tinggal sedikit, gunakan "Masuk" untuk menambah stok
- Riwayat akan tercatat otomatis

💡 **Lupa Nama Petugas?**
- Gunakan nama singkat atau nomor
- Contoh: "Andi", "Pak Budi", "Op1", "Op2"

💡 **Cek Riwayat Lengkap?**
- Klik Tab 2 "Riwayat Mutasi"
- Scroll ke atas untuk melihat history terbaru

---

## Support & Feedback

- **Report Bug**: [GitHub Issues](https://github.com)
- **Feature Request**: Hubungi dev team
- **Documentation**: Baca BUG_FIXES_REPORT.md

---

**Versi**: 1.0.0  
**Last Updated**: 20 Januari 2026  
**Status**: ✅ Production Ready
