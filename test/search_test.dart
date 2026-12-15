import 'package:buswatch_campus/models/bus_line.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/services/line_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const List<BusLine> lines = [
    BusLine(
      id: 1,
      code: 'L12',
      name: 'Gare — Centre-Ville — EST Nador',
      startPoint: 'Gare Routière',
      endPoint: 'Faculté des Sciences',
      colorHex: '#1E6BB0',
    ),
    BusLine(
      id: 2,
      code: 'L14',
      name: 'Port — Marché Central',
      startPoint: 'Port',
      endPoint: 'Marché Central',
      colorHex: '#2BB5A0',
    ),
    BusLine(
      id: 3,
      code: 'L21',
      name: 'Cité Universitaire — Marché Central',
      startPoint: 'Cité Universitaire',
      endPoint: 'Marché Central',
      colorHex: '#D64545',
    ),
  ];

  const Map<int, List<BusStop>> stopsByLine = {
    1: [
      BusStop(
        id: 1,
        lineId: 1,
        name: 'Bibliothèque',
        stopOrder: 1,
        minsFromPrev: 0,
      ),
    ],
    2: [
      BusStop(
        id: 2,
        lineId: 2,
        name: 'Marché Central',
        stopOrder: 1,
        minsFromPrev: 0,
      ),
    ],
    3: [
      BusStop(
        id: 3,
        lineId: 3,
        name: 'Bibliothèque',
        stopOrder: 1,
        minsFromPrev: 0,
      ),
    ],
  };

  List<BusLine> search(String query) {
    return LineSearch.filter(
      lines: lines,
      stopsByLine: stopsByLine,
      query: query,
    );
  }

  test('an empty query returns every line', () {
    expect(search(''), hasLength(3));
    expect(search('   '), hasLength(3));
  });

  test('a line code narrows the list', () {
    final result = search('L12');

    expect(result, hasLength(1));
    expect(result.single.code, 'L12');
  });

  test('a line name narrows the list, case-insensitively', () {
    final result = search('port');

    expect(result, hasLength(1));
    expect(result.single.code, 'L14');
  });

  test('a stop name returns every line that serves it', () {
    final result = search('marché central');

    expect(result.map((line) => line.code), ['L14', 'L21']);
  });

  test('accents are folded, so bibliotheque matches Bibliothèque', () {
    final result = search('bibliotheque');

    expect(result.map((line) => line.code), ['L12', 'L21']);
  });

  test('an unknown query returns no line', () {
    expect(search('aéroport'), isEmpty);
  });

  test('normalize lowercases and removes accents', () {
    expect(LineSearch.normalize('  Bibliothèque '), 'bibliotheque');
    expect(LineSearch.normalize('Cité Universitaire'), 'cite universitaire');
  });
}
