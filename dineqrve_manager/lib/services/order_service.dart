import 'package:dineqrve_manager/models/order.dart';
import 'package:dineqrve_manager/services/api_service.dart';

class OrderService {
  // Get all orders
  static Future<List<Order>> getOrders() async {
    try {
      final response = await ApiService.get('orders');

      if (response['success'] == true) {
        List<Order> orders = [];
        for (var item in response['data']) {
          orders.add(Order.fromJson(item));
        }
        return orders;
      } else {
        throw Exception(response['error'] ?? 'Failed to fetch orders');
      }
    } catch (e) {
      print('OrderService Error: $e');
      rethrow;
    }
  }

  // Update order status
  static Future<bool> updateOrderStatus(int orderId, String status) async {
    try {
      final response = await ApiService.put('orders/$orderId/status', {
        'status': status,
      });

      return response['success'] == true;
    } catch (e) {
      print('Update status error: $e');
      return false;
    }
  }

  // Get today's orders count
  static Future<int> getTodayOrdersCount() async {
    try {
      final orders = await getOrders();
      final now = DateTime.now();
      final todayOrders = orders.where((order) {
        return order.createdAt.year == now.year &&
            order.createdAt.month == now.month &&
            order.createdAt.day == now.day;
      }).toList();

      return todayOrders.length;
    } catch (e) {
      return 0;
    }
  }

  // Get pending orders count
  static Future<int> getPendingOrdersCount() async {
    try {
      final orders = await getOrders();
      return orders.where((order) => order.status == 'pending').length;
    } catch (e) {
      return 0;
    }
  }
}
