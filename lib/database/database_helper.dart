import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import '../models/smartbin.dart';
import '../models/waste_category.dart';
import '../models/transaction.dart' as model;
import '../models/reward.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'smartbin.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        total_points INTEGER DEFAULT 0
      )
    ''');

    // Create smartbins table
    await db.execute('''
      CREATE TABLE smartbins (
        id INTEGER PRIMARY KEY,
        bin_identifier TEXT UNIQUE NOT NULL
      )
    ''');

    // Create waste_categories table
    await db.execute('''
      CREATE TABLE waste_categories (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        points_per_kg INTEGER NOT NULL
      )
    ''');

    // Create rewards table
    await db.execute('''
      CREATE TABLE rewards (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        required_points INTEGER NOT NULL
      )
    ''');

    // Create transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY,
        user_id INTEGER NOT NULL,
        smartbin_id INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        weight REAL NOT NULL,
        points_earned INTEGER NOT NULL,
        timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id),
        FOREIGN KEY (smartbin_id) REFERENCES smartbins(id),
        FOREIGN KEY (category_id) REFERENCES waste_categories(id)
      )
    ''');

    // Insert default waste categories
    await db.insert('waste_categories', {'name': 'organic', 'points_per_kg': 10});
    await db.insert('waste_categories', {'name': 'plastic', 'points_per_kg': 20});
    await db.insert('waste_categories', {'name': 'paper', 'points_per_kg': 15});
    await db.insert('waste_categories', {'name': 'metal', 'points_per_kg': 25});

    // Insert default rewards
    await db.insert('rewards', {
      'name': 'Free Coffee',
      'description': 'Get a free coffee at participating cafes',
      'required_points': 100
    });
    await db.insert('rewards', {
      'name': 'SmartBin T-Shirt',
      'description': 'Exclusive SmartBin branded t-shirt',
      'required_points': 500
    });
    await db.insert('rewards', {
      'name': 'Eco Bag',
      'description': 'Reusable eco-friendly shopping bag',
      'required_points': 300
    });
  }

  // User methods
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<List<User>> getUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users');
    return List.generate(maps.length, (i) {
      return User.fromMap(maps[i]);
    });
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update('users', user.toMap(),
        where: 'id = ?', whereArgs: [user.id]);
  }

  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // SmartBin methods
  Future<int> insertSmartBin(SmartBin smartBin) async {
    final db = await database;
    return await db.insert('smartbins', smartBin.toMap());
  }

  Future<List<SmartBin>> getSmartBins() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('smartbins');
    return List.generate(maps.length, (i) {
      return SmartBin.fromMap(maps[i]);
    });
  }

  Future<SmartBin?> getSmartBinByIdentifier(String identifier) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'smartbins',
      where: 'bin_identifier = ?',
      whereArgs: [identifier],
    );
    
    if (maps.isNotEmpty) {
      return SmartBin.fromMap(maps.first);
    }
    return null;
  }

  // WasteCategory methods
  Future<List<WasteCategory>> getWasteCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('waste_categories');
    return List.generate(maps.length, (i) {
      return WasteCategory.fromMap(maps[i]);
    });
  }

  Future<WasteCategory?> getWasteCategoryByName(String name) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'waste_categories',
      where: 'name = ?',
      whereArgs: [name],
    );
    
    if (maps.isNotEmpty) {
      return WasteCategory.fromMap(maps.first);
    }
    return null;
  }

  // Transaction methods
  Future<int> insertTransaction(model.Transaction transaction) async {
    final db = await database;
    int id = await db.insert('transactions', transaction.toMap());

    // Update user's total points
    await db.rawUpdate('''
      UPDATE users
      SET total_points = total_points + ?
      WHERE id = ?
    ''', [transaction.pointsEarned, transaction.userId]);

    return id;
  }

  Future<List<model.Transaction>> getTransactionsByUser(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'user_id = ?',
      orderBy: 'timestamp DESC',
      whereArgs: [userId],
    );
    return List.generate(maps.length, (i) {
      return model.Transaction.fromMap(maps[i]);
    });
  }

  Future<List<model.Transaction>> getAllTransactions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) {
      return model.Transaction.fromMap(maps[i]);
    });
  }

  // Reward methods
  Future<List<Reward>> getRewards() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('rewards');
    return List.generate(maps.length, (i) {
      return Reward.fromMap(maps[i]);
    });
  }

  // Get leaderboard - top users by points
  Future<List<User>> getLeaderboard() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      orderBy: 'total_points DESC',
      limit: 10,
    );
    return List.generate(maps.length, (i) {
      return User.fromMap(maps[i]);
    });
  }

  // Get user by ID
  Future<User?> getUserById(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
    
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }
}