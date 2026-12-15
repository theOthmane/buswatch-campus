import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report_entry.dart';
import '../theme/app_colors.dart';
import '../widgets/error_state.dart';
import 'add_report_screen.dart';
import 'home_tab.dart';
import 'line_detail_screen.dart';
import 'lines_tab.dart';

/// App shell: bottom navigation with Home and Lines, plus the main report
/// action.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final BusRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<BusLine> lines = [];
  Map<int, List<BusStop>> stopsByLine = {};
  List<ReportEntry> reports = [];

  int tabIndex = 0;
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final List<BusLine> loadedLines = await widget.repository.getLines();
      final Map<int, List<BusStop>> loadedStops = await widget.repository
          .getStopsByLine();
      final List<ReportEntry> loadedReports = await widget.repository
          .getRecentReports();

      if (!mounted) return;

      setState(() {
        lines = loadedLines;
        stopsByLine = loadedStops;
        reports = loadedReports;
        isLoading = false;
        hasError = false;
      });
    } catch (error) {
      debugPrint('HomeScreen load failed: $error');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  Future<void> retry() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    await loadData();
  }

  Future<void> openLine(BusLine line) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LineDetailScreen(repository: widget.repository, line: line),
      ),
    );

    if (!mounted) return;

    await loadData();
  }

  Future<void> openReportForm() async {
    final bool? saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ReportFormScreen(repository: widget.repository),
      ),
    );

    if (saved != true || !mounted) return;

    await loadData();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signalement enregistré.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: const Row(
          children: [
            Icon(
              Icons.directions_bus_rounded,
              color: AppColors.primaryBlue,
              size: 27,
            ),
            SizedBox(width: 9),
            Text(
              'BusWatch Campus',
              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
          ],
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
                onRetry: retry,
                message:
                    'Impossible de charger les lignes et les signalements.',
              ),
            )
          : IndexedStack(
              index: tabIndex,
              children: [
                HomeTab(
                  lines: lines,
                  stopsByLine: stopsByLine,
                  reports: reports,
                  onRefresh: loadData,
                  onOpenLine: openLine,
                ),
                LinesTab(
                  lines: lines,
                  stopsByLine: stopsByLine,
                  onRefresh: loadData,
                  onOpenLine: openLine,
                ),
              ],
            ),
      floatingActionButton: isLoading || hasError
          ? null
          : FloatingActionButton.extended(
              onPressed: openReportForm,
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Signaler un bus',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (index) => setState(() => tabIndex = index),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.softBlue,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_bus_outlined),
            selectedIcon: Icon(Icons.directions_bus_rounded),
            label: 'Lignes',
          ),
        ],
      ),
    );
  }
}
