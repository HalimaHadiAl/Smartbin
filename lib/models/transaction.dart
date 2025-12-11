class Transaction {
  int? id;
  int userId;
  int smartbinId;
  int categoryId;
  double weight;
  int pointsEarned;
  DateTime timestamp;

  Transaction({
    this.id,
    required this.userId,
    required this.smartbinId,
    required this.categoryId,
    required this.weight,
    required this.pointsEarned,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'smartbin_id': smartbinId,
      'category_id': categoryId,
      'weight': weight,
      'points_earned': pointsEarned,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      userId: map['user_id']?.toInt() ?? 0,
      smartbinId: map['smartbin_id']?.toInt() ?? 0,
      categoryId: map['category_id']?.toInt() ?? 0,
      weight: map['weight']?.toDouble() ?? 0.0,
      pointsEarned: map['points_earned']?.toInt() ?? 0,
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}