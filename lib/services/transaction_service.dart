
import '../providers/cart_provider.dart';
import 'database_helper.dart';

class TransactionService {
  final DatabaseHelper _database = DatabaseHelper.instance;

  // Membuat transaksi baru.
  Future<int> createTransaction({
    required int userId,
    required List<CartItem> items,
  }) async {
    if (items.isEmpty) {
      throw Exception('Keranjang masih kosong.');
    }

    final db = await _database.database;

    final total = items.fold<int>(
      0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );

    return await db.transaction((txn) async {
      final transactionId = await txn.insert(
        'transactions',
        {
          'user_id': userId,
          'total': total,
          'status': 'pending',
          'created_at': DateTime.now().toIso8601String(),
        },
      );

      for (final item in items) {
        final subtotal = item.product.price * item.quantity;

        await txn.insert(
          'transaction_items',
          {
            'transaction_id': transactionId,
            'product_id': item.product.id,
            'product_name': item.product.name,
            'price': item.product.price,
            'quantity': item.quantity,
            'subtotal': subtotal,
          },
        );
      }

      return transactionId;
    });
  }

  // Mengambil riwayat transaksi berdasarkan ID pengguna.
  Future<List<Map<String, dynamic>>> getUserTransactions(
    int userId,
  ) async {
    final db = await _database.database;

    return await db.query(
      'transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  // Mengambil detail produk dari suatu transaksi.
  Future<List<Map<String, dynamic>>> getTransactionDetails(
    int transactionId,
  ) async {
    final db = await _database.database;

    return await db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
    );
  }
}
