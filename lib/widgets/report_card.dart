import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/report_entry.dart';
import '../theme/app_colors.dart';
import 'crowd_chip.dart';
import 'status_badge.dart';

/// Card for one report in the Home screen's recent-reports section.
///
/// Shows the line, the stop, the status, the crowd level and the time.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.entry});

  final ReportEntry entry;

  @override
  Widget build(BuildContext context) {
    final String status = entry.report.status;
    final Color color = StatusBadge.colorFor(status);
    final String time = DateFormat('HH:mm')
        .format(entry.report.reportedAt.toLocal());

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.notifications_active_outlined,
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${entry.lineCode} • ${entry.lineName}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        entry.stopName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                    StatusBadge(status: status, dense: true),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Text(
                      'Affluence : ',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    CrowdChip(level: entry.report.crowdLevel),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
