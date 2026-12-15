import 'package:buswatch_campus/data/db_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens a throwaway in-memory database with the real schema.
Future<Database> openTestDatabase() {
  sqfliteFfiInit();

  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: DBHelper.schemaVersion,
      onCreate: (db, version) => DBHelper.createSchema(db, version),
    ),
  );
}

Future<int> insertLine(
  Database db, {
  String code = 'L12',
  String name = 'Gare — Centre-Ville — EST Nador',
  String startPoint = 'Gare Routière',
  String endPoint = 'Faculté des Sciences',
  String colorHex = '#1E6BB0',
}) {
  return db.insert('bus_lines', {
    'code': code,
    'name': name,
    'start_point': startPoint,
    'end_point': endPoint,
    'color_hex': colorHex,
  });
}

Future<int> insertStop(
  Database db, {
  required int lineId,
  required String name,
  required int stopOrder,
  int minsFromPrev = 0,
}) {
  return db.insert('bus_stops', {
    'line_id': lineId,
    'name': name,
    'stop_order': stopOrder,
    'mins_from_prev': minsFromPrev,
  });
}

Future<int> insertReport(
  Database db, {
  required int lineId,
  required int stopId,
  String status = 'PASSAGE',
  int crowdLevel = 2,
  DateTime? reportedAt,
}) {
  return db.insert('reports', {
    'line_id': lineId,
    'stop_id': stopId,
    'status': status,
    'crowd_level': crowdLevel,
    'reported_at': (reportedAt ?? DateTime.now()).toIso8601String(),
  });
}
