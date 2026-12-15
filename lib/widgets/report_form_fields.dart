import 'package:material_ui/material_ui.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../theme/app_colors.dart';

/// Heading used inside the report form.
class FormSectionTitle extends StatelessWidget {
  const FormSectionTitle({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryBlue.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: AppColors.primaryBlue, size: 23),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dropdown used to pick the bus line.
class LineSelector extends StatelessWidget {
  const LineSelector({
    super.key,
    required this.lines,
    required this.selectedId,
    required this.onSelected,
  });

  final List<BusLine> lines;
  final int? selectedId;
  final ValueChanged<BusLine> onSelected;

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) {
      return Text(
        'Aucune ligne disponible.',
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      );
    }

    BusLine? current;
    for (final BusLine line in lines) {
      if (line.id == selectedId) current = line;
    }

    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: AppColors.cardBorder),
    );

    return DropdownButtonFormField<BusLine>(
      initialValue: current,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: 'Choisir une ligne',
        filled: true,
        fillColor: Colors.white,
        border: border,
        enabledBorder: border,
      ),
      items: [
        for (final BusLine line in lines)
          DropdownMenuItem<BusLine>(
            value: line,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorFromHex(line.colorHex).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    line.code,
                    style: TextStyle(
                      color: colorFromHex(line.colorHex),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    line.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
      onChanged: (line) {
        if (line != null) onSelected(line);
      },
    );
  }
}

/// Stops of the selected line as choice chips.
class StopSelector extends StatelessWidget {
  const StopSelector({
    super.key,
    required this.stops,
    required this.selectedId,
    required this.onSelected,
  });

  final List<BusStop> stops;
  final int? selectedId;
  final ValueChanged<BusStop> onSelected;

  @override
  Widget build(BuildContext context) {
    if (stops.isEmpty) {
      return Text(
        'Aucun arrêt disponible pour cette ligne.',
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final BusStop stop in stops)
          ChoiceChip(
            avatar: Icon(
              Icons.location_on_rounded,
              size: 18,
              color: selectedId == stop.id
                  ? AppColors.primaryBlue
                  : Colors.grey.shade600,
            ),
            label: Text(stop.name),
            selected: selectedId == stop.id,
            showCheckmark: false,
            selectedColor: AppColors.primaryBlue.withValues(alpha: 0.10),
            backgroundColor: Colors.white,
            side: BorderSide(
              color: selectedId == stop.id
                  ? AppColors.primaryBlue
                  : Colors.grey.shade300,
              width: selectedId == stop.id ? 1.6 : 1,
            ),
            labelStyle: TextStyle(
              fontSize: 13,
              color: AppColors.navy,
              fontWeight: selectedId == stop.id
                  ? FontWeight.bold
                  : FontWeight.w500,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            onSelected: (_) => onSelected(stop),
          ),
      ],
    );
  }
}
