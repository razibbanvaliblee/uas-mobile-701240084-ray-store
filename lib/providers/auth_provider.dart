
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  static const String _sessionKey = 'logged_in_user_id';

  User? _currentUser;
  bool _isLoading = false;
  bool _isInitializing = true;
  String? _errorMessage;

  AuthProvider() {
    _initializeSession();
  }

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String? get errorMessage => _errorMessage;

  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';

  // Memeriksa sesi ketika aplikasi dibuka.
  Future<void> _initializeSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt(_sessionKey);

      if (userId != null) {
        _currentUser = await _authService.getUserById(userId);

        // Hapus sesi jika akun tidak ditemukan.
        if (_currentUser == null) {
          await prefs.remove(_sessionKey);
        }
      }
    } catch (e) {
      _currentUser = null;
      _errorMessage = 'Gagal memulihkan sesi.';
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  // Registrasi akun baru.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final error = await _authService.register(
        name: name,
        email: email,
        password: password,
      );

      if (error != null) {
        _errorMessage = error;
        return false;
      }

      return true;
    } catch (e) {
      _errorMessage = 'Registrasi gagal: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login akun dan simpan sesi.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.login(
        email: email,
        password: password,
      );

      if (user == null) {
        _errorMessage = 'Email atau password salah.';
        return false;
      }

      _currentUser = user;

      if (user.id != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_sessionKey, user.id!);
      }

      return true;
    } catch (e) {
      _currentUser = null;
      _errorMessage = 'Login gagal: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Memulihkan sesi berdasarkan ID pengguna.
  Future<void> restoreSession(int userId) async {
    try {
      _currentUser = await _authService.getUserById(userId);
    } catch (e) {
      _currentUser = null;
      _errorMessage = 'Gagal memulihkan sesi.';
    }

    notifyListeners();
  }

  // Logout dan hapus sesi tersimpan.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);

    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Membersihkan pesan error.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
