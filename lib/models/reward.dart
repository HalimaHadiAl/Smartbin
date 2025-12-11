class Reward {
  int? id;
  String name;
  String? description;
  int requiredPoints;

  Reward({
    this.id,
    required this.name,
    this.description,
    required this.requiredPoints,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'required_points': requiredPoints,
    };
  }

  factory Reward.fromMap(Map<String, dynamic> map) {
    return Reward(
      id: map['id'],
      name: map['name'] ?? '',
      description: map['description'],
      requiredPoints: map['required_points']?.toInt() ?? 0,
    );
  }
}