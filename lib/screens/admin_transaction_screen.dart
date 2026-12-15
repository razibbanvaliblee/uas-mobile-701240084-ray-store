
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/transaction_service.dart';

class AdminTransactionScreen extends StatefulWidget {
  const AdminTransactionScreen({super.key});

  @override
  State<AdminTransactionScreen> createState() =>
      _AdminTransactionScreenState();
}

class _AdminTransactionScreenState extends State<AdminTransactionScreen> {
  final TransactionService _service = TransactionService();

  late Future<List<Map<String, dynamic>>> _transactionsFuture;

  final List<String> _statuses = [
    'pending',
    'processing',
    'completed',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  void _loadTransactions() {
    _transactionsFuture = _service.getAllTransactions();
  }

  Future<void> _refreshTransactions() async {
    setState(() {
      _loadTransactions();
    });

    await _transactionsFuture;
  }

  String _formatRupiah(dynamic value) {
    final number = int.tryParse(value.toString()) ?? 0;
    final formatted = number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  String _formatDate(dynamic value) {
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

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'processing':
        return 'Sedang Diproses';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return mutedText;
    }
  }

  Future<void> _changeStatus(
    int transactionId,
    String newStatus,
  ) async {
    try {
      await _service.updateTransactionStatus(
        transactionId: transactionId,
        status: newStatus,
      );

      if (!mounted) return;

      setState(() {
        _loadTransactions();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status transaksi #$transactionId berhasil diperbarui.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showTransactionDetails(
    Map<String, dynamic> transaction,
  ) async {
    final transactionId = transaction['id'] as int;

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: _service.getTransactionDetails(transactionId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(
                    color: primaryBlue,
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'Gagal memuat detail transaksi.',
                  style: TextStyle(color: textWhite),
                ),
              );
            }

            final items = snapshot.data ?? [];

            return Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 45,
                        height: 5,
                        decoration: BoxDecoration(
                          color: mutedText,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Detail Transaksi #$transactionId',
                      style: const TextStyle(
                        color: textWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (items.isEmpty)
                      const Text(
                        'Tidak ada detail produk.',
                        style: TextStyle(color: mutedText),
                      ),
                    ...items.map((item) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['product_name'].toString(),
                              style: const TextStyle(
                                color: textWhite,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${item['quantity']} x '
                              '${_formatRupiah(item['price'])}',
                              style: const TextStyle(color: mutedText),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Subtotal: ${_formatRupiah(item['subtotal'])}',
                              style: const TextStyle(
                                color: primaryBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const Divider(color: mutedText),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(color: textWhite),
                        ),
                        Text(
                          _formatRupiah(transaction['total']),
                          style: const TextStyle(
                            color: primaryBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final id = transaction['id'] as int;
    final status = transaction['status'].toString();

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transaksi #$id',
                style: const TextStyle(
                  color: textWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _statusColor(status).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(status),
                  style: TextStyle(
                    color: _statusColor(status),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                color: mutedText,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  transaction['user_name']?.toString() ?? 'Pengguna',
                  style: const TextStyle(color: textWhite),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            transaction['user_email']?.toString() ?? '-',
            style: const TextStyle(color: mutedText, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: mutedText,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                _formatDate(transaction['created_at']),
                style: const TextStyle(color: mutedText, fontSize: 12),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(color: mutedText),
              ),
              Text(
                _formatRupiah(transaction['total']),
                style: const TextStyle(
                  color: primaryBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Ubah Status Transaksi',
            style: TextStyle(
              color: mutedText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _statuses.contains(status) ? status : 'pending',
            dropdownColor: cardColor,
            style: const TextStyle(color: textWhite),
            decoration: InputDecoration(
              filled: true,
              fillColor: bgColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            items: _statuses.map((value) {
              return DropdownMenuItem(
                value: value,
                child: Text(_statusLabel(value)),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null && value != status) {
                _changeStatus(id, value);
              }
            },
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showTransactionDetails(transaction),
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Lihat Detail Transaksi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryBlue,
                side: const BorderSide(color: primaryBlue),
              ),
            ),
          ),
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
          'Kelola Transaksi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _transactionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryBlue),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat transaksi: ${snapshot.error}',
                style: const TextStyle(color: textWhite),
                textAlign: TextAlign.center,
              ),
            );
          }

          final transactions = snapshot.data ?? [];

          if (transactions.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshTransactions,
              child: ListView(
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.receipt_long_outlined,
                    color: mutedText,
                    size: 60,
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'Belum ada transaksi.',
                      style: TextStyle(color: mutedText),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshTransactions,
            color: primaryBlue,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Total Transaksi: ${transactions.length}',
                  style: const TextStyle(
                    color: textWhite,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...transactions.map(_buildTransactionCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
