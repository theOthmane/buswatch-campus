import '../models/bus_line.dart';
import '../models/bus_stop.dart';

/// Pure search over lines, their code, their name and their stop names.
///
/// Kept out of the widgets so it can be unit-tested without a database.
class LineSearch {
  static const Map<String, String> _accentFolding = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'á': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'í': 'i',
    'ô': 'o',
    'ö': 'o',
    'ó': 'o',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ú': 'u',
    'ç': 'c',
  };

  /// Lowercases and removes accents so "bibliotheque" matches "Bibliothèque".
  static String normalize(String value) {
    var result = value.toLowerCase();
    _accentFolding.forEach((accented, plain) {
      result = result.replaceAll(accented, plain);
    });
    return result.trim();
  }

  static List<BusLine> filter({
    required List<BusLine> lines,
    required Map<int, List<BusStop>> stopsByLine,
    required String query,
  }) {
    final String normalizedQuery = normalize(query);

    if (normalizedQuery.isEmpty) return lines;

    return lines.where((line) {
      if (normalize(line.code).contains(normalizedQuery)) return true;
      if (normalize(line.name).contains(normalizedQuery)) return true;

      final List<BusStop> stops = stopsByLine[line.id] ?? const <BusStop>[];

      return stops.any(
        (stop) => normalize(stop.name).contains(normalizedQuery),
      );
    }).toList();
  }
}
