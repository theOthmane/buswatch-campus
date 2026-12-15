import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/data/db_helper.dart';
import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_database.dart';

void main() {
  late Database db;
  late BusRepository repository;

  setUp(() async {
    db = await openTestDatabase();
    repository = BusRepository(dbHelper: DBHelper.withDatabase(db));
  });

  tearDown(() async {
    await repository.close();
  });

  test('getLines returns every line ordered by id', () async {
    await insertLine(db, code: 'L14', name: 'Port — Marché Central');
    await insertLine(db);

    final List<BusLine> lines = await repository.getLines();

    expect(lines, hasLength(2));
    expect(lines.first.code, 'L14');
    expect(lines.last.code, 'L12');
  });

  test('getStops and getStopsByLine return ordered stops', () async {
    final int lineA = await insertLine(db);
    final int lineB = await insertLine(db, code: 'L14');

    await insertStop(
      db,
      lineId: lineA,
      name: 'Centre-Ville',
      stopOrder: 2,
      minsFromPrev: 5,
    );
    await insertStop(db, lineId: lineA, name: 'Gare Routière', stopOrder: 1);
    await insertStop(db, lineId: lineB, name: 'Port', stopOrder: 1);

    final stops = await repository.getStops(lineA);

    expect(stops.map((stop) => stop.name), ['Gare Routière', 'Centre-Ville']);
    expect(stops.last.minsFromPrev, 5);

    final grouped = await repository.getStopsByLine();

    expect(grouped[lineA], hasLength(2));
    expect(grouped[lineB], hasLength(1));
  });

  test('getLatestReport returns the newest report, or null', () async {
    final int lineId = await insertLine(db);
    final int stopId = await insertStop(
      db,
      lineId: lineId,
      name: 'Centre-Ville',
      stopOrder: 1,
    );

    expect(await repository.getLatestReport(lineId), isNull);

    await insertReport(
      db,
      lineId: lineId,
      stopId: stopId,
      status: 'RETARD',
      reportedAt: DateTime(2026, 1, 1, 8),
    );
    await insertReport(
      db,
      lineId: lineId,
      stopId: stopId,
      status: 'COMPLET',
      reportedAt: DateTime(2026, 1, 1, 8, 10),
    );

    final Report? latest = await repository.getLatestReport(lineId);

    expect(latest, isNotNull);
    expect(latest!.status, 'COMPLET');
    expect(latest.reportedAt, DateTime(2026, 1, 1, 8, 10));
  });

  test('getRecentReports returns latest reports regardless of age', () async {
    final DateTime now = DateTime(2026, 1, 1, 8, 20);

    final int lineA = await insertLine(db);
    final int lineB = await insertLine(db, code: 'L14', name: 'Port — Marché');
    final int stopA = await insertStop(
      db,
      lineId: lineA,
      name: 'Centre-Ville',
      stopOrder: 1,
    );
    final int stopB = await insertStop(
      db,
      lineId: lineB,
      name: 'Port',
      stopOrder: 1,
    );

    await insertReport(
      db,
      lineId: lineA,
      stopId: stopA,
      reportedAt: now.subtract(const Duration(minutes: 31)),
    );
    await insertReport(
      db,
      lineId: lineA,
      stopId: stopA,
      reportedAt: now.subtract(const Duration(minutes: 20)),
    );
    await insertReport(
      db,
      lineId: lineB,
      stopId: stopB,
      reportedAt: now.subtract(const Duration(minutes: 5)),
    );

    final entries = await repository.getRecentReports(now: now);

    expect(entries, hasLength(3));
    expect(entries.first.lineCode, 'L14');
    expect(entries.first.lineName, 'Port — Marché');
    expect(entries.first.stopName, 'Port');
    expect(entries.last.lineCode, 'L12');
    expect(entries.last.stopName, 'Centre-Ville');
    expect(
      entries.last.report.reportedAt,
      now.subtract(const Duration(minutes: 31)),
    );

    final limited = await repository.getRecentReports(limit: 1, now: now);
    expect(limited, hasLength(1));
    expect(limited.first.lineCode, 'L14');
  });

  test('addReport saves a report that can be read back', () async {
    final int lineId = await insertLine(db);
    final int stopId = await insertStop(
      db,
      lineId: lineId,
      name: 'Bibliothèque',
      stopOrder: 1,
    );

    final int id = await repository.addReport(
      Report(
        lineId: lineId,
        stopId: stopId,
        status: 'PASSAGE',
        crowdLevel: 2,
        reportedAt: DateTime.now(),
      ),
    );

    expect(id, greaterThan(0));

    final Report? saved = await repository.getLatestReport(lineId);

    expect(saved, isNotNull);
    expect(saved!.stopId, stopId);
    expect(saved.status, 'PASSAGE');
    expect(saved.crowdLevel, 2);
  });
}
