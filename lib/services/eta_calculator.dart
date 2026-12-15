import 'package:intl/intl.dart';

import '../models/bus_stop.dart';
import '../models/report.dart';

/// How long a report stays relevant for ETA purposes.
///
/// The cahier does not give a number; 30 minutes is the documented default.
const Duration reportMaxAge = Duration(minutes: 30);

/// Minimum delay between two reports on the same line.
const Duration reportCooldown = Duration(minutes: 2);

enum StopEtaState { passed, current, upcoming }

/// One stop with the time the bus is expected there.
class StopEta {
  const StopEta({required this.stop, required this.state, this.time});

  final BusStop stop;
  final StopEtaState state;
  final DateTime? time;

  bool get isPassed => state == StopEtaState.passed;
  bool get isCurrent => state == StopEtaState.current;
  bool get isUpcoming => state == StopEtaState.upcoming;

  /// `Passé` for stops already served, `HH:mm` for the following ones.
  String get label {
    if (isPassed) return 'Passé';

    final DateTime? value = time;
    if (value == null) return '';

    return DateFormat('HH:mm').format(value.toLocal());
  }
}

/// Business rules around reports: recency, ETA and anti-spam.
///
/// Everything in this class is pure and unit-testable.
class EtaCalculator {
  /// A report older than [reportMaxAge] must be treated as absent.
  static bool isRecent(Report report, {DateTime? now}) {
    final DateTime reference = now ?? DateTime.now();

    return reference.difference(report.reportedAt) <= reportMaxAge;
  }

  /// One entry per stop, in order.
  ///
  /// Returns an empty list when the report is stale, when there are no stops,
  /// or when the reported stop cannot be found on the line.
  static List<StopEta> compute({
    required Report report,
    required List<BusStop> stops,
    DateTime? now,
  }) {
    if (stops.isEmpty) return const [];
    if (!isRecent(report, now: now)) return const [];

    final List<BusStop> ordered = [...stops]
      ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

    final int reportedIndex = ordered.indexWhere(
      (stop) => stop.id == report.stopId,
    );

    if (reportedIndex < 0) return const [];

    final List<StopEta> result = [];
    DateTime cursor = report.reportedAt;

    for (int i = 0; i < ordered.length; i++) {
      final BusStop stop = ordered[i];

      if (i < reportedIndex) {
        result.add(StopEta(stop: stop, state: StopEtaState.passed));
        continue;
      }

      if (i == reportedIndex) {
        result.add(
          StopEta(stop: stop, state: StopEtaState.current, time: cursor),
        );
        continue;
      }

      cursor = cursor.add(Duration(minutes: stop.minsFromPrev));
      result.add(
        StopEta(stop: stop, state: StopEtaState.upcoming, time: cursor),
      );
    }

    return result;
  }

  /// Remaining cooldown before a new report is allowed on the same line.
  ///
  /// Returns [Duration.zero] when the report is allowed. The remaining time is
  /// rounded up to the next whole second.
  static Duration canReport({DateTime? lastReportTime, DateTime? now}) {
    if (lastReportTime == null) return Duration.zero;

    final DateTime reference = now ?? DateTime.now();
    final Duration elapsed = reference.difference(lastReportTime);

    if (elapsed >= reportCooldown) return Duration.zero;

    final int remainingMicros =
        reportCooldown.inMicroseconds - elapsed.inMicroseconds;

    if (remainingMicros <= 0) return Duration.zero;

    final int seconds = (remainingMicros / Duration.microsecondsPerSecond)
        .ceil();

    return Duration(seconds: seconds);
  }
}
