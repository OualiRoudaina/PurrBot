import 'package:flutter/foundation.dart';
import '../models/food_inventory.dart';
import '../models/food_distribution.dart';
import '../services/database_service_unified.dart';
import '../services/arduino_service.dart';

class FoodProvider with ChangeNotifier {
  final DatabaseServiceUnified _dbService = DatabaseServiceUnified();
  final ArduinoService _arduinoService = ArduinoService();

  FoodInventory? _inventory;
  bool _isLoading = false;
  bool _isConnected = false;
  double _defaultQuantity = 50.0; // Quantité par défaut en grammes

  FoodInventory? get inventory => _inventory;
  bool get isLoading => _isLoading;
  bool get isConnected => _isConnected;
  double get defaultQuantity => _defaultQuantity;

  FoodProvider() {
    loadInventory();
    checkConnection();
  }

  Future<void> loadInventory() async {
    _isLoading = true;
    notifyListeners();

    _inventory = await _dbService.getFoodInventory();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> checkConnection() async {
    _isConnected = await _arduinoService.checkConnection();
    notifyListeners();
  }

  Future<bool> distributeFood({double? quantity}) async {
    final qty = quantity ?? _defaultQuantity;
    
    if (_inventory == null || _inventory!.remainingQuantity < qty) {
      return false;
    }

    _isLoading = true;
    notifyListeners();

    // Essayer de distribuer via Arduino
    bool success = await _arduinoService.distributeFood(qty);

    if (success) {
      // Mettre à jour la base de données
      final newRemaining = _inventory!.remainingQuantity - qty;
      await _dbService.updateFoodInventory(newRemaining);
      
      // Ajouter à l'historique
      await _dbService.addFoodDistribution(
        FoodDistribution(
          date: DateTime.now(),
          quantity: qty,
          type: 'manual',
        ),
      );

      await loadInventory();
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<void> refillFood(double quantity) async {
    await _dbService.refillFood(quantity);
    await loadInventory();
  }

  void setDefaultQuantity(double quantity) {
    _defaultQuantity = quantity;
    notifyListeners();
  }

  Future<void> syncWithArduino() async {
    final remaining = await _arduinoService.getRemainingFood();
    if (remaining != null && _inventory != null) {
      await _dbService.updateFoodInventory(remaining);
      await loadInventory();
    }
  }

  Future<double> getTotalDistributedToday() async {
    return await _dbService.getTotalDistributedToday();
  }

  Future<double> getTotalDistributedThisWeek() async {
    return await _dbService.getTotalDistributedThisWeek();
  }
}

