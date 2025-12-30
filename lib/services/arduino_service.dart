import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ArduinoService {
  static final ArduinoService _instance = ArduinoService._internal();
  factory ArduinoService() => _instance;
  ArduinoService._internal();

  String? _arduinoUrl;

  Future<String?> getArduinoUrl() async {
    if (_arduinoUrl != null) return _arduinoUrl;
    final prefs = await SharedPreferences.getInstance();
    _arduinoUrl = prefs.getString('arduino_url');
    return _arduinoUrl;
  }

  Future<void> setArduinoUrl(String url) async {
    _arduinoUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('arduino_url', url);
  }

  Future<bool> checkConnection() async {
    final url = await getArduinoUrl();
    if (url == null || url.isEmpty) return false;

    try {
      final response = await http
          .get(Uri.parse('$url/status'))
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getStatus() async {
    final url = await getArduinoUrl();
    if (url == null || url.isEmpty) return null;

    try {
      final response = await http
          .get(Uri.parse('$url/status'))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  Future<bool> distributeFood(double quantity) async {
    final url = await getArduinoUrl();
    if (url == null || url.isEmpty) return false;

    try {
      final response = await http
          .post(
            Uri.parse('$url/distribute'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'quantity': quantity}),
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<double?> getRemainingFood() async {
    final url = await getArduinoUrl();
    if (url == null || url.isEmpty) return null;

    try {
      final response = await http
          .get(Uri.parse('$url/food-level'))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        return (data['remaining'] as num?)?.toDouble();
      }
    } catch (e) {
      return null;
    }
    return null;
  }
}

