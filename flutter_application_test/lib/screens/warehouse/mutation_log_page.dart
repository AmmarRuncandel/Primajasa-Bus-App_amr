import 'package:flutter/material.dart';
import '../../models/mutation.dart';
import '../../services/database_service.dart';

/// Tab 2: Riwayat mutasi barang (Real-time dari Firestore)
class MutationLogPage extends StatefulWidget {
  const MutationLogPage({super.key});

  @override
  State<MutationLogPage> createState() => _MutationLogPageState();
}

class _MutationLogPageState extends State<MutationLogPage> {
  late final DatabaseService _databaseService = DatabaseService();

  String _getIcon(String type) {
    if (type == 'IN') {
      return "📥";
    } else if (type == 'OUT') {
      return "📤";
    }
    return "📋";
  }

  String _getTypeLabel(String type) {
    if (type == 'IN') {
      return "Pemasukan";
    } else if (type == 'OUT') {
      return "Pengeluaran";
    }
    return "Log";
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Mutation>>(
      stream: _databaseService.getMutationsStream(),
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Error state
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
          );
        }

        // Empty state
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 10),
                const Text(
                  "Belum ada riwayat mutasi",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final mutations = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: mutations.length,
          itemBuilder: (context, index) {
            final mutation = mutations[index];
            final icon = _getIcon(mutation.type);
            final typeLabel = _getTypeLabel(mutation.type);
            final type = mutation.type;
            final color = type == 'IN' ? Colors.green : type == 'OUT' ? Colors.red : Colors.grey;
            final isMasuk = type == 'IN';

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Icon
                    CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.2),
                      child: Text(icon, style: const TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: 12),
                    
                    // Center: Main content (Expanded)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            mutation.itemName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8E2428),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Waktu: ${mutation.createdAt.toString().split('.')[0]}",
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                          // TAMPILKAN NAMA BUS untuk pengeluaran (OUT)
                          if (!isMasuk && mutation.busName != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              "Tujuan: ${mutation.busName}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          if (mutation.notes != null && mutation.notes!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              "Catatan: ${mutation.notes!}",
                              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Right: Status & Quantity
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Chip(
                          label: Text(
                            typeLabel,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                          backgroundColor: color.withValues(alpha: 0.2),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${mutation.quantity} unit",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
