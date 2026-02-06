import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import 'stock_list_page.dart';
import 'mutation_log_page.dart';
import 'request_list_page.dart';

/// Main warehouse home page untuk GUDANG role
/// - Tab 1: Daftar stok barang
/// - Tab 2: Riwayat mutasi barang
/// - Tab 3: Request dari Bus Operators
class WarehouseHome extends StatefulWidget {
  const WarehouseHome({super.key});

  @override
  State<WarehouseHome> createState() => _WarehouseHomeState();
}

class _WarehouseHomeState extends State<WarehouseHome> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const StockListPage(),
    const MutationLogPage(),
    const RequestListPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF8E2428),
        title: Text(
          _currentIndex == 0
              ? "Info Stock Barang"
              : _currentIndex == 1
                  ? "Riwayat Mutasi"
                  : "Request Barang",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF8E2428),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Stok Barang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_edu),
            label: 'Riwayat Mutasi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.request_quote),
            label: 'Request',
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Keluar dari akun?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
            child: const Text("Keluar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
