import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';

// --- 2. IMPORT HALAMAN TUJUAN (Naik 1 folder lalu masuk ke folder tujuan) ---
// Sesuai gambar: screens/warehouse/warehouse_home.dart
import '../warehouse/warehouse_home.dart'; 

// Sesuai gambar: screens/bus_operator/bus_operator_home.dart
import '../bus_operator/bus_operator_home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  late final AuthService _authService = AuthService();
  late final DatabaseService _database = DatabaseService();

  Future<void> _handleLogin() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text;

    // 1. Validasi: Email dan password kosong
    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Lengkapi email dan password!');
      return;
    }

    // 2. Validasi: Email format (basic check)
    if (!email.contains('@')) {
      _showSnackBar('Email tidak valid');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 3. Login dengan AuthService
      final loginResult = await _authService.login(email, password);

      if (!loginResult['success']) {
        setState(() => _isLoading = false);
        
        // 4. Handle error berdasarkan error code
        final String errorCode = loginResult['error'] ?? '';
        String errorMessage = 'Email dan password salah'; // Default generic
        
        if (errorCode == 'user-not-found' || errorCode == 'wrong-password') {
          errorMessage = 'Email dan sandi salah';
        }
        
        _showSnackBar(errorMessage);
        return;
      }

      // 5. Ambil User ID
      final String? uid = _authService.currentUserId;
      if (uid == null) {
        setState(() => _isLoading = false);
        _showSnackBar('User ID tidak ditemukan!');
        return;
      }

      // 3. Ambil Role dari Firestore
      final String? userRole = await _database.getUserRole(uid);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (userRole == null) {
        _showSnackBar('Role user tidak ditemukan di database! Cek Firestore.');
        return;
      }

      // 4. Navigasi Berdasarkan Role
      if (userRole == 'GUDANG') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const WarehouseHome()),
        );
      } else if (userRole == 'BUS_OPERATOR') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BusOperatorHome()),
        );
      } else {
        _showSnackBar('Role tidak dikenali: $userRole');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Error: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: const Color(0xFF8E2428)),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- UI BAGIAN BAWAH TETAP SAMA ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Image.asset(
                  'assets/logo_login.png',
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => 
                      const Icon(Icons.airport_shuttle, size: 100, color: Color(0xFF8E2428)),
                ),
                const SizedBox(height: 30),

                // Judul
                const Text(
                  'Login',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Primajasa Maintenance Bus',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 30),

                // Email Field
                TextField(
                  controller: _emailController,
                  enabled: !_isLoading,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Password Field
                TextField(
                  controller: _passwordController,
                  enabled: !_isLoading,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () =>
                          setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Login Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8E2428),
                      disabledBackgroundColor: Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}