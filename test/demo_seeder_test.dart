import 'package:buswatch_campus/data/demo_seeder.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_database.dart';

void main() {
  late Database db;

  setUp(() async {
    db = await openTestDatabase();
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds at least four lines with five to seven stops each', () async {
    await DemoSeeder.seed(database: db);

    final List<Map<String, Object?>> lines = await db.query(
      'bus_lines',
      orderBy: 'id ASC',
    );

    expect(lines.length, greaterThanOrEqualTo(4));

    for (final line in lines) {
      final stops = await db.query(
        'bus_stops',
        where: 'line_id = ?',
        whereArgs: [line['id']],
      );

      expect(
        stops.length,
        inInclusiveRange(5, 7),
        reason: 'line ${line['code']} must have 5 to 7 stops',
      );
    }
  });

  test('L12 uses the worked example stops and timings', () async {
    await DemoSeeder.seed(database: db);

    final lines = await db.query(
      'bus_lines',
      where: 'code = ?',
      whereArgs: ['L12'],
    );

    expect(lines, hasLength(1));
    expect(lines.single['name'], 'Gare — Centre-Ville — EST Nador');

    final stops = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lines.single['id']],
      orderBy: 'stop_order ASC',
    );

    expect(stops.map((stop) => stop['name']), [
      'Gare Routière',
      'Centre-Ville',
      'Bibliothèque',
      'Cité Universitaire',
      'Faculté des Sciences',
    ]);
    expect(stops.map((stop) => stop['mins_from_prev']), [0, 5, 6, 8, 4]);
  });

  test('seeds a few recent reports', () async {
    await DemoSeeder.seed(database: db);

    final reports = await db.query('reports');

    expect(reports.length, inInclusiveRange(3, 5));

    final DateTime cutoff = DateTime.now().subtract(reportMaxAge);

    for (final report in reports) {
      final DateTime reportedAt = DateTime.parse(
        report['reported_at'] as String,
      );

      expect(reportedAt.isAfter(cutoff), isTrue);
    }
  });

  test('a second launch does not duplicate data', () async {
    await DemoSeeder.seed(database: db);

    Future<int> count(String table) async {
      final rows = await db.rawQuery('SELECT COUNT(*) AS count FROM $table');

      return rows.first['count'] as int;
    }

    final int lines = await count('bus_lines');
    final int stops = await count('bus_stops');
    final int reports = await count('reports');

    await DemoSeeder.seed(database: db);

    expect(await count('bus_lines'), lines);
    expect(await count('bus_stops'), stops);
    expect(await count('reports'), reports);
  });
}
