import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../models/report_entry.dart';
import '../services/eta_calculator.dart';
import 'db_helper.dart';

/// Single entry point for reading and writing app data.
///
/// Screens talk to this class only; SQLite stays behind it.
class BusRepository {
  BusRepository({DBHelper? dbHelper}) : _db = dbHelper ?? DBHelper.instance;

  final DBHelper _db;

  Future<List<BusLine>> getLines() async {
    final rows = await _db.query('bus_lines', orderBy: 'id ASC');

    return rows.map(BusLine.fromMap).toList();
  }

  Future<List<BusStop>> getStops(int lineId) async {
    final rows = await _db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order ASC',
    );

    return rows.map(BusStop.fromMap).toList();
  }

  /// All stops of every line, grouped by line id.
  Future<Map<int, List<BusStop>>> getStopsByLine() async {
    final rows = await _db.query(
      'bus_stops',
      orderBy: 'line_id ASC, stop_order ASC',
    );

    final Map<int, List<BusStop>> grouped = {};

    for (final row in rows) {
      final stop = BusStop.fromMap(row);
      grouped.putIfAbsent(stop.lineId, () => <BusStop>[]).add(stop);
    }

    return grouped;
  }

  /// Most recent report of a line, whatever its age.
  Future<Report?> getLatestReport(int lineId) async {
    final rows = await _db.query(
      'reports',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'reported_at DESC, id DESC',
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return Report.fromMap(rows.first);
  }

  /// Reports from the last [reportMaxAge], newest first.
  Future<List<ReportEntry>> getRecentReports({
    int limit = 5,
    DateTime? now,
  }) async {
    final String cutoff = (now ?? DateTime.now())
        .subtract(reportMaxAge)
        .toIso8601String();

    final rows = await _db.rawQuery(
      '''
      SELECT r.id, r.line_id, r.stop_id, r.status, r.crowd_level, r.reported_at,
             l.code AS line_code, l.name AS line_name,
             s.name AS stop_name
      FROM reports r
      INNER JOIN bus_lines l ON l.id = r.line_id
      INNER JOIN bus_stops s ON s.id = r.stop_id
      WHERE r.reported_at >= ?
      ORDER BY r.reported_at DESC, r.id DESC
      LIMIT ?
      ''',
      [cutoff, limit],
    );

    return rows
        .map(
          (row) => ReportEntry(
            report: Report.fromMap(row),
            lineCode: row['line_code'] as String,
            lineName: row['line_name'] as String,
            stopName: row['stop_name'] as String,
          ),
        )
        .toList();
  }

  Future<int> addReport(Report report) {
    return _db.insert('reports', report.toMap());
  }

  Future<void> close() => _db.close();
}
