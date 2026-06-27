import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import '../utils/logger.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  late Database _db;

  void init(String dbPath) {
    File(dbPath).parent.createSync(recursive: true);
    _db = sqlite3.open(dbPath);
    _db.execute('''CREATE TABLE IF NOT EXISTS history (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      username TEXT NOT NULL DEFAULT '',
      expression TEXT NOT NULL,
      result TEXT NOT NULL,
      created_at TEXT NOT NULL DEFAULT (datetime('now'))
    )''');
    log.info('Database ready: $dbPath');
  }

  void save({required int userId, required String username, required String expression, required String result}) {
    try {
      _db.execute('INSERT INTO history (user_id, username, expression, result) VALUES (?, ?, ?, ?)',
          [userId, username, expression, result]);
    } catch (e) { log.error('DB save error: $e'); }
  }

  List<Map<String, dynamic>> getHistory(int userId, {int limit = 10}) {
    try {
      final rows = _db.select('SELECT * FROM history WHERE user_id = ? ORDER BY created_at DESC LIMIT ?', [userId, limit]);
      return rows.map((r) => {'expression': r['expression'], 'result': r['result'], 'created_at': r['created_at']}).toList();
    } catch (e) { return []; }
  }

  void clearHistory(int userId) => _db.execute('DELETE FROM history WHERE user_id = ?', [userId]);
  void close() => _db.dispose();
}

final db = DatabaseService();
