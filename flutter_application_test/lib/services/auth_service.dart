import 'package:firebase_auth/firebase_auth.dart';

/// Service untuk Firebase Authentication
/// Handles login, logout, user session management
class AuthService {
  static final AuthService _instance = AuthService._internal();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  /// Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  /// Get current user UID
  String? get currentUserId => _firebaseAuth.currentUser?.uid;

  /// Check if user logged in
  bool get isLoggedIn => _firebaseAuth.currentUser != null;

  /// Stream untuk listen user auth state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Login dengan Email & Password
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final UserCredential userCredential =
          await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return {
        'success': true,
        'user': userCredential.user,
        'message': 'Login berhasil',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getErrorMessage(e.code),
        'error': e.code,
      };
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      print('Error logout: $e');
    }
  }

  /// Register user baru
  Future<Map<String, dynamic>> register(String email, String password) async {
    try {
      final UserCredential userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      return {
        'success': true,
        'user': userCredential.user,
        'message': 'Register berhasil',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getErrorMessage(e.code),
        'error': e.code,
      };
    }
  }

  /// Reset password
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return {
        'success': true,
        'message': 'Link reset password sudah dikirim ke email',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getErrorMessage(e.code),
      };
    }
  }

  /// Get error message bahasa Indonesia
  String _getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'Email dan sandi salah';
      case 'wrong-password':
        return 'Email dan sandi salah';
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'weak-password':
        return 'Password terlalu mudah';
      case 'invalid-email':
        return 'Email tidak valid';
      case 'user-disabled':
        return 'User telah dinonaktifkan';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan login, coba lagi nanti';
      default:
        return 'Email dan password salah';
    }
  }
}
