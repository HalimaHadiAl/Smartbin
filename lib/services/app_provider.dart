import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../database/database_helper.dart';
import '../models/user.dart';

class AppProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  User? _currentUser;

  User? get currentUser => _currentUser;

  Future<void> initializeApp() async {
    await _loadOrInitializeUser();
  }

  Future<void> _loadOrInitializeUser() async {
    List<User> users = await _dbHelper.getUsers();

    if (users.isEmpty) {
      // Generate a unique device-based ID for the user
      String deviceId = await _getDeviceId();
      String defaultName = "User";

      User newUser = User(
        name: defaultName,
        email: 'user_$deviceId@smartbin.local',  // Using device ID in email format
        totalPoints: 0,
      );
      await _dbHelper.insertUser(newUser);
      users = await _dbHelper.getUsers();
    }

    _currentUser = users.first;
    notifyListeners();
  }

  Future<String> _getDeviceId() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id; // Using Android ID
    } catch (e) {
      // Fallback to a random identifier if device info fails
      return 'DEVICE_${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  Future<void> setCurrentUser(User user) async {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> updateUserPoints(int newPoints) async {
    if (_currentUser != null) {
      _currentUser!.totalPoints = newPoints;
      await _dbHelper.updateUser(_currentUser!);
      notifyListeners();
    }
  }

  Future<void> updateUserName(String newName) async {
    if (_currentUser != null) {
      _currentUser!.name = newName;
      await _dbHelper.updateUser(_currentUser!);
      notifyListeners();
    }
  }

  Future<void> resetUserData() async {
    if (_currentUser != null) {
      _currentUser!.totalPoints = 0;
      _currentUser!.name = "User";
      await _dbHelper.updateUser(_currentUser!);
      notifyListeners();
    }
  }
}