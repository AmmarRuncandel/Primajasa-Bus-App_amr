import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/item.dart';
import '../../models/mutation.dart';
import '../../services/database_service.dart';

/// Detail halaman untuk edit stok & input transaksi (Real-time Firebase)
class DetailStockPage extends StatefulWidget {
  final String docId;
  final Item itemData;

  const DetailStockPage({
    super.key,
    required this.docId,
    required this.itemData,
  });

  @override
  State<DetailStockPage> createState() => _DetailStockPageState();
}

class _DetailStockPageState extends State<DetailStockPage> {
  final TextEditingController _petugasController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();
  final TextEditingController _busController = TextEditingController();
  
  late final DatabaseService _databaseService = DatabaseService();
  bool _isLoading = false;

  void _showTransactionDialog(bool isBarangKeluar) {
    _petugasController.clear();
    _jumlahController.clear();
    _busController.clear();

    String typeLabel = isBarangKeluar ? "Pengeluaran Barang (-)" : "Pemasukan Barang (+)";
    Color typeColor = isBarangKeluar ? Colors.red : Colors.green;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(typeLabel, style: TextStyle(color: typeColor)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _petugasController,
                  decoration: const InputDecoration(labelText: "Nama Petugas Jaga"),
                ),
                TextField(
                  controller: _jumlahController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: "Banyak Barang"),
                ),
                if (isBarangKeluar)
                  TextField(
                    controller: _busController,
                    decoration: const InputDecoration(labelText: "Nomer Bus (Penerima)"),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: typeColor),
              onPressed: () => _processTransaction(isBarangKeluar),
              child: const Text("Simpan", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _processTransaction(bool isBarangKeluar) async {
    // Validasi input
    if (_petugasController.text.isEmpty || _jumlahController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Mohon isi data wajib!")));
      return;
    }

    if (isBarangKeluar && _busController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Nomer Bus wajib diisi untuk pengeluaran!")));
      return;
    }

    int jumlah = int.parse(_jumlahController.text);

    // Validasi stok
    if (isBarangKeluar && widget.itemData.stock < jumlah) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Stok tidak mencukupi!")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Hitung stok baru
      int newStock = isBarangKeluar
          ? widget.itemData.stock - jumlah
          : widget.itemData.stock + jumlah;

      // 1. Update stok di items collection
      await _databaseService.updateItemStock(widget.docId, newStock);

      // 2. Buat mutation record dengan struktur lengkap
      String mutationType = isBarangKeluar ? 'OUT' : 'IN';
      
      final newMutation = Mutation(
        itemId: widget.docId,
        itemName: widget.itemData.name,
        type: mutationType,
        quantity: jumlah,
        userId: _petugasController.text,  // Nama petugas
        busName: isBarangKeluar ? _busController.text : null,
        notes: isBarangKeluar 
            ? 'Pengeluaran untuk Bus ${_busController.text}' 
            : 'Pemasukan barang',
        createdAt: DateTime.now(),
      );

      // 3. Simpan mutation
      await _databaseService.addMutation(newMutation);

      if (!mounted) return;

      // Close dialog
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "✓ Data berhasil disimpan! Stok sekarang: $newStock ${widget.itemData.unit}",
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      // Kembali ke halaman sebelumnya setelah 1 detik
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.pop(context);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detail ${widget.itemData.name}"),
        backgroundColor: const Color(0xFF8E2428),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.inventory_2,
                size: 80,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 30),
            Text(
              widget.itemData.name,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Total Stok Tersedia:",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Text(
              "${widget.itemData.stock}",
              style: const TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8E2428),
              ),
            ),
            Text(widget.itemData.unit),
            
            // Low stock warning
            if (widget.itemData.isLowStock())
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    border: Border.all(color: Colors.orange),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Stok rendah! Minimum: ${widget.itemData.minStock} ${widget.itemData.unit}",
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  Icons.remove,
                  "Keluar",
                  Colors.red[100]!,
                  Colors.red,
                  true,
                ),
                _buildActionButton(
                  Icons.add,
                  "Masuk",
                  Colors.green[100]!,
                  Colors.green,
                  false,
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    Color bgColor,
    Color iconColor,
    bool isKeluar,
  ) {
    return Column(
      children: [
        GestureDetector(
          onTap: _isLoading ? null : () => _showTransactionDialog(isKeluar),
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: _isLoading ? Colors.grey[300] : bgColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(icon, color: iconColor, size: 30),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  void dispose() {
    _petugasController.dispose();
    _jumlahController.dispose();
    _busController.dispose();
    super.dispose();
  }
}
