import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Small pill showing a report status.
///
/// The colour is always paired with the status label so the four statuses stay
/// distinguishable without relying on colour alone.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.dense = false});

  final String status;
  final bool dense;

  static Color colorFor(String status) {
    switch (status) {
      case 'PASSAGE':
        return const Color(0xFF1E9E6A);
      case 'COMPLET':
        return const Color(0xFFF0922B);
      case 'RETARD':
        return const Color(0xFF7B4FD6);
      case 'PANNE':
        return const Color(0xFFD93A3A);
      default:
        return AppColors.primaryBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color color = colorFor(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 12,
        vertical: dense ? 3 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: dense ? 9 : 11,
            ),
          ),
        ],
      ),
    );
  }
}
