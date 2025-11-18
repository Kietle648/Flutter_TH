// lib/db_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'personal_expense.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    // Bảng users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE,
        password TEXT
      )
    ''');

    // Bảng transactions
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER,
        amount REAL,
        category TEXT,
        note TEXT,
        date TEXT
      )
    ''');
  }

  // ==== USER ====
  Future<int?> registerUser(String email, String password) async {
    final database = await db;
    try {
      return await database.insert('users', {
        'email': email,
        'password': password,
      });
    } catch (e) {
      // email trùng sẽ lỗi
      return null;
    }
  }

  Future<Map<String, dynamic>?> loginUser(
      String email, String password) async {
    final database = await db;
    final res = await database.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );
    if (res.isNotEmpty) return res.first;
    return null;
  }

  // ==== TRANSACTIONS ====
  Future<int> addTransaction({
    required int userId,
    required double amount,
    required String category,
    required String note,
    required String date, // yyyy-MM-dd
  }) async {
    final database = await db;
    return await database.insert('transactions', {
      'userId': userId,
      'amount': amount,
      'category': category,
      'note': note,
      'date': date,
    });
  }

  Future<List<Map<String, dynamic>>> getTransactionsByUser(int userId) async {
    final database = await db;
    return await database.query(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC, id DESC',
    );
  }
}
