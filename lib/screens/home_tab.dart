import 'package:material_ui/material_ui.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report_entry.dart';
import '../services/line_search.dart';
import '../theme/app_colors.dart';
import '../widgets/line_card.dart';
import '../widgets/report_card.dart';
import '../widgets/section_title.dart';

/// Home tab: welcome banner, key figures, search, lines and recent reports.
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
    return RefreshIndicator(
      color: AppColors.primaryBlue,
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 90),
        children: [
          _buildWelcomeHeader(),
          const SizedBox(height: 17),
          Row(
            children: [
              _buildStatCard(
                icon: Icons.route_rounded,
                value: '${widget.lines.length}',
                label: 'Lignes disponibles',
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                icon: Icons.notifications_active_outlined,
                value: '${widget.reports.length}',
                label: 'Signalements',
              ),
            ],
          ),
          const SizedBox(height: 25),
          _buildSearchField(),
          const SizedBox(height: 25),
          const SectionTitle(
            title: 'Lignes disponibles',
            subtitle: 'Choisissez une ligne pour consulter son trajet.',
          ),
          if (filteredLines.isEmpty)
            _buildEmpty(
              icon: Icons.search_off_rounded,
              title: 'Aucune ligne trouvée.',
              subtitle: 'Essayez un autre nom ou arrêt.',
            )
          else
            ...filteredLines.map(
              (line) =>
                  LineCard(line: line, onTap: () => widget.onOpenLine(line)),
            ),
          const SizedBox(height: 15),
          const SectionTitle(
            title: 'Signalements récents',
            subtitle: 'Les dernières informations partagées.',
          ),
          if (widget.reports.isEmpty)
            _buildEmpty(
              icon: Icons.notifications_none_rounded,
              title: 'Aucun signalement pour le moment.',
              subtitle: 'Soyez le premier à signaler un bus.',
            )
          else
            ...widget.reports.map((entry) => ReportCard(entry: entry)),
          const SizedBox(height: 15),
          Center(
            child: Text(
              'BusWatch Campus • EST Nador',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            ),
          ),
        ],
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

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primaryBlue, size: 23),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      onChanged: (value) => setState(() => searchQuery = value),
      decoration: InputDecoration(
        hintText: 'Rechercher une ligne ou un arrêt...',
        hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.primaryBlue,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.4,
          ),
        ),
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
