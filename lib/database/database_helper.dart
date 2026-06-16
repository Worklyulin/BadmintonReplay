import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/serve_marker.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'badminton.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE serve_points (
        id TEXT PRIMARY KEY,
        match_id TEXT NOT NULL,
        timestamp REAL NOT NULL,
        confidence REAL NOT NULL DEFAULT 0.5,
        is_manual INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  static Future<void> insertServePoint(ServeMarker marker,
      {required String matchId}) async {
    final db = await database;
    await db.insert('serve_points', {
      ...marker.toMap(),
      'match_id': matchId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<ServeMarker>> getServePoints(String matchId) async {
    final db = await database;
    final maps = await db.query('serve_points',
        where: 'match_id = ?',
        whereArgs: [matchId],
        orderBy: 'timestamp ASC');
    return maps.map((m) => ServeMarker.fromMap(m)).toList();
  }

  static Future<void> deleteServePoint(String id) async {
    final db = await database;
    await db.delete('serve_points', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteAllForMatch(String matchId) async {
    final db = await database;
    await db.delete('serve_points',
        where: 'match_id = ?', whereArgs: [matchId]);
  }
}
