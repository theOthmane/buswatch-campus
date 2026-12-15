import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Opens and owns the SQLite database.
///
/// Only the repository and the seeder talk to this class; screens never do.
class DBHelper {
  DBHelper._();

  /// Wraps an already-opened database. Used by tests.
  DBHelper.withDatabase(Database database) : _database = database;

  static final DBHelper instance = DBHelper._();

  static const int schemaVersion = 2;
  static const String databaseName = 'buswatch.db';

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;

    final opened = await _open();
    _database = opened;
    return opened;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), databaseName);

    return openDatabase(
      path,
      version: schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: createSchema,
      onUpgrade: (db, oldVersion, newVersion) async {
        // v1 -> v2 added bus_lines.code and bus_lines.color_hex. The app has
        // not shipped yet, so the demo database is rebuilt rather than
        // migrated row by row.
        await dropSchema(db);
        await createSchema(db, newVersion);
      },
    );
  }

  static Future<void> createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bus_lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        start_point TEXT NOT NULL,
        end_point TEXT NOT NULL,
        color_hex TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bus_stops (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        stop_order INTEGER NOT NULL,
        mins_from_prev INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (line_id) REFERENCES bus_lines(id) ON DELETE CASCADE,
        UNIQUE(line_id, stop_order)
      )
    ''');

    await db.execute('''
      CREATE TABLE reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL,
        stop_id INTEGER NOT NULL,
        status TEXT NOT NULL
          CHECK(status IN ('PASSAGE', 'COMPLET', 'RETARD', 'PANNE')),
        crowd_level INTEGER NOT NULL
          CHECK(crowd_level BETWEEN 1 AND 3),
        reported_at TEXT NOT NULL,
        FOREIGN KEY (line_id) REFERENCES bus_lines(id) ON DELETE CASCADE,
        FOREIGN KEY (stop_id) REFERENCES bus_stops(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX idx_stops_line ON bus_stops(line_id)');
    await db.execute(
      'CREATE INDEX idx_reports_line_date ON reports(line_id, reported_at)',
    );
  }

  static Future<void> dropSchema(Database db) async {
    await db.execute('DROP TABLE IF EXISTS reports');
    await db.execute('DROP TABLE IF EXISTS bus_stops');
    await db.execute('DROP TABLE IF EXISTS bus_lines');
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    final db = await database;

    return db.query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
    );
  }

  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) async {
    final db = await database;

    return db.rawQuery(sql, arguments);
  }

  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;

    return db.insert(table, values);
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    await db?.close();
  }
}
