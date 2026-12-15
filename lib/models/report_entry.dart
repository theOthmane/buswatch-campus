import 'report.dart';

/// One recent report joined with the line and stop it refers to.
///
/// Produced by the repository so the UI never has to join tables itself.
class ReportEntry {
  const ReportEntry({
    required this.report,
    required this.lineCode,
    required this.lineName,
    required this.stopName,
  });

  final Report report;
  final String lineCode;
  final String lineName;
  final String stopName;
}
