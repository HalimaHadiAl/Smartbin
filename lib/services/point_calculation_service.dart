import 'package:smartbin_app/database/database_helper.dart';
import 'package:smartbin_app/models/transaction.dart';
import 'package:smartbin_app/models/waste_category.dart';

class PointCalculationService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  int calculatePoints(double weight, int categoryPointsPerKg) {
    return (weight * categoryPointsPerKg).round();
  }

  Future<int> recordTransaction(int userId, int smartbinId, int categoryId, double weight) async {
    WasteCategory? category = await _dbHelper.getWasteCategoryByName(
      // Get the name of the category to fetch it from the database
      (await _dbHelper.getWasteCategories()).firstWhere((c) => c.id == categoryId).name
    );

    if (category != null) {
      int pointsEarned = calculatePoints(weight, category.pointsPerKg);

      Transaction transaction = Transaction(
        userId: userId,
        smartbinId: smartbinId,
        categoryId: categoryId,
        weight: weight,
        pointsEarned: pointsEarned,
        timestamp: DateTime.now(),
      );

      await _dbHelper.insertTransaction(transaction);
      return pointsEarned;
    }

    return 0;
  }
}