import '../models/product.dart';
import 'database_helper.dart';

class ProductService {
  final DatabaseHelper _database = DatabaseHelper.instance;

  // Mengambil seluruh produk.
  Future<List<Product>> getProducts() async {
    final db = await _database.database;

    final result = await db.query(
      'products',
      orderBy: 'created_at DESC',
    );

    return result.map((map) => Product.fromMap(map)).toList();
  }

  // Menambahkan produk baru.
 Future<int> addProduct(Product product) async {
  final db = await _database.database;

  final data = product.toMap()
    ..remove('id')
    ..['created_at'] = DateTime.now().toIso8601String();

  return await db.insert('products', data);
}

  // Memperbarui produk.
  Future<int> updateProduct(Product product) async {
    final db = await _database.database;

    return await db.update(
      'products',
      product.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // Menghapus produk.
  Future<int> deleteProduct(int id) async {
    final db = await _database.database;

    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
