import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/produk.dart';
import '../models/transaksi.dart';
import 'kasir_service.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();

  factory DatabaseHelper() => instance;

  DatabaseHelper._internal();

  static const String _databaseName = 'kasir_umkm.db';
  static const int _databaseVersion = 1;

  static const String tableProduk = 'produk';
  static const String tableTransaksi = 'transaksi';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = p.join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableProduk (
        id TEXT PRIMARY KEY,
        nama TEXT,
        kategori TEXT,
        harga INTEGER,
        stok INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableTransaksi (
        id TEXT PRIMARY KEY,
        kodeStruk TEXT,
        tanggal TEXT,
        rincianItem TEXT,
        totalBelanja INTEGER,
        uangBayar INTEGER,
        kembalian INTEGER
      )
    ''');
  }

  Future<void> seedProdukAwalJikaKosong() async {
    final db = await database;
    final int jumlahProduk =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $tableProduk'),
        ) ??
        0;

    if (jumlahProduk > 0) return;

    final batch = db.batch();
    for (final produk in KasirService.ambilKatalogAwal()) {
      batch.insert(
        tableProduk,
        produk.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  // ==================== CRUD PRODUK ====================

  Future<List<Produk>> getAllProduk() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableProduk,
      orderBy: 'nama ASC',
    );
    return maps.map(Produk.fromMap).toList();
  }

  Future<int> insertProduk(Produk produk) async {
    final db = await database;
    return db.insert(
      tableProduk,
      produk.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateStokProduk(String id, int stokBaru) async {
    final db = await database;
    return db.update(
      tableProduk,
      {'stok': stokBaru < 0 ? 0 : stokBaru},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== CRUD TRANSAKSI ====================

  Future<int> insertTransaksi(Transaksi transaksi) async {
    final db = await database;
    return db.insert(
      tableTransaksi,
      transaksi.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Transaksi>> getAllTransaksi() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableTransaksi,
      orderBy: 'tanggal DESC',
    );
    return maps.map(Transaksi.fromMap).toList();
  }
}
