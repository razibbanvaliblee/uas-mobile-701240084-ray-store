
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
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  // Membuat seluruh tabel database.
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
}
