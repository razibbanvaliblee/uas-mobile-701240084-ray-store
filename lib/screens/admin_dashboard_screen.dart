import 'admin_product_screen.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'admin_transaction_screen.dart';
import 'admin_user_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
  backgroundColor: bgColor,
  title: const Text(
    'Dashboard Admin',
    style: TextStyle(
      color: textWhite,
      fontWeight: FontWeight.bold,
    ),
  ),
  actions: [
    IconButton(
      tooltip: 'Logout',
      icon: const Icon(Icons.logout, color: Colors.redAccent),
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: cardColor,
            title: const Text(
              'Konfirmasi Logout',
              style: TextStyle(color: textWhite),
            ),
            content: const Text(
              'Apakah kamu yakin ingin keluar dari akun Admin?',
              style: TextStyle(color: mutedText),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
        );

        if (confirm == true && context.mounted) {
          await context.read<AuthProvider>().logout();
        }
      },
    ),
  ],
),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selamat Datang, Admin!',
              style: TextStyle(
                color: textWhite,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Kelola aktivitas toko RAY STORE.',
              style: TextStyle(color: mutedText),
            ),
            const SizedBox(height: 25),

          _adminMenu(
             icon: Icons.inventory_2_outlined,
               title: 'Kelola Produk',
              description: 'Tambah, ubah, dan hapus produk.',
              onTap: () {
                 Navigator.push(
                  context,
                   MaterialPageRoute(
                  builder: (context) => const AdminProductScreen(),
                   ),
                 );
               },
              ),

            const SizedBox(height: 15),

            _adminMenu(
              icon: Icons.receipt_long_outlined,
              title: 'Kelola Transaksi',
              description: 'Lihat dan kelola pesanan pengguna.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminTransactionScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            _adminMenu(
              icon: Icons.people_outline,
              title: 'Data Pengguna',
              description: 'Lihat daftar pengguna terdaftar.',
             onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AdminUserScreen(),
    ),
  );
},
            ),
          ],
        ),
      ),
    );
  }

  Widget _adminMenu({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      color: cardColor,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(
          icon,
          color: primaryBlue,
          size: 32,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: textWhite,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          description,
          style: const TextStyle(color: mutedText),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: mutedText,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}
