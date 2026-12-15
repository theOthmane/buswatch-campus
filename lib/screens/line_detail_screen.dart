import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../theme/app_colors.dart';
import '../widgets/error_state.dart';
import '../widgets/last_position_card.dart';
import '../widgets/line_route_header.dart';
import '../widgets/next_bus_card.dart';
import '../widgets/stop_timeline_item.dart';
import 'add_report_screen.dart';

/// Detail screen for a single bus line: next bus, last known position and the
/// ordered list of stops drawn as a vertical timeline.
class LineDetailScreen extends StatefulWidget {
  const LineDetailScreen({
    super.key,
    required this.repository,
    required this.line,
  });

  final BusRepository repository;
  final BusLine line;

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  List<BusStop> stops = [];
  List<StopEta> etas = [];
  Report? latestReport;

  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadBusInfo();
  }

  Future<void> loadBusInfo() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final int lineId = widget.line.id!;

      final List<BusStop> loadedStops = await widget.repository.getStops(
        lineId,
      );
      final Report? loadedReport = await widget.repository.getLatestReport(
        lineId,
      );

      if (!mounted) return;

      setState(() {
        stops = loadedStops;
        latestReport = loadedReport;
        etas = loadedReport == null
            ? const []
            : EtaCalculator.compute(report: loadedReport, stops: loadedStops);
        isLoading = false;
      });
    } catch (error) {
      debugPrint('LineDetailScreen load failed: $error');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  Future<void> openReportForm() async {
    final bool? saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ReportFormScreen(
          repository: widget.repository,
          line: widget.line,
          stops: stops,
        ),
      ),
    );

    if (saved != true || !mounted) return;

    await loadBusInfo();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signalement enregistré.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool get hasRecentReport => etas.isNotEmpty;

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: AppColors.cardBorder),
  );

  Widget _sectionHeading(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: AppColors.navy,
      ),
    );
  }

  /// Rows of the page, built lazily by the outer ListView.builder.
  List<Widget Function()> _buildRows() {
    final StopEta? next = EtaCalculator.nextStop(etas);

    return [
      () => LineRouteHeader(line: widget.line),
      () => const SizedBox(height: 16),
      () => NextBusCard(
        report: latestReport,
        hasRecentReport: hasRecentReport,
        next: next,
        minutesToNext: EtaCalculator.minutesToNextStop(
          etas: etas,
          now: DateTime.now(),
        ),
      ),
      () => const SizedBox(height: 22),
      () => _sectionHeading('Informations du bus'),
      () => const SizedBox(height: 12),
      () => LastPositionCard(
        report: latestReport,
        hasRecentReport: hasRecentReport,
        stopName: EtaCalculator.reportedStopName(
          report: latestReport,
          stops: stops,
        ),
        formattedDate: EtaCalculator.formatReportDate(latestReport),
      ),
      () => const SizedBox(height: 22),
      () => _sectionHeading('Itinéraire de la ligne'),
      () => const SizedBox(height: 5),
      () => Text(
        '${stops.length} arrêts sur cet itinéraire',
        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
      ),
      () => const SizedBox(height: 12),
      if (stops.isEmpty)
        () => Container(
          padding: const EdgeInsets.all(20),
          decoration: _cardDecoration,
          child: const Text('Aucun arrêt disponible pour cette ligne.'),
        )
      else
        () => Container(
          padding: const EdgeInsets.fromLTRB(17, 18, 17, 6),
          decoration: _cardDecoration,
          child: ListView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stops.length,
            itemBuilder: (context, index) => StopTimelineItem(
              stop: stops[index],
              isLast: index == stops.length - 1,
              eta: etas.length == stops.length ? etas[index] : null,
            ),
          ),
        ),
      () => const SizedBox(height: 15),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget Function()> rows = _buildRows();

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.navy),
        title: Text(
          widget.line.code,
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            )
          : hasError
          ? Padding(
              padding: const EdgeInsets.all(18),
              child: ErrorState(
                onRetry: loadBusInfo,
                message: 'Impossible de charger cette ligne.',
              ),
            )
          : RefreshIndicator(
              color: AppColors.primaryBlue,
              onRefresh: loadBusInfo,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 25),
                itemCount: rows.length,
                itemBuilder: (context, index) => rows[index](),
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SizedBox(
            height: 53,
            child: FilledButton.icon(
              onPressed: stops.isEmpty || hasError ? null : openReportForm,
              icon: const Icon(Icons.add_alert_rounded),
              label: const Text(
                'Signaler un bus',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
