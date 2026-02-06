import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import 'bus_list_page.dart';
import 'request_history_page.dart';

/// Main page untuk BUS OPERATOR role
/// - Tab 1: Lihat daftar bus & request barang
/// - Tab 2: Lihat riwayat request
class BusOperatorHome extends StatefulWidget {
  const BusOperatorHome({super.key});

  @override
  State<BusOperatorHome> createState() => _BusOperatorHomeState();
}

class _BusOperatorHomeState extends State<BusOperatorHome> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const BusListPage(),
    const RequestHistoryPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF8E2428),
        title: Text(
          _currentIndex == 0 ? "Daftar Bus" : "Riwayat Request",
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
            icon: Icon(Icons.directions_bus),
            label: 'Daftar Bus',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat Request',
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
