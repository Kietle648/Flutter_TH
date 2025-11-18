import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'restaurant_app.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // USERS
        await db.execute('''
        CREATE TABLE users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          email TEXT UNIQUE,
          password TEXT
        )
        ''');

        // RESTAURANTS
        await db.execute('''
        CREATE TABLE restaurants (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          address TEXT,
          image TEXT,
          avgRating REAL DEFAULT 0
        )
        ''');

        // REVIEWS
        await db.execute('''
        CREATE TABLE reviews (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          restaurantId INTEGER,
          userId INTEGER,
          rating INTEGER,
          comment TEXT,
          imagePath TEXT,
          createdAt TEXT
        )
        ''');
      },
    );
  }

  // ===========================
  // AUTHENTICATION
  // ===========================

  Future<int?> registerUser(String email, String password) async {
    final db = await database;
    try {
      return await db.insert('users', {
        'email': email,
        'password': password,
      });
    } catch (_) {
      return null; // email trùng
    }
  }

  Future<Map<String, dynamic>?> loginUser(
      String email, String password) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'email=? AND password=?',
      whereArgs: [email, password],
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  // ===========================
  // REVIEWS
  // ===========================

  Future<List<Map<String, dynamic>>> getReviews(int restaurantId) async {
    final db = await database;
    return await db.query(
      'reviews',
      where: 'restaurantId=?',
      whereArgs: [restaurantId],
      orderBy: 'createdAt DESC',
    );
  }

  Future<void> addReview({
    required int restaurantId,
    required int userId,
    required int rating,
    required String comment,
    required String? imagePath,
  }) async {
    final db = await database;

    await db.insert('reviews', {
      'restaurantId': restaurantId,
      'userId': userId,
      'rating': rating,
      'comment': comment,
      'imagePath': imagePath,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await updateRestaurantAvgRating(restaurantId);
  }

  Future<void> updateRestaurantAvgRating(int id) async {
    final db = await database;
    final res = await db.rawQuery(
        'SELECT AVG(rating) as avg FROM reviews WHERE restaurantId=?', [id]);

    final avg = res.first['avg'] == null
        ? 0
        : double.parse(res.first['avg'].toString());

    await db.update('restaurants', {'avgRating': avg},
        where: 'id=?', whereArgs: [id]);
  }
}
