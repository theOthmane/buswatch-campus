import 'package:material_ui/material_ui.dart';

import '../models/bus_stop.dart';
import '../services/eta_calculator.dart';
import '../theme/app_colors.dart';

/// One row of the vertical stop timeline on the line detail screen.
///
/// A null [eta] means the stop has no ETA to show (no recent report).
class StopTimelineItem extends StatelessWidget {
  const StopTimelineItem({
    super.key,
    required this.stop,
    required this.isLast,
    this.eta,
  });

  final BusStop stop;
  final bool isLast;
  final StopEta? eta;

  Color get _markerColor {
    final StopEta? value = eta;
    if (value == null) return Colors.grey.shade400;
    if (value.isPassed) return AppColors.teal;
    if (value.isCurrent) return AppColors.primaryBlue;
    return AppColors.orange;
  }

  String? get _label {
    final StopEta? value = eta;
    if (value == null) return null;
    if (value.isPassed) return 'Passé';
    if (value.isUpcoming) return value.label;

    final DateTime? time = value.time;
    if (time == null) return null;

    final int minutes = DateTime.now().difference(time).inMinutes;
    return '- ${minutes < 0 ? 0 : minutes} min';
  }

  @override
  Widget build(BuildContext context) {
    final StopEta? value = eta;
    final bool isCurrent = value?.isCurrent ?? false;
    final bool isPassed = value?.isPassed ?? false;
    final String? label = _label;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: isCurrent ? 22 : 15,
                  height: isCurrent ? 22 : 15,
                  margin: EdgeInsets.only(top: isCurrent ? 0 : 3),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.primaryBlue
                        : isPassed
                        ? AppColors.teal
                        : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: _markerColor, width: 2),
                  ),
                  child: isCurrent
                      ? const Icon(
                          Icons.directions_bus_rounded,
                          size: 13,
                          color: Colors.white,
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: Colors.grey.shade300),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 8 : 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          stop.name,
                          style: TextStyle(
                            color: AppColors.navy,
                            fontSize: 14,
                            fontWeight: isCurrent
                                ? FontWeight.bold
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withValues(
                              alpha: 0.10,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Bus ici',
                            style: TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else if (label != null)
                        Text(
                          label,
                          style: TextStyle(
                            color: isPassed
                                ? Colors.grey.shade600
                                : AppColors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  if (isCurrent && value != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Signalé à ${value.label}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
