import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'ebook.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, ver) async {
        await db.execute('''
          CREATE TABLE book_settings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            bookId TEXT,
            lastPage INTEGER,
            fontSize REAL,
            isDark INTEGER
          )
        ''');
      },
    );
  }

  Future<Database> get database async {
    _db ??= await initDB();
    return _db!;
  }

  // lấy cài đặt một sách
  Future<Map<String, dynamic>?> getSettings(String bookId) async {
    final db = await database;
    final res =
        await db.query('book_settings', where: 'bookId = ?', whereArgs: [bookId]);
    return res.isNotEmpty ? res.first : null;
  }

  // lưu cài đặt
  Future<void> saveSettings({
    required String bookId,
    required int lastPage,
    required double fontSize,
    required bool isDark,
  }) async {
    final db = await database;
    final exist = await getSettings(bookId);

    if (exist == null) {
      await db.insert('book_settings', {
        'bookId': bookId,
        'lastPage': lastPage,
        'fontSize': fontSize,
        'isDark': isDark ? 1 : 0,
      });
    } else {
      await db.update(
        'book_settings',
        {
          'lastPage': lastPage,
          'fontSize': fontSize,
          'isDark': isDark ? 1 : 0,
        },
        where: 'bookId = ?',
        whereArgs: [bookId],
      );
    }
  }
}
