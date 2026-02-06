import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/bus_request.dart';
import '../../services/database_service.dart'; // Gunakan DatabaseService yang lengkap

class RequestListPage extends StatefulWidget {
  const RequestListPage({super.key});

  @override
  State<RequestListPage> createState() => _RequestListPageState();
}

class _RequestListPageState extends State<RequestListPage> {
  // Gunakan DatabaseService, bukan FirebaseRequestService lagi
  final DatabaseService _databaseService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BusRequest>>(
      // Panggil stream dari DatabaseService
      stream: _databaseService.getRequestsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.request_quote, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 12),
                const Text("Belum ada request barang", style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        final requests = snapshot.data!;

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return _buildRequestCard(request);
            },
          ),
        );
      },
    );
  }

  Widget _buildRequestCard(BusRequest request) {
    Color statusColor = _getStatusColor(request.status);
    String statusLabel = _getStatusLabel(request.status);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Bus ${request.busNumber.isNotEmpty ? request.busNumber : 'No. ?'}',
                    style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF8E2428),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.2), // Fix Deprecated
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Details
            _buildDetailRow('Nama Barang', request.itemName),
            _buildDetailRow('Jumlah', '${request.quantity} unit'),
            _buildDetailRow('Di-request oleh', request.requestedBy),
            _buildDetailRow(
              'Tanggal',
              '${request.createdAt.day}/${request.createdAt.month}/${request.createdAt.year}',
            ),

            if (request.notes != null && request.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildDetailRow('Catatan', request.notes!),
            ],

            // Action Buttons (Only for PENDING)
            if (request.status == 'PENDING') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Tolak'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red[400], foregroundColor: Colors.white),
                      onPressed: () => _showRejectDialog(request),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Setujui'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8E2428), foregroundColor: Colors.white),
                      onPressed: () => _showApproveDialog(request),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // --- HELPER METHODS (DITAMBAHKAN AGAR TIDAK ERROR) ---
  
  Color _getStatusColor(String status) {
    switch (status) {
      case 'APPROVED': return Colors.green;
      case 'REJECTED': return Colors.red;
      default: return Colors.orange;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'APPROVED': return 'DISETUJUI';
      case 'REJECTED': return 'DITOLAK';
      default: return 'MENUNGGU';
    }
  }

  // --- DIALOGS (MENGGUNAKAN DatabaseService) ---

  void _showApproveDialog(BusRequest request) {
    final TextEditingController notesController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Setujui Request'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Ambil ID Petugas Gudang yang sedang login
              final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'Unknown';
              // Panggil DatabaseService dengan approverId
              await _databaseService.updateRequestStatus(
                request.id,
                'APPROVED',
                notesController.text,
                currentUserId
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request Disetujui & Stok Terupdate!')));
              }
            },
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BusRequest request) {
    final TextEditingController notesController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak Request'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(labelText: 'Alasan Penolakan'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              // Ambil ID Petugas Gudang yang sedang login
              final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'Unknown';
              // Panggil DatabaseService dengan approverId
              await _databaseService.updateRequestStatus(
                request.id,
                'REJECTED',
                notesController.text,
                currentUserId
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request Ditolak')));
              }
            },
            child: const Text('Tolak', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}