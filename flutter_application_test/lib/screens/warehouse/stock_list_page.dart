import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/item.dart';
import 'detail_stock_page.dart';

/// Tab 1: Daftar stok barang (Real-time dari Firestore)
class StockListPage extends StatefulWidget {
  const StockListPage({super.key});

  @override
  State<StockListPage> createState() => _StockListPageState();
}

class _StockListPageState extends State<StockListPage> {
  late final FirestoreService _firestore = FirestoreService();

  // Map icon untuk setiap item
  IconData _getIconForItem(String name) {
    final lowerName = name.toLowerCase();
    if (lowerName.contains('oli')) return Icons.oil_barrel;
    if (lowerName.contains('rem')) return Icons.car_repair;
    if (lowerName.contains('baut') || lowerName.contains('bolt')) return Icons.build;
    if (lowerName.contains('filter')) return Icons.filter_list;
    if (lowerName.contains('ban') || lowerName.contains('tire')) return Icons.tire_repair;
    return Icons.inventory_2;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _firestore.getItems(),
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
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('Belum ada data barang'),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    // Optional: Buka halaman tambah barang
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Barang'),
                ),
              ],
            ),
          );
        }

        final docs = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final docSnapshot = docs[index];
            final itemData = docSnapshot.data() as Map<String, dynamic>;
            
            final name = itemData['name'] as String? ?? 'Unknown';
            final stock = itemData['stock'] as int? ?? 0;
            final unit = itemData['unit'] as String? ?? 'pcs';
            final minStock = itemData['minStock'] as int?;
            
            final icon = _getIconForItem(name);
            final isLowStock = minStock != null && stock < minStock;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: InkWell(
                onTap: () async {
                  final item = Item(
                    id: docSnapshot.id,
                    name: name,
                    stock: stock,
                    unit: unit,
                    minStock: minStock,
                    createdAt: (itemData['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
                    updatedAt: (itemData['updatedAt'] as dynamic)?.toDate() ?? DateTime.now(),
                  );

                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailStockPage(
                        docId: docSnapshot.id,
                        itemData: item,
                      ),
                    ),
                  );
                  // StreamBuilder akan auto refresh saat data berubah
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isLowStock
                              ? Colors.orange.withValues(alpha: 0.1)
                              : const Color(0xFF8E2428).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          icon,
                          color: isLowStock ? Colors.orange : const Color(0xFF8E2428),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  "Sisa stok: $stock $unit",
                                  style: TextStyle(
                                    color: isLowStock ? Colors.orange : Colors.grey[600],
                                    fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                                if (isLowStock) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      '⚠ Low Stock',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.orange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
