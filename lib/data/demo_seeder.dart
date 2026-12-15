import 'package:sqflite/sqflite.dart';

import 'db_helper.dart';

/// Demo data loaded once, on first launch.
///
/// The seeder checks `bus_lines` first, so a second launch never duplicates
/// lines, stops or reports.
class DemoSeeder {
  static Future<void> seed({Database? database}) async {
    final db = database ?? await DBHelper.instance.database;

    final existing = await db.query('bus_lines', limit: 1);
    if (existing.isNotEmpty) return;

    final DateTime now = DateTime.now();

    await db.transaction((txn) async {
      for (final line in _lines) {
        final int lineId = await txn.insert('bus_lines', {
          'code': line.code,
          'name': line.name,
          'start_point': line.startPoint,
          'end_point': line.endPoint,
          'color_hex': line.colorHex,
        });

        final List<int> stopIds = [];

        for (int i = 0; i < line.stops.length; i++) {
          final stop = line.stops[i];

          stopIds.add(
            await txn.insert('bus_stops', {
              'line_id': lineId,
              'name': stop.name,
              'stop_order': i + 1,
              'mins_from_prev': stop.mins,
            }),
          );
        }

        for (final report in line.reports) {
          await txn.insert('reports', {
            'line_id': lineId,
            'stop_id': stopIds[report.stopOrder - 1],
            'status': report.status,
            'crowd_level': report.crowd,
            'reported_at': now
                .subtract(Duration(minutes: report.minutesAgo))
                .toIso8601String(),
          });
        }
      }
    });
  }

  static const List<_SeedLine> _lines = [
    _SeedLine(
      code: 'L12',
      name: 'Gare — Centre-Ville — EST Nador',
      startPoint: 'Gare Routière',
      endPoint: 'Faculté des Sciences',
      colorHex: '#1E6BB0',
      stops: [
        (name: 'Gare Routière', mins: 0),
        (name: 'Centre-Ville', mins: 5),
        (name: 'Bibliothèque', mins: 6),
        (name: 'Cité Universitaire', mins: 8),
        (name: 'Faculté des Sciences', mins: 4),
      ],
      reports: [(stopOrder: 2, status: 'PASSAGE', crowd: 2, minutesAgo: 5)],
    ),
    _SeedLine(
      code: 'L14',
      name: 'Port — Marché Central — EST Nador',
      startPoint: 'Port',
      endPoint: 'EST Nador',
      colorHex: '#2BB5A0',
      stops: [
        (name: 'Port', mins: 0),
        (name: 'Marché Central', mins: 5),
        (name: 'Place Principale', mins: 6),
        (name: 'Quartier Administratif', mins: 5),
        (name: 'EST Nador', mins: 8),
      ],
      reports: [(stopOrder: 2, status: 'COMPLET', crowd: 3, minutesAgo: 9)],
    ),
    _SeedLine(
      code: 'L16',
      name: 'Hay Al Matar — Centre-Ville — EST Nador',
      startPoint: 'Hay Al Matar',
      endPoint: 'EST Nador',
      colorHex: '#F0922B',
      stops: [
        (name: 'Hay Al Matar', mins: 0),
        (name: 'Mosquée Centrale', mins: 4),
        (name: 'Avenue Hassan II', mins: 7),
        (name: 'Centre-Ville', mins: 5),
        (name: 'EST Nador', mins: 9),
      ],
      reports: [(stopOrder: 3, status: 'RETARD', crowd: 1, minutesAgo: 14)],
    ),
    _SeedLine(
      code: 'L18',
      name: 'Gare Routière — Souk — Faculté des Sciences',
      startPoint: 'Gare Routière',
      endPoint: 'Faculté des Sciences',
      colorHex: '#7B61FF',
      stops: [
        (name: 'Gare Routière', mins: 0),
        (name: 'Quartier Al Matar', mins: 6),
        (name: 'Souk', mins: 5),
        (name: 'Centre-Ville', mins: 7),
        (name: 'Cité Universitaire', mins: 6),
        (name: 'Faculté des Sciences', mins: 4),
      ],
      reports: [(stopOrder: 3, status: 'PANNE', crowd: 2, minutesAgo: 21)],
    ),
    _SeedLine(
      code: 'L21',
      name: 'Cité Universitaire — Marché Central',
      startPoint: 'Cité Universitaire',
      endPoint: 'Marché Central',
      colorHex: '#D64545',
      stops: [
        (name: 'Cité Universitaire', mins: 0),
        (name: 'Bibliothèque', mins: 5),
        (name: 'Centre-Ville', mins: 6),
        (name: 'Avenue Hassan II', mins: 7),
        (name: 'Marché Central', mins: 5),
      ],
      reports: [],
    ),
  ];
}

class _SeedLine {
  const _SeedLine({
    required this.code,
    required this.name,
    required this.startPoint,
    required this.endPoint,
    required this.colorHex,
    required this.stops,
    required this.reports,
  });

  final String code;
  final String name;
  final String startPoint;
  final String endPoint;
  final String colorHex;
  final List<({String name, int mins})> stops;
  final List<({int stopOrder, String status, int crowd, int minutesAgo})>
  reports;
}
