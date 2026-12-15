import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Rounded search box shared by the home and lines tabs.
class LineSearchField extends StatelessWidget {
  const LineSearchField({
    super.key,
    required this.hintText,
    required this.onChanged,
    this.initialText = '',
  });

  final String hintText;
  final ValueChanged<String> onChanged;

  /// Current query, so the box keeps its text when the lazy list rebuilds it.
  final String initialText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialText,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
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
}
