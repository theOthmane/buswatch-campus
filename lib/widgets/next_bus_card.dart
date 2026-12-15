import 'package:material_ui/material_ui.dart';

import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../theme/app_colors.dart';
import 'crowd_chip.dart';
import 'status_badge.dart';

/// "Prochain bus" summary shown at the top of the line detail screen.
class NextBusCard extends StatelessWidget {
  const NextBusCard({
    super.key,
    required this.report,
    required this.hasRecentReport,
    required this.next,
    required this.minutesToNext,
  });

  final Report? report;
  final bool hasRecentReport;
  final StopEta? next;
  final int? minutesToNext;

  @override
  Widget build(BuildContext context) {
    if (!hasRecentReport || report == null) {
      return _card(
        child: Row(
          children: [
            _iconBox(Icons.location_off_outlined, Colors.grey),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aucun signalement récent',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Les horaires reviennent dès qu’un étudiant signale le bus.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (report!.status == 'PANNE') {
      return _card(
        child: Row(
          children: [
            _iconBox(Icons.warning_amber_rounded, Colors.red),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bus en panne',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Aucune arrivée estimée pour le moment.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            StatusBadge(status: report!.status, dense: true),
          ],
        ),
      );
    }

    final StopEta? upcoming = next;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.directions_bus_rounded,
                color: AppColors.primaryBlue,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Prochain bus',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (upcoming == null)
            const Text(
              'Le bus est arrivé au terminus.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  minutesToNext == null ? '—' : '$minutesToNext',
                  style: const TextStyle(
                    fontSize: 38,
                    height: 1,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(width: 4),
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Text(
                    'min',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    upcoming.label,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 10),
          if (upcoming != null)
            Text(
              '${upcoming.stop.name} • arrivée estimée à ${upcoming.label}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Affluence : ',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              CrowdChip(level: report!.crowdLevel),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: color, size: 25),
    );
  }
}
