import 'package:material_ui/material_ui.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../services/line_search.dart';
import '../theme/app_colors.dart';
import '../widgets/line_card.dart';
import '../widgets/section_title.dart';

/// Lines tab: the full list of lines with its own search field.
class LinesTab extends StatefulWidget {
  const LinesTab({
    super.key,
    required this.lines,
    required this.stopsByLine,
    required this.onRefresh,
    required this.onOpenLine,
  });

  final List<BusLine> lines;
  final Map<int, List<BusStop>> stopsByLine;
  final Future<void> Function() onRefresh;
  final ValueChanged<BusLine> onOpenLine;

  @override
  State<LinesTab> createState() => _LinesTabState();
}

class _LinesTabState extends State<LinesTab> {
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
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navy, AppColors.teal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.route_rounded,
                    color: Colors.white,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Toutes les lignes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.lines.length} lignes • EST Nador',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Code, nom de ligne ou arrêt...',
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
          ),
          const SizedBox(height: 22),
          SectionTitle(
            title: 'Lignes disponibles',
            subtitle: searchQuery.isEmpty
                ? 'Touchez une ligne pour voir ses arrêts et ses horaires.'
                : '${filteredLines.length} résultat(s) pour « $searchQuery ».',
          ),
          if (filteredLines.isEmpty)
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 40,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Aucune ligne trouvée.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Essayez un autre code, nom ou arrêt.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            ...filteredLines.map(
              (line) =>
                  LineCard(line: line, onTap: () => widget.onOpenLine(line)),
            ),
        ],
      ),
    );
  }
}
