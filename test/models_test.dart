import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BusLine', () {
    test('toMap and fromMap round-trip every field', () {
      final line = BusLine(
        id: 7,
        code: 'L12',
        name: 'Gare — Centre-Ville — EST Nador',
        startPoint: 'Gare Routière',
        endPoint: 'Faculté des Sciences',
        colorHex: '#1E6BB0',
      );

      final restored = BusLine.fromMap(line.toMap());

      expect(restored.id, 7);
      expect(restored.code, 'L12');
      expect(restored.name, line.name);
      expect(restored.startPoint, 'Gare Routière');
      expect(restored.endPoint, 'Faculté des Sciences');
      expect(restored.colorHex, '#1E6BB0');
    });

    test('a new line does not write a null id', () {
      const line = BusLine(
        code: 'L14',
        name: 'Port — Marché Central',
        startPoint: 'Port',
        endPoint: 'Marché Central',
        colorHex: '#2BB5A0',
      );

      expect(line.toMap().containsKey('id'), isFalse);
    });
  });

  group('BusStop', () {
    test('toMap and fromMap round-trip every field', () {
      const stop = BusStop(
        id: 3,
        lineId: 1,
        name: 'Bibliothèque',
        stopOrder: 3,
        minsFromPrev: 6,
      );

      final restored = BusStop.fromMap(stop.toMap());

      expect(restored.id, 3);
      expect(restored.lineId, 1);
      expect(restored.name, 'Bibliothèque');
      expect(restored.stopOrder, 3);
      expect(restored.minsFromPrev, 6);
    });
  });

  group('Report', () {
    test('toMap and fromMap round-trip every field', () {
      final at = DateTime(2026, 1, 1, 8, 10);
      final report = Report(
        id: 11,
        lineId: 1,
        stopId: 2,
        status: 'PASSAGE',
        crowdLevel: 2,
        reportedAt: at,
      );

      final restored = Report.fromMap(report.toMap());

      expect(restored.id, 11);
      expect(restored.lineId, 1);
      expect(restored.stopId, 2);
      expect(restored.status, 'PASSAGE');
      expect(restored.crowdLevel, 2);
      expect(restored.reportedAt, at);
    });

    test('a new report does not write a null id', () {
      final report = Report(
        lineId: 1,
        stopId: 2,
        status: 'RETARD',
        crowdLevel: 3,
        reportedAt: DateTime(2026, 1, 1, 8, 10),
      );

      expect(report.toMap().containsKey('id'), isFalse);
    });
  });
}
