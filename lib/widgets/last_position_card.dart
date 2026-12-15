import 'package:material_ui/material_ui.dart';

import '../models/report.dart';
import '../theme/app_colors.dart';
import 'crowd_chip.dart';
import 'status_badge.dart';

/// "Dernière position connue" card on the line detail screen.
class LastPositionCard extends StatelessWidget {
  const LastPositionCard({
    super.key,
    required this.report,
    required this.hasRecentReport,
    required this.stopName,
    required this.formattedDate,
  });

  final Report? report;
  final bool hasRecentReport;
  final String stopName;
  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    final Report? value = report;

    if (value == null || !hasRecentReport) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_outlined,
                color: Colors.grey,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'Aucune position connue pour cette ligne.',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.my_location_rounded,
                color: AppColors.primaryBlue,
                size: 20,
              ),
              SizedBox(width: 9),
              Text(
                'Dernière position connue',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  stopName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'Statut du bus',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const Spacer(),
              StatusBadge(status: value.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Affluence :',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const Spacer(),
              CrowdChip(level: value.crowdLevel),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 15,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 7),
              Text(
                'Dernier signalement : $formattedDate',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'ETA théorique calculée selon les durées entre les arrêts. '
            'Ce n’est pas une position GPS en temps réel.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
