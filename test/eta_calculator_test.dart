import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

const List<BusStop> stops = [
  BusStop(
    id: 1,
    lineId: 1,
    name: 'Gare Routière',
    stopOrder: 1,
    minsFromPrev: 0,
  ),
  BusStop(
    id: 2,
    lineId: 1,
    name: 'Centre-Ville',
    stopOrder: 2,
    minsFromPrev: 5,
  ),
  BusStop(
    id: 3,
    lineId: 1,
    name: 'Bibliothèque',
    stopOrder: 3,
    minsFromPrev: 6,
  ),
  BusStop(
    id: 4,
    lineId: 1,
    name: 'Cité Universitaire',
    stopOrder: 4,
    minsFromPrev: 8,
  ),
  BusStop(
    id: 5,
    lineId: 1,
    name: 'Faculté des Sciences',
    stopOrder: 5,
    minsFromPrev: 4,
  ),
];

Report reportAt(int stopId, DateTime at) {
  return Report(
    lineId: 1,
    stopId: stopId,
    status: 'PASSAGE',
    crowdLevel: 2,
    reportedAt: at,
  );
}

void main() {
  test('worked example: 08:10 at Centre-Ville gives 08:16, 08:24, 08:28', () {
    final DateTime reportedAt = DateTime(2026, 1, 1, 8, 10);

    final etas = EtaCalculator.compute(
      report: reportAt(2, reportedAt),
      stops: stops,
      now: DateTime(2026, 1, 1, 8, 12),
    );

    expect(etas, hasLength(5));
    expect(etas[0].isPassed, isTrue);
    expect(etas[0].label, 'Passé');
    expect(etas[1].isCurrent, isTrue);
    expect(etas[1].time, DateTime(2026, 1, 1, 8, 10));
    expect(etas[2].label, '08:16');
    expect(etas[3].label, '08:24');
    expect(etas[4].label, '08:28');
  });

  test('a report at the first stop has no passed stop', () {
    final DateTime reportedAt = DateTime(2026, 1, 1, 8, 10);

    final etas = EtaCalculator.compute(
      report: reportAt(1, reportedAt),
      stops: stops,
      now: DateTime(2026, 1, 1, 8, 11),
    );

    expect(etas.where((eta) => eta.isPassed), isEmpty);
    expect(etas.first.isCurrent, isTrue);
    expect(etas.map((eta) => eta.label), [
      '08:10',
      '08:15',
      '08:21',
      '08:29',
      '08:33',
    ]);
  });

  test('a report at the last stop produces no further ETA', () {
    final DateTime reportedAt = DateTime(2026, 1, 1, 8, 10);

    final etas = EtaCalculator.compute(
      report: reportAt(5, reportedAt),
      stops: stops,
      now: DateTime(2026, 1, 1, 8, 11),
    );

    expect(etas, hasLength(5));
    expect(etas.take(4).every((eta) => eta.isPassed), isTrue);
    expect(etas.last.isCurrent, isTrue);
    expect(etas.last.label, '08:10');
    expect(etas.where((eta) => eta.isUpcoming), isEmpty);
  });

  test('a stale report is treated as absent', () {
    final DateTime reportedAt = DateTime(2026, 1, 1, 7, 30);

    final etas = EtaCalculator.compute(
      report: reportAt(2, reportedAt),
      stops: stops,
      now: reportedAt.add(const Duration(minutes: 31)),
    );

    expect(etas, isEmpty);
  });

  test('a report exactly 30 minutes old is still recent', () {
    final DateTime reportedAt = DateTime(2026, 1, 1, 7, 40);

    final etas = EtaCalculator.compute(
      report: reportAt(2, reportedAt),
      stops: stops,
      now: reportedAt.add(const Duration(minutes: 30)),
    );

    expect(etas, isNotEmpty);
    expect(etas[2].label, '07:46');
  });

  test('minutesToNextStop counts from now and never goes negative', () {
    final etas = EtaCalculator.compute(
      report: reportAt(2, DateTime(2026, 1, 1, 8, 10)),
      stops: stops,
      now: DateTime(2026, 1, 1, 8, 12),
    );

    expect(EtaCalculator.nextStop(etas)?.stop.id, 3);
    expect(
      EtaCalculator.minutesToNextStop(
        etas: etas,
        now: DateTime(2026, 1, 1, 8, 12),
      ),
      4,
    );
    expect(
      EtaCalculator.minutesToNextStop(etas: etas, now: DateTime(2026, 1, 1, 9)),
      0,
    );
    expect(
      EtaCalculator.minutesToNextStop(etas: const [], now: DateTime(2026)),
      isNull,
    );
  });

  test('reportedStopName finds the stop or returns an empty string', () {
    final DateTime at = DateTime(2026, 1, 1, 8, 10);

    expect(
      EtaCalculator.reportedStopName(report: reportAt(2, at), stops: stops),
      'Centre-Ville',
    );
    expect(
      EtaCalculator.reportedStopName(report: reportAt(99, at), stops: stops),
      '',
    );
    expect(EtaCalculator.reportedStopName(report: null, stops: stops), '');
  });

  test('formatReportDate uses dd/MM/yyyy à HH:mm', () {
    expect(
      EtaCalculator.formatReportDate(reportAt(2, DateTime(2026, 3, 5, 8, 7))),
      '05/03/2026 à 08:07',
    );
    expect(EtaCalculator.formatReportDate(null), '');
  });

  test('an empty stop list returns no ETA', () {
    final etas = EtaCalculator.compute(
      report: reportAt(2, DateTime(2026, 1, 1, 8, 10)),
      stops: const [],
      now: DateTime(2026, 1, 1, 8, 12),
    );

    expect(etas, isEmpty);
  });
}
