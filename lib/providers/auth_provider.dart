import 'package:flutter/foundation.dart';
import '../services/database_service_unified.dart';

class AuthProvider with ChangeNotifier {
  final DatabaseServiceUnified _dbService = DatabaseServiceUnified();
  bool _isAuthenticated = false;
  String? _currentUsername;

  bool get isAuthenticated => _isAuthenticated;
  String? get currentUsername => _currentUsername;

  Future<bool> login(String username, String password) async {
    // Vérification statique (sans base de données)
    debugPrint('Tentative de connexion pour: $username');
    
    // Simuler un petit délai pour l'animation
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Vérifier les identifiants statiques
    const validUsername = 'admin';
    const validPassword = 'admin123';
    
    if (username == validUsername && password == validPassword) {
      debugPrint('Connexion réussie pour: $username');
      _isAuthenticated = true;
      _currentUsername = username;
      notifyListeners();
      return true;
    } else {
      debugPrint('Échec de la connexion - Identifiants incorrects');
      return false;
    }
  }

  void logout() {
    _isAuthenticated = false;
    _currentUsername = null;
    notifyListeners();
  }
}

