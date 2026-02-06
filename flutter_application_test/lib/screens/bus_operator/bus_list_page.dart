import 'package:flutter/material.dart';
import '../../models/bus.dart';
import 'bus_detail_page.dart';

/// Tab 1: Daftar bus dengan search
/// Nantinya data bus akan dari Firebase
class BusListPage extends StatefulWidget {
  const BusListPage({super.key});

  @override
  State<BusListPage> createState() => _BusListPageState();
}

class _BusListPageState extends State<BusListPage> {
  final TextEditingController _searchController = TextEditingController();
  
  // TODO: Nanti ganti dengan stream dari Firebase
  late List<Bus> _allBuses;
  List<Bus> _filteredBuses = [];

  @override
  void initState() {
    super.initState();
    _initializeBuses();
  }

  /// Load buses dari database (Firebase)
  void _initializeBuses() {
    // TODO: Query dari Firebase
    // Sementara pakai dummy data untuk testing UI
    _allBuses = [
      Bus(id: '1', number: '001', route: 'Tasikmalaya - Jakarta'),
      Bus(id: '2', number: '002', route: 'Tasikmalaya - Bandung'),
      Bus(id: '3', number: '003', route: 'Tasikmalaya - Jakarta'),
      Bus(id: '4', number: '004', route: 'Tasikmalaya - Surabaya'),
      Bus(id: '5', number: '005', route: 'Tasikmalaya - Bandung'),
      Bus(id: '6', number: '006', route: 'Tasikmalaya - Semarang'),
      Bus(id: '7', number: '007', route: 'Tasikmalaya - Yogyakarta'),
      Bus(id: '8', number: '008', route: 'Tasikmalaya - Jakarta'),
      Bus(id: '9', number: '009', route: 'Tasikmalaya - Bandung'),
      Bus(id: '10', number: '010', route: 'Tasikmalaya - Surabaya'),
    ];
    _filteredBuses = _allBuses;
  }

  void _runFilter(String keyword) {
    List<Bus> results = keyword.isEmpty
        ? _allBuses
        : _allBuses.where((bus) => bus.number.contains(keyword)).toList();
    
    setState(() {
      _filteredBuses = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search bar
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF8E2428),
          child: TextField(
            controller: _searchController,
            onChanged: _runFilter,
            decoration: InputDecoration(
              hintText: "Cari nomor bus (ex: 005)",
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.search, color: Color(0xFF8E2428)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),
        
        // Bus list
        Expanded(
          child: _filteredBuses.isEmpty
              ? const Center(child: Text("Bus tidak ditemukan"))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _filteredBuses.length,
                  itemBuilder: (context, index) {
                    final bus = _filteredBuses[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BusDetailPage(bus: bus),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8E2428).withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.directions_bus,
                                  color: Color(0xFF8E2428),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Bus ${bus.number}",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      bus.route,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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
                ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
