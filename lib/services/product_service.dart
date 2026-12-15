
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import 'database_helper.dart';

class ProductService {
  final DatabaseHelper _database = DatabaseHelper.instance;

  static const int maxImages = 5;

  // Mengambil foto-foto berdasarkan ID produk.
  Future<List<String>> getProductImages(int productId) async {
    final db = await _database.database;

    final result = await db.query(
      'product_images',
      columns: ['image_path'],
      where: 'product_id = ?',
      whereArgs: [productId],
      orderBy: 'sort_order ASC, id ASC',
    );

    return result
        .map((row) => row['image_path'] as String)
        .toList();
  }

  // Mengambil seluruh produk beserta foto-fotonya.
  Future<List<Product>> getProducts() async {
    final db = await _database.database;

    final result = await db.query(
      'products',
      orderBy: 'created_at DESC',
    );

    final products = <Product>[];

    for (final map in result) {
      final product = Product.fromMap(map);
      final images = await getProductImages(product.id!);

      products.add(
        Product(
          id: product.id,
          name: product.name,
          category: product.category,
          description: product.description,
          image: images.isNotEmpty ? images.first : product.image,
          images: images.isNotEmpty ? images : [product.image],
          price: product.price,
          createdAt: product.createdAt,
        ),
      );
    }

    return products;
  }

  // Menyimpan foto-foto produk ke tabel product_images.
  Future<void> _saveProductImages(
    Transaction txn,
    int productId,
    List<String> images,
  ) async {
    if (images.length > maxImages) {
      throw ArgumentError('Maksimal 5 foto untuk setiap produk.');
    }

    for (int i = 0; i < images.length; i++) {
      await txn.insert('product_images', {
        'product_id': productId,
        'image_path': images[i],
        'sort_order': i,
      });
    }
  }

  // Menambahkan produk baru.
  Future<int> addProduct(Product product) async {
    final db = await _database.database;

    final images = product.allImages;

    if (images.isEmpty || images.length > maxImages) {
      throw ArgumentError('Produk harus memiliki 1 sampai 5 foto.');
    }

    return await db.transaction((txn) async {
      final data = product.toMap()
        ..remove('id')
        ..['image'] = images.first
        ..['created_at'] = DateTime.now().toIso8601String();

      final productId = await txn.insert('products', data);

      await _saveProductImages(txn, productId, images);

      return productId;
    });
  }

  // Memperbarui produk dan daftar fotonya.
  Future<int> updateProduct(Product product) async {
    final db = await _database.database;

    if (product.id == null) {
      throw ArgumentError('ID produk tidak ditemukan.');
    }

    final images = product.allImages;

    if (images.isEmpty || images.length > maxImages) {
      throw ArgumentError('Produk harus memiliki 1 sampai 5 foto.');
    }

    return await db.transaction((txn) async {
      final data = product.toMap()
        ..remove('id')
        ..['image'] = images.first;

      final updated = await txn.update(
        'products',
        data,
        where: 'id = ?',
        whereArgs: [product.id],
      );

      await txn.delete(
        'product_images',
        where: 'product_id = ?',
        whereArgs: [product.id],
      );

      await _saveProductImages(txn, product.id!, images);

      return updated;
    });
  }

  // Menghapus produk.
  Future<int> deleteProduct(int id) async {
    final db = await _database.database;

    // Foto terkait akan terhapus otomatis melalui ON DELETE CASCADE.
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
