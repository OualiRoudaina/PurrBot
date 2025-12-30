import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_distribution.dart';
import '../models/food_inventory.dart';
import '../models/user.dart';
import 'dart:convert';

/// Service de base de données pour le web utilisant SharedPreferences
class DatabaseServiceWeb {
  static final DatabaseServiceWeb _instance = DatabaseServiceWeb._internal();
  factory DatabaseServiceWeb() => _instance;
  DatabaseServiceWeb._internal();

  Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  // User operations
  Future<User?> getUserByUsername(String username) async {
    try {
      final prefs = await _prefs;
      final usersJson = prefs.getString('users') ?? '[]';
      final List<dynamic> users = json.decode(usersJson);
      
      for (var userMap in users) {
        if (userMap['username'] == username) {
          return User(
            id: userMap['id'],
            username: userMap['username'],
            password: userMap['password'],
          );
        }
      }
      return null;
    } catch (e) {
      print('Erreur lors de la recherche de l\'utilisateur: $e');
      return null;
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
    try {
      final prefs = await _prefs;
      final inventoryJson = prefs.getString('food_inventory');
      if (inventoryJson == null) {
        // Initialiser avec des valeurs par défaut
        final defaultInventory = FoodInventory(
          totalQuantity: 1000.0,
          remainingQuantity: 1000.0,
          lastUpdated: DateTime.now(),
        );
        await _saveFoodInventory(defaultInventory);
        return defaultInventory;
      }
      final Map<String, dynamic> map = json.decode(inventoryJson);
      return FoodInventory.fromMap(map);
    } catch (e) {
      print('Erreur lors de la récupération de l\'inventaire: $e');
      return null;
    }
  }

  Future<void> updateFoodInventory(double remainingQuantity) async {
    try {
      final inventory = await getFoodInventory();
      if (inventory != null) {
        final updated = FoodInventory(
          id: inventory.id,
          totalQuantity: inventory.totalQuantity,
          remainingQuantity: remainingQuantity,
          lastUpdated: DateTime.now(),
        );
        await _saveFoodInventory(updated);
      }
    } catch (e) {
      print('Erreur lors de la mise à jour de l\'inventaire: $e');
    }
  }

  Future<void> _saveFoodInventory(FoodInventory inventory) async {
    final prefs = await _prefs;
    await prefs.setString('food_inventory', json.encode(inventory.toMap()));
  }

  Future<void> refillFood(double quantity) async {
    try {
      final inventory = await getFoodInventory();
      if (inventory != null) {
        final newTotal = inventory.totalQuantity + quantity;
        final newRemaining = inventory.remainingQuantity + quantity;
        final updated = FoodInventory(
          id: inventory.id,
          totalQuantity: newTotal,
          remainingQuantity: newRemaining,
          lastUpdated: DateTime.now(),
        );
        await _saveFoodInventory(updated);
      }
    } catch (e) {
      print('Erreur lors du remplissage: $e');
    }
  }

  // Food Distribution operations
  Future<void> addFoodDistribution(FoodDistribution distribution) async {
    try {
      final prefs = await _prefs;
      final distributionsJson = prefs.getString('food_distributions') ?? '[]';
      final List<dynamic> distributions = json.decode(distributionsJson);
      
      distributions.add(distribution.toMap());
      
      await prefs.setString('food_distributions', json.encode(distributions));
    } catch (e) {
      print('Erreur lors de l\'ajout de la distribution: $e');
    }
  }

  Future<List<FoodDistribution>> getFoodDistributions({
    int? limit,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final prefs = await _prefs;
      final distributionsJson = prefs.getString('food_distributions') ?? '[]';
      final List<dynamic> distributions = json.decode(distributionsJson);
      
      List<FoodDistribution> result = distributions
          .map((map) => FoodDistribution.fromMap(Map<String, dynamic>.from(map)))
          .toList();

      // Filtrer par date si nécessaire
      if (startDate != null || endDate != null) {
        result = result.where((dist) {
          if (startDate != null && dist.date.isBefore(startDate)) return false;
          if (endDate != null && dist.date.isAfter(endDate)) return false;
          return true;
        }).toList();
      }

      // Trier par date décroissante
      result.sort((a, b) => b.date.compareTo(a.date));

      // Limiter si nécessaire
      if (limit != null && limit > 0) {
        result = result.take(limit).toList();
      }

      return result;
    } catch (e) {
      print('Erreur lors de la récupération des distributions: $e');
      return [];
    }
  }

  Future<double> getTotalDistributedToday() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final distributions = await getFoodDistributions();
      double total = 0;
      for (var dist in distributions) {
        if (dist.date.isAfter(startOfDay) && dist.date.isBefore(endOfDay)) {
          total += dist.quantity;
        }
      }
      return total;
    } catch (e) {
      print('Erreur lors du calcul du total aujourd\'hui: $e');
      return 0.0;
    }
  }

  Future<double> getTotalDistributedThisWeek() async {
    try {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

      final distributions = await getFoodDistributions();
      double total = 0;
      for (var dist in distributions) {
        if (dist.date.isAfter(startOfWeek)) {
          total += dist.quantity;
        }
      }
      return total;
    } catch (e) {
      print('Erreur lors du calcul du total cette semaine: $e');
      return 0.0;
    }
  }

  Future<List<Map<String, dynamic>>> getDailyDistributionLast7Days() async {
    try {
      final now = DateTime.now();
      final distributions = await getFoodDistributions();
      
      Map<String, double> dailyTotals = {};
      for (var dist in distributions) {
        if (dist.date.isAfter(now.subtract(const Duration(days: 7)))) {
          final dayKey = '${dist.date.year}-${dist.date.month.toString().padLeft(2, '0')}-${dist.date.day.toString().padLeft(2, '0')}';
          dailyTotals[dayKey] = (dailyTotals[dayKey] ?? 0) + dist.quantity;
        }
      }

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
    } catch (e) {
      print('Erreur lors de la récupération des données quotidiennes: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getWeeklyDistributionLast4Weeks() async {
    try {
      final now = DateTime.now();
      final startDate = now.subtract(const Duration(days: 28));
      final distributions = await getFoodDistributions();

      Map<int, double> weeklyTotals = {};
      for (var dist in distributions) {
        if (dist.date.isAfter(startDate)) {
          final weekNumber = ((dist.date.difference(startDate).inDays) / 7).floor();
          weeklyTotals[weekNumber] = (weeklyTotals[weekNumber] ?? 0) + dist.quantity;
        }
      }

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
    } catch (e) {
      print('Erreur lors de la récupération des données hebdomadaires: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getMonthlyDistributionLast12Months() async {
    try {
      final now = DateTime.now();
      final startDate = now.subtract(const Duration(days: 365));
      final distributions = await getFoodDistributions();

      Map<String, double> monthlyTotals = {};
      for (var dist in distributions) {
        if (dist.date.isAfter(startDate)) {
          final monthKey = '${dist.date.year}-${dist.date.month.toString().padLeft(2, '0')}';
          monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0) + dist.quantity;
        }
      }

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
    } catch (e) {
      print('Erreur lors de la récupération des données mensuelles: $e');
      return [];
    }
  }

  // Initialiser les données par défaut
  Future<void> initializeDefaultData() async {
    try {
      final prefs = await _prefs;
      
      // Vérifier si les données existent déjà
      if (prefs.containsKey('users')) return;
      
      // Créer l'utilisateur admin
      final users = [
        {
          'id': 1,
          'username': 'admin',
          'password': 'admin123',
        }
      ];
      await prefs.setString('users', json.encode(users));
      
      // Initialiser l'inventaire
      final inventory = FoodInventory(
        totalQuantity: 1000.0,
        remainingQuantity: 1000.0,
        lastUpdated: DateTime.now(),
      );
      await prefs.setString('food_inventory', json.encode(inventory.toMap()));
      
      // Initialiser les distributions (vide)
      await prefs.setString('food_distributions', '[]');
      
      print('Données par défaut initialisées');
    } catch (e) {
      print('Erreur lors de l\'initialisation des données: $e');
    }
  }
}

