
import 'package:flutter/material.dart';

import '../main.dart';
import '../services/auth_service.dart';

class AdminUserScreen extends StatefulWidget {
  const AdminUserScreen({super.key});

  @override
  State<AdminUserScreen> createState() => _AdminUserScreenState();
}

class _AdminUserScreenState extends State<AdminUserScreen> {
  final AuthService _authService = AuthService();

  late Future<List<Map<String, dynamic>>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  void _loadUsers() {
    _usersFuture = _authService.getAllUsers();
  }

  Future<void> _refreshUsers() async {
    setState(() {
      _loadUsers();
    });

    await _usersFuture;
  }

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString());

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return value.toString();
    }
  }

  Future<void> _confirmDelete(
    Map<String, dynamic> user,
  ) async {
    final userId = user['id'] as int;
    final userName = user['name'].toString();
    final userRole = user['role'].toString();

    if (userRole == 'admin') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akun Admin tidak dapat dihapus dari halaman ini.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'Hapus Pengguna?',
            style: TextStyle(color: textWhite),
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus akun $userName? '
            'Tindakan ini tidak dapat dibatalkan.',
            style: const TextStyle(color: mutedText),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await _authService.deleteUser(userId);

      if (!mounted) return;

      setState(() {
        _loadUsers();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Akun $userName berhasil dihapus.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Akun tidak dapat dihapus karena masih memiliki transaksi.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final role = user['role'].toString();
    final isAdmin = role == 'admin';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: primaryBlue.withValues(alpha: 0.15),
                child: Icon(
                  isAdmin ? Icons.admin_panel_settings : Icons.person,
                  color: primaryBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['name'].toString(),
                      style: const TextStyle(
                        color: textWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user['email'].toString(),
                      style: const TextStyle(
                        color: mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isAdmin
                      ? Colors.purple.withValues(alpha: 0.15)
                      : primaryBlue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isAdmin ? 'ADMIN' : 'USER',
                  style: TextStyle(
                    color: isAdmin ? Colors.purpleAccent : primaryBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const Divider(
            color: Colors.white12,
            height: 28,
          ),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: mutedText,
                size: 16,
              ),
              const SizedBox(width: 8),
              const Text(
                'Terdaftar:',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatDate(user['created_at']),
                  style: const TextStyle(
                    color: textWhite,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          if (!isAdmin) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(user),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Pengguna'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: textWhite,
        title: const Text(
          'Data Pengguna',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryBlue,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat data pengguna: ${snapshot.error}',
                style: const TextStyle(color: textWhite),
                textAlign: TextAlign.center,
              ),
            );
          }

          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshUsers,
              child: ListView(
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.people_outline,
                    color: mutedText,
                    size: 60,
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'Belum ada pengguna terdaftar.',
                      style: TextStyle(color: mutedText),
                    ),
                  ),
                ],
              ),
            );
          }

          final userCount = users.where(
            (user) => user['role'] == 'user',
          ).length;

          final adminCount = users.where(
            (user) => user['role'] == 'admin',
          ).length;

          return RefreshIndicator(
            onRefresh: _refreshUsers,
            color: primaryBlue,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'Total Pengguna',
                              style: TextStyle(
                                color: mutedText,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${users.length}',
                              style: const TextStyle(
                                color: textWhite,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 45,
                        color: Colors.white12,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'User',
                              style: TextStyle(
                                color: mutedText,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$userCount',
                              style: const TextStyle(
                                color: primaryBlue,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 45,
                        color: Colors.white12,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'Admin',
                              style: TextStyle(
                                color: mutedText,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$adminCount',
                              style: const TextStyle(
                                color: Colors.purpleAccent,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Daftar Pengguna',
                  style: TextStyle(
                    color: textWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 14),
                ...users.map(_buildUserCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
