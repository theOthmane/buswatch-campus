import 'package:material_ui/material_ui.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report_entry.dart';
import '../services/line_search.dart';
import '../theme/app_colors.dart';
import '../widgets/line_card.dart';
import '../widgets/line_search_field.dart';
import '../widgets/report_card.dart';
import '../widgets/section_title.dart';

/// Home tab: welcome banner, search, lines and recent reports.
class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.lines,
    required this.stopsByLine,
    required this.reports,
    required this.onRefresh,
    required this.onOpenLine,
  });

  final List<BusLine> lines;
  final Map<int, List<BusStop>> stopsByLine;
  final List<ReportEntry> reports;
  final Future<void> Function() onRefresh;
  final ValueChanged<BusLine> onOpenLine;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String searchQuery = '';

  List<BusLine> get filteredLines {
    return LineSearch.filter(
      lines: widget.lines,
      stopsByLine: widget.stopsByLine,
      query: searchQuery,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<BusLine> lines = filteredLines;

    // Rows are built lazily by ListView.builder; each entry creates one row.
    final List<Widget Function()> rows = [
      _buildWelcomeHeader,
      () => const SizedBox(height: 17),
      () => LineSearchField(
        hintText: 'Rechercher une ligne ou un arrêt...',
        initialText: searchQuery,
        onChanged: (value) => setState(() => searchQuery = value),
      ),
      () => const SizedBox(height: 25),
      () => const SectionTitle(
        title: 'Lignes disponibles',
        subtitle: 'Choisissez une ligne pour consulter son trajet.',
      ),
      if (lines.isEmpty)
        () => _buildEmpty(
          icon: Icons.search_off_rounded,
          title: 'Aucune ligne trouvée.',
          subtitle: 'Essayez un autre nom ou arrêt.',
        )
      else
        for (final BusLine line in lines)
          () => LineCard(line: line, onTap: () => widget.onOpenLine(line)),
      () => const SizedBox(height: 15),
      () => const SectionTitle(
        title: 'Signalements récents',
        subtitle: 'Les dernières informations partagées.',
      ),
      if (widget.reports.isEmpty)
        () => _buildEmpty(
          icon: Icons.notifications_none_rounded,
          title: 'Aucun signalement pour le moment.',
          subtitle: 'Soyez le premier à signaler un bus.',
        )
      else
        for (final ReportEntry entry in widget.reports)
          () => ReportCard(entry: entry),
      () => const SizedBox(height: 15),
      () => Center(
        child: Text(
          'BusWatch Campus • EST Nador',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
        ),
      ),
    ];

    return RefreshIndicator(
      color: AppColors.primaryBlue,
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 90),
        itemCount: rows.length,
        itemBuilder: (context, index) => rows[index](),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -20,
            child: Icon(
              Icons.directions_bus_rounded,
              size: 115,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bienvenue !',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Consultez les lignes et suivez les bus du campus.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 17),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.school_outlined, color: Colors.white, size: 16),
                    SizedBox(width: 7),
                    Text(
                      'EST Nador',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: Colors.grey.shade400),
          const SizedBox(height: 9),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
