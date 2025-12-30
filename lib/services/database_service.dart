import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../models/food_distribution.dart';
import '../models/food_inventory.dart';
import '../models/user.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path;
    if (kIsWeb) {
      // Pour le web, utiliser un chemin simple
      path = 'cat_feeder.db';
    } else {
      // Pour les autres plateformes, utiliser le chemin standard
      path = join(await getDatabasesPath(), 'cat_feeder.db');
    }
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onOpen: (db) async {
        // Vérifier si l'utilisateur admin existe, sinon le créer
        try {
          final userCount = await db.rawQuery('SELECT COUNT(*) as count FROM users');
          if (userCount.isNotEmpty && (userCount.first['count'] as int) == 0) {
            await db.insert('users', {
              'username': 'admin',
              'password': 'admin123',
            });
          }
        } catch (e) {
          print('Erreur lors de la vérification des utilisateurs: $e');
        }
        
        // Vérifier si l'inventaire existe, sinon l'initialiser
        try {
          final inventoryCount = await db.rawQuery('SELECT COUNT(*) as count FROM food_inventory');
          if (inventoryCount.isNotEmpty && (inventoryCount.first['count'] as int) == 0) {
            await db.insert('food_inventory', {
              'totalQuantity': 1000.0,
              'remainingQuantity': 1000.0,
              'lastUpdated': DateTime.now().toIso8601String(),
            });
          }
        } catch (e) {
          print('Erreur lors de la vérification de l\'inventaire: $e');
        }
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Table des utilisateurs
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // Table de l'inventaire de nourriture
    await db.execute('''
      CREATE TABLE food_inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        totalQuantity REAL NOT NULL,
        remainingQuantity REAL NOT NULL,
        lastUpdated TEXT NOT NULL
      )
    ''');

    // Table des distributions
    await db.execute('''
      CREATE TABLE food_distributions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        quantity REAL NOT NULL,
        type TEXT NOT NULL
      )
    ''');

    // Créer un utilisateur par défaut
    await db.insert('users', {
      'username': 'admin',
      'password': 'admin123', // En production, utiliser un hash
    });

    // Initialiser l'inventaire avec 1000g
    await db.insert('food_inventory', {
      'totalQuantity': 1000.0,
      'remainingQuantity': 1000.0,
      'lastUpdated': DateTime.now().toIso8601String(),
    });
  }

  // User operations
  Future<User?> getUserByUsername(String username) async {
    try {
      final db = await database;
      print('Base de données obtenue, recherche de l\'utilisateur: $username');
      final maps = await db.query(
        'users',
        where: 'username = ?',
        whereArgs: [username],
      );
      print('Nombre d\'utilisateurs trouvés: ${maps.length}');
      if (maps.isEmpty) return null;
      return User.fromMap(maps.first);
    } catch (e, stackTrace) {
      print('Erreur lors de la recherche de l\'utilisateur: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<bool> authenticateUser(String username, String password) async {
    try {
      print('Tentative de connexion pour: $username');
      final user = await getUserByUsername(username);
      if (user == null) {
        print('Utilisateur non trouvé: $username');
        return false;
      }
      print('Utilisateur trouvé, vérification du mot de passe...');
      final isValid = user.password == password;
      print('Mot de passe valide: $isValid');
      return isValid;
    } catch (e, stackTrace) {
      print('Erreur lors de l\'authentification: $e');
      print('Stack trace: $stackTrace');
      return false;
    }
  }

  // Food Inventory operations
  Future<FoodInventory?> getFoodInventory() async {
    final db = await database;
    final maps = await db.query('food_inventory', orderBy: 'id DESC', limit: 1);
    if (maps.isEmpty) return null;
    return FoodInventory.fromMap(maps.first);
  }

  Future<void> updateFoodInventory(double remainingQuantity) async {
    final db = await database;
    final inventory = await getFoodInventory();
    if (inventory != null) {
      await db.update(
        'food_inventory',
        {
          'remainingQuantity': remainingQuantity,
          'lastUpdated': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [inventory.id],
      );
    } else {
      await db.insert('food_inventory', {
        'totalQuantity': 1000.0,
        'remainingQuantity': remainingQuantity,
        'lastUpdated': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<void> refillFood(double quantity) async {
    final db = await database;
    final inventory = await getFoodInventory();
    if (inventory != null) {
      final newTotal = inventory.totalQuantity + quantity;
      final newRemaining = inventory.remainingQuantity + quantity;
      await db.update(
        'food_inventory',
        {
          'totalQuantity': newTotal,
          'remainingQuantity': newRemaining,
          'lastUpdated': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [inventory.id],
      );
    }
  }

  // Food Distribution operations
  Future<void> addFoodDistribution(FoodDistribution distribution) async {
    final db = await database;
    await db.insert('food_distributions', distribution.toMap());
  }

  Future<List<FoodDistribution>> getFoodDistributions({
    int? limit,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String query = 'SELECT * FROM food_distributions';
    List<dynamic> whereArgs = [];

    if (startDate != null || endDate != null) {
      List<String> conditions = [];
      if (startDate != null) {
        conditions.add('date >= ?');
        whereArgs.add(startDate.toIso8601String());
      }
      if (endDate != null) {
        conditions.add('date <= ?');
        whereArgs.add(endDate.toIso8601String());
      }
      query += ' WHERE ${conditions.join(' AND ')}';
    }

    query += ' ORDER BY date DESC';
    if (limit != null) {
      query += ' LIMIT $limit';
    }

    final maps = await db.rawQuery(query, whereArgs);
    return maps.map((map) => FoodDistribution.fromMap(map)).toList();
  }

  Future<double> getTotalDistributedToday() async {
    final db = await database;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final maps = await db.query(
      'food_distributions',
      columns: ['quantity'],
      where: 'date >= ? AND date < ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );

    double total = 0;
    for (var map in maps) {
      total += map['quantity'] as double;
    }
    return total;
  }

  Future<double> getTotalDistributedThisWeek() async {
    final db = await database;
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    startOfWeek.subtract(Duration(days: startOfWeek.day - 1));

    final maps = await db.query(
      'food_distributions',
      columns: ['quantity'],
      where: 'date >= ?',
      whereArgs: [startOfWeek.toIso8601String()],
    );

    double total = 0;
    for (var map in maps) {
      total += map['quantity'] as double;
    }
    return total;
  }

  // Obtenir les données pour les 7 derniers jours
  Future<List<Map<String, dynamic>>> getDailyDistributionLast7Days() async {
    final db = await database;
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 7));
    
    final maps = await db.query(
      'food_distributions',
      where: 'date >= ?',
      whereArgs: [startDate.toIso8601String()],
    );

    // Grouper par jour
    Map<String, double> dailyTotals = {};
    for (var map in maps) {
      final date = DateTime.parse(map['date'] as String);
      final dayKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      dailyTotals[dayKey] = (dailyTotals[dayKey] ?? 0) + (map['quantity'] as double);
    }

    // Créer une liste pour les 7 derniers jours
    List<Map<String, dynamic>> result = [];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      result.add({
        'date': date,
        'quantity': dailyTotals[dayKey] ?? 0.0,
      });
    }
    return result;
  }

  // Obtenir les données pour les 4 dernières semaines
  Future<List<Map<String, dynamic>>> getWeeklyDistributionLast4Weeks() async {
    final db = await database;
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 28));
    
    final maps = await db.query(
      'food_distributions',
      where: 'date >= ?',
      whereArgs: [startDate.toIso8601String()],
    );

    // Grouper par semaine
    Map<int, double> weeklyTotals = {};
    for (var map in maps) {
      final date = DateTime.parse(map['date'] as String);
      final weekNumber = ((date.difference(startDate).inDays) / 7).floor();
      weeklyTotals[weekNumber] = (weeklyTotals[weekNumber] ?? 0) + (map['quantity'] as double);
    }

    // Créer une liste pour les 4 dernières semaines
    List<Map<String, dynamic>> result = [];
    for (int i = 3; i >= 0; i--) {
      final weekStart = now.subtract(Duration(days: (i + 1) * 7));
      final weekNumber = ((weekStart.difference(startDate).inDays) / 7).floor();
      result.add({
        'week': weekStart,
        'quantity': weeklyTotals[weekNumber] ?? 0.0,
      });
    }
    return result;
  }

  // Obtenir les données pour les 12 derniers mois
  Future<List<Map<String, dynamic>>> getMonthlyDistributionLast12Months() async {
    final db = await database;
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 365));
    
    final maps = await db.query(
      'food_distributions',
      where: 'date >= ?',
      whereArgs: [startDate.toIso8601String()],
    );

    // Grouper par mois
    Map<String, double> monthlyTotals = {};
    for (var map in maps) {
      final date = DateTime.parse(map['date'] as String);
      final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0) + (map['quantity'] as double);
    }

    // Créer une liste pour les 12 derniers mois
    List<Map<String, dynamic>> result = [];
    for (int i = 11; i >= 0; i--) {
      final date = now.subtract(Duration(days: i * 30));
      final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      result.add({
        'month': date,
        'quantity': monthlyTotals[monthKey] ?? 0.0,
      });
    }
    return result;
  }
}

