import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/analytics.dart';

class AIService {
  static const String baseUrl =
      'https://web-production-4c9c0.up.railway.app/api/ai';

  // Get popular items
  static Future<List<PopularItem>> getPopularItems() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/popular'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final List<dynamic> items = jsonResponse['data'] ?? [];
        return items.map((json) => PopularItem.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('❌ Error getting popular items: $e');
      return [];
    }
  }

  // Get peak hours
  static Future<List<PeakHour>> getPeakHours() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/peak-hours'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final List<dynamic> hours = jsonResponse['data'] ?? [];
        return hours.map((json) => PeakHour.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('❌ Error getting peak hours: $e');
      return [];
    }
  }

  // Get sales prediction
  static Future<SalesPrediction?> getSalesPrediction() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/prediction'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        final data = jsonResponse['data'];
        if (data != null) {
          return SalesPrediction.fromJson(data);
        }
      }
      return null;
    } catch (e) {
      print('❌ Error getting prediction: $e');
      return null;
    }
  }

  // Run AI analysis manually
  static Future<bool> runAnalysis() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/analyze'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error running analysis: $e');
      return false;
    }
  }
}
