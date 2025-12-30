import 'package:flutter/foundation.dart';
import '../models/food_distribution.dart';
import '../models/food_inventory.dart';
import '../models/user.dart';
import 'database_service.dart';
import 'database_service_web.dart';

/// Service de base de données unifié qui utilise le bon backend selon la plateforme
class DatabaseServiceUnified {
  static final DatabaseServiceUnified _instance = DatabaseServiceUnified._internal();
  factory DatabaseServiceUnified() => _instance;
  DatabaseServiceUnified._internal();

  // Utiliser le service web sur le web, sinon utiliser sqflite
  dynamic get _service => kIsWeb 
      ? DatabaseServiceWeb() 
      : DatabaseService();

  // Initialiser les données par défaut
  Future<void> initialize() async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      await webService.initializeDefaultData();
    }
  }

  // User operations
  Future<User?> getUserByUsername(String username) async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      return await webService.getUserByUsername(username);
    } else {
      final service = _service as DatabaseService;
      return await service.getUserByUsername(username);
    }
  }

  Future<bool> authenticateUser(String username, String password) async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      return await webService.authenticateUser(username, password);
    } else {
      final service = _service as DatabaseService;
      return await service.authenticateUser(username, password);
    }
  }

  // Food Inventory operations
  Future<FoodInventory?> getFoodInventory() async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      return await webService.getFoodInventory();
    } else {
      final service = _service as DatabaseService;
      return await service.getFoodInventory();
    }
  }

  Future<void> updateFoodInventory(double remainingQuantity) async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      await webService.updateFoodInventory(remainingQuantity);
    } else {
      final service = _service as DatabaseService;
      await service.updateFoodInventory(remainingQuantity);
    }
  }

  Future<void> refillFood(double quantity) async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      await webService.refillFood(quantity);
    } else {
      final service = _service as DatabaseService;
      await service.refillFood(quantity);
    }
  }

  // Food Distribution operations
  Future<void> addFoodDistribution(FoodDistribution distribution) async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      await webService.addFoodDistribution(distribution);
    } else {
      final service = _service as DatabaseService;
      await service.addFoodDistribution(distribution);
    }
  }

  Future<List<FoodDistribution>> getFoodDistributions({
    int? limit,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      return await webService.getFoodDistributions(
        limit: limit,
        startDate: startDate,
        endDate: endDate,
      );
    } else {
      final service = _service as DatabaseService;
      return await service.getFoodDistributions(
        limit: limit,
        startDate: startDate,
        endDate: endDate,
      );
    }
  }

  Future<double> getTotalDistributedToday() async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      return await webService.getTotalDistributedToday();
    } else {
      final service = _service as DatabaseService;
      return await service.getTotalDistributedToday();
    }
  }

  Future<double> getTotalDistributedThisWeek() async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      return await webService.getTotalDistributedThisWeek();
    } else {
      final service = _service as DatabaseService;
      return await service.getTotalDistributedThisWeek();
    }
  }

  Future<List<Map<String, dynamic>>> getDailyDistributionLast7Days() async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      return await webService.getDailyDistributionLast7Days();
    } else {
      final service = _service as DatabaseService;
      return await service.getDailyDistributionLast7Days();
    }
  }

  Future<List<Map<String, dynamic>>> getWeeklyDistributionLast4Weeks() async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      return await webService.getWeeklyDistributionLast4Weeks();
    } else {
      final service = _service as DatabaseService;
      return await service.getWeeklyDistributionLast4Weeks();
    }
  }

  Future<List<Map<String, dynamic>>> getMonthlyDistributionLast12Months() async {
    if (kIsWeb) {
      final webService = _service as DatabaseServiceWeb;
      return await webService.getMonthlyDistributionLast12Months();
    } else {
      final service = _service as DatabaseService;
      return await service.getMonthlyDistributionLast12Months();
    }
  }
}

