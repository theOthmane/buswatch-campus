/// A bus line, as stored in `bus_lines`.
class BusLine {
  const BusLine({
    this.id,
    required this.code,
    required this.name,
    required this.startPoint,
    required this.endPoint,
    required this.colorHex,
  });

  final int? id;
  final String code;
  final String name;
  final String startPoint;
  final String endPoint;
  final String colorHex;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'start_point': startPoint,
      'end_point': endPoint,
      'color_hex': colorHex,
    };
  }

  factory BusLine.fromMap(Map<String, dynamic> map) {
    return BusLine(
      id: map['id'] as int?,
      code: map['code'] as String? ?? '',
      name: map['name'] as String,
      startPoint: map['start_point'] as String? ?? '',
      endPoint: map['end_point'] as String? ?? '',
      colorHex: map['color_hex'] as String? ?? '#2878C7',
    );
  }
}
