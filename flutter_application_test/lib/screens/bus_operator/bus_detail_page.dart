import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/bus.dart';
import '../../services/firebase_request_service.dart';

/// Detail bus page - untuk membuat request barang
class BusDetailPage extends StatefulWidget {
  final Bus bus;

  const BusDetailPage({super.key, required this.bus});

  @override
  State<BusDetailPage> createState() => _BusDetailPageState();
}

class _BusDetailPageState extends State<BusDetailPage> {
  final TextEditingController _requesterController = TextEditingController();
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _busNumberController = TextEditingController();
  
  late final FirebaseRequestService _requestService = FirebaseRequestService();
  bool _isLoading = false;

  void _showRequestDialog() {
    _requesterController.clear();
    _itemController.clear();
    _quantityController.clear();
    _busNumberController.clear();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text(
          "Request Barang",
          style: TextStyle(color: Color(0xFF8E2428)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _requesterController,
                decoration: const InputDecoration(
                  labelText: "Nama Requester",
                  hintText: "ex: Anton (QC)",
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _itemController,
                decoration: const InputDecoration(
                  labelText: "Nama Barang",
                  hintText: "ex: Oli Mesin",
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: "Jumlah",
                  hintText: "ex: 5",
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _busNumberController,
                decoration: const InputDecoration(
                  labelText: "Nomor Bus",
                  hintText: "ex: 001",
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8E2428),
              disabledBackgroundColor: Colors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: _isLoading ? null : _submitRequest,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    "Request",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitRequest() async {
    // Validasi
    if (_requesterController.text.isEmpty ||
        _itemController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _busNumberController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lengkapi semua field!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Simpan ke Firebase Firestore dengan busNumber
      final success = await _requestService.addRequest(
        widget.bus.id,
        _itemController.text,
        int.parse(_quantityController.text),
        _requesterController.text,
        busNumber: _busNumberController.text,
      );
      
      // Log nomor bus untuk debugging
      print('📋 Request dengan nomor bus: ${_busNumberController.text}');

      if (!mounted) return;

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✓ Request berhasil dikirim ke Gudang!"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error: Gagal mengirim request"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Request Barang"),
        backgroundColor: const Color(0xFF8E2428),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Bus Info Card
            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF8E2428).withValues(alpha: 0.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.directions_bus_filled,
                    size: 64,
                    color: Color(0xFF8E2428),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "NOMOR BUS",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    widget.bus.number,
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8E2428),
                    ),
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.map, color: Colors.grey, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.bus.route,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Request Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8E2428),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                label: const Text(
                  "REQUEST BARANG",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                onPressed: _showRequestDialog,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Lengkapi form untuk membuat request barang ke gudang",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _requesterController.dispose();
    _itemController.dispose();
    _quantityController.dispose();
    super.dispose();
  }
}
