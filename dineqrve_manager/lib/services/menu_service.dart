import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/menu_item.dart';

class MenuService {
  static const String baseUrl =
      'https://web-production-4c9c0.up.railway.app/api/menu';

  // GET all menu items
  static Future<List<MenuItem>> fetchMenuItems() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => MenuItem.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load menu items: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching menu items: $e');
      rethrow;
    }
  }

  // GET single menu item
  static Future<MenuItem> fetchMenuItemById(int id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$id'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MenuItem.fromJson(data);
      } else {
        throw Exception('Failed to load menu item: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching menu item: $e');
      rethrow;
    }
  }

  // CREATE new menu item
  static Future<int> createMenuItem(MenuItem menuItem) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(menuItem.toJson()),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['id'] as int;
      } else {
        throw Exception('Failed to create menu item: ${response.statusCode}');
      }
    } catch (e) {
      print('Error creating menu item: $e');
      rethrow;
    }
  }

  // UPDATE menu item
  static Future<void> updateMenuItem(MenuItem menuItem) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/${menuItem.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(menuItem.toJson()),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update menu item: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updating menu item: $e');
      rethrow;
    }
  }

  // DELETE menu item
  static Future<void> deleteMenuItem(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));

      if (response.statusCode != 200) {
        throw Exception('Failed to delete menu item: ${response.statusCode}');
      }
    } catch (e) {
      print('Error deleting menu item: $e');
      rethrow;
    }
  }
}
