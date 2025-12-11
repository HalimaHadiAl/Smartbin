class User {
  int? id;
  String name;
  String email;
  int totalPoints;

  User({
    this.id,
    required this.name,
    required this.email,
    this.totalPoints = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'total_points': totalPoints,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      totalPoints: map['total_points']?.toInt() ?? 0,
    );
  }
}