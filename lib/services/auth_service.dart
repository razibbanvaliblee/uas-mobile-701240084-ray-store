
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../models/user.dart';
import 'database_helper.dart';

class AuthService {
  final DatabaseHelper _database = DatabaseHelper.instance;

  // Membuat salt acak untuk setiap akun.
  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    );
    return base64Encode(bytes);
  }

  // Hash password menggunakan PBKDF2-HMAC-SHA256.
  String _hashPassword(String password, String salt) {
    const iterations = 120000;
    const keyLength = 32;

    final hmac = Hmac(
      sha256,
      utf8.encode(salt),
    );

    final passwordBytes = utf8.encode(password);
    final block = [0, 0, 0, 1];

    var u = hmac.convert([
      ...passwordBytes,
      ...block,
    ]).bytes;

    final result = List<int>.from(u);

    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;

      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }

    return base64Encode(result.sublist(0, keyLength));
  }

  // Registrasi pengguna.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await _database.database;

    final existingUser = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );

    if (existingUser.isNotEmpty) {
      return 'Email sudah terdaftar.';
    }

    final salt = _generateSalt();
    final passwordHash = _hashPassword(password, salt);

    await db.insert('users', {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password_hash': passwordHash,
      'password_salt': salt,
      'role': 'user',
      'created_at': DateTime.now().toIso8601String(),
    });

    return null;
  }

  // Login pengguna.
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    final db = await _database.database;

    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (result.isEmpty) return null;

    final user = User.fromMap(result.first);
    final inputHash = _hashPassword(
      password,
      user.passwordSalt,
    );

    if (inputHash != user.passwordHash) {
      return null;
    }

    return user;
  }

  // Mengambil pengguna berdasarkan ID.
  Future<User?> getUserById(int id) async {
    final db = await _database.database;

    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return User.fromMap(result.first);
  }

  // Mengubah role pengguna.
  Future<void> updateUserRole({
    required String email,
    required String role,
  }) async {
    final db = await _database.database;

    await db.update(
      'users',
      {'role': role},
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
  }

  // Mengatur akun menjadi Admin.
  Future<void> promoteToAdmin() async {
    await updateUserRole(
      email: 'razib2411@gmail.com',
      role: 'admin',
    );
  }

  // Mengambil seluruh data pengguna.
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await _database.database;

    return await db.query(
      'users',
      columns: [
        'id',
        'name',
        'email',
        'role',
        'created_at',
      ],
      orderBy: 'created_at DESC',
    );
  }

  // Menghapus akun pengguna berdasarkan ID.
  Future<void> deleteUser(int userId) async {
    final db = await _database.database;

    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
}
