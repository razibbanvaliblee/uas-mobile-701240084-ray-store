
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  // Membuat satu instance database untuk seluruh aplikasi.
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Mengakses database.
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('ray_store.db');
    return _database!;
  }

  // Membuka atau membuat database.
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final pathName = join(dbPath, fileName);

    return await openDatabase(
      pathName,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Membuat seluruh tabel database baru.
  Future<void> _createDB(Database db, int version) async {
    // Tabel akun pengguna dan admin.
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user'
          CHECK (role IN ('user', 'admin')),
        created_at TEXT NOT NULL
      )
    ''');

    // Tabel katalog produk.
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        image TEXT NOT NULL,
        price INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // Tabel penyimpanan banyak foto produk.
    await db.execute('''
      CREATE TABLE product_images (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        image_path TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (product_id) REFERENCES products (id)
          ON DELETE CASCADE
      )
    ''');

    // Tabel transaksi.
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        total INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
          ON DELETE RESTRICT
      )
    ''');

    // Tabel detail barang dalam transaksi.
    await db.execute('''
      CREATE TABLE transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER NOT NULL,
        product_id INTEGER,
        product_name TEXT NOT NULL,
        price INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        subtotal INTEGER NOT NULL,
        FOREIGN KEY (transaction_id) REFERENCES transactions (id)
          ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id)
          ON DELETE SET NULL
      )
    ''');

    // Index untuk mempercepat pencarian transaksi berdasarkan pengguna.
    await db.execute('''
      CREATE INDEX idx_transactions_user
      ON transactions (user_id)
    ''');
  }

  // Memperbarui struktur database dari versi sebelumnya.
  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      // Membuat tabel penyimpanan banyak foto produk.
      await db.execute('''
        CREATE TABLE product_images (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          product_id INTEGER NOT NULL,
          image_path TEXT NOT NULL,
          sort_order INTEGER NOT NULL DEFAULT 0,
          FOREIGN KEY (product_id) REFERENCES products (id)
            ON DELETE CASCADE
        )
      ''');

      // Memindahkan foto produk lama ke tabel baru.
      await db.execute('''
        INSERT INTO product_images (
          product_id,
          image_path,
          sort_order
        )
        SELECT id, image, 0
        FROM products
        WHERE image IS NOT NULL AND image != ''
      ''');
    }
  }
}
