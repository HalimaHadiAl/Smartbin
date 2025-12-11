class WasteCategory {
  int? id;
  String name;
  int pointsPerKg;

  WasteCategory({
    this.id,
    required this.name,
    required this.pointsPerKg,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'points_per_kg': pointsPerKg,
    };
  }

  factory WasteCategory.fromMap(Map<String, dynamic> map) {
    return WasteCategory(
      id: map['id'],
      name: map['name'] ?? '',
      pointsPerKg: map['points_per_kg']?.toInt() ?? 0,
    );
  }
}