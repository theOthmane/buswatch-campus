import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'status_badge.dart';

ChoiceChip _chip({
  required String label,
  required IconData icon,
  required Color color,
  required bool selected,
  required VoidCallback onTap,
}) {
  return ChoiceChip(
    avatar: Icon(
      icon,
      size: 18,
      color: selected ? color : Colors.grey.shade600,
    ),
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    checkmarkColor: color,
    selectedColor: color.withValues(alpha: 0.12),
    backgroundColor: Colors.white,
    side: BorderSide(
      color: selected ? color : Colors.grey.shade300,
      width: selected ? 1.6 : 1,
    ),
    labelStyle: TextStyle(
      fontSize: 13,
      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
      color: selected ? color : AppColors.navy,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    onSelected: (_) => onTap(),
  );
}

/// Four statuses as choice chips; each pairs an icon and a label with its colour.
class StatusSelector extends StatelessWidget {
  const StatusSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String> onSelected;

  static const List<({String value, String label, IconData icon})> _options = [
    (value: 'PASSAGE', label: 'En passage', icon: Icons.check_circle_outline),
    (value: 'COMPLET', label: 'Complet', icon: Icons.people_alt_rounded),
    (value: 'RETARD', label: 'En retard', icon: Icons.access_time_rounded),
    (value: 'PANNE', label: 'En panne', icon: Icons.warning_amber_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final option in _options)
          _chip(
            label: option.label,
            icon: option.icon,
            color: StatusBadge.colorFor(option.value),
            selected: selected == option.value,
            onTap: () => onSelected(option.value),
          ),
      ],
    );
  }
}

/// Three crowd levels as choice chips.
class CrowdSelector extends StatelessWidget {
  const CrowdSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int? selected;
  final ValueChanged<int> onSelected;

  static const List<({int value, String label, IconData icon})> _options = [
    (value: 1, label: 'Faible', icon: Icons.person_outline),
    (value: 2, label: 'Moyenne', icon: Icons.people_outline),
    (value: 3, label: 'Élevée', icon: Icons.groups_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final option in _options)
          _chip(
            label: option.label,
            icon: option.icon,
            color: AppColors.primaryBlue,
            selected: selected == option.value,
            onTap: () => onSelected(option.value),
          ),
      ],
    );
  }
}
