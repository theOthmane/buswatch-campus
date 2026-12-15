import 'package:material_ui/material_ui.dart';

/// Shared palette for BusWatch Campus.
///
/// Screens and widgets read their colours from here so the look and feel can
/// be adjusted in one place.
abstract final class AppColors {
  static const Color navy = Color(0xFF17365D);
  static const Color primaryBlue = Color(0xFF2878C7);
  static const Color pageBackground = Color(0xFFF4F7FC);
  static const Color cardBorder = Color(0xFFE8EDF5);
  static const Color softBlue = Color(0xFFE8F3FF);
  static const Color muted = Color(0xFF6B7A90);
  static const Color teal = Color(0xFF2BB5A0);
  static const Color orange = Color(0xFFF0922B);
}

/// Parses a `#RRGGBB` value coming from the database.
Color colorFromHex(String? hex, {Color fallback = AppColors.primaryBlue}) {
  if (hex == null) return fallback;

  var value = hex.trim().replaceFirst('#', '');
  if (value.length == 6) value = 'FF$value';

  final int? parsed = int.tryParse(value, radix: 16);

  return parsed == null ? fallback : Color(parsed);
}
