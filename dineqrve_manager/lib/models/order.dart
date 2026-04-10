import 'package:flutter/material.dart';

class OrderItem {
  final String name;
  final int quantity;
  final double price;
  final String? specialInstructions;

  OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
    this.specialInstructions,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    // Safely parse price (handle String or num)
    double price = 0.0;
    if (json['price'] is String) {
      price = double.tryParse(json['price']) ?? 0.0;
    } else if (json['price'] is num) {
      price = (json['price'] as num).toDouble();
    }

    // Safely parse quantity
    int quantity = 0;
    if (json['quantity'] is String) {
      quantity = int.tryParse(json['quantity']) ?? 0;
    } else if (json['quantity'] is num) {
      quantity = (json['quantity'] as num).toInt();
    }

    return OrderItem(
      name: json['name']?.toString() ?? '',
      quantity: quantity,
      price: price,
      specialInstructions: json['special_instructions']?.toString(),
    );
  }
}

class Order {
  final int id;
  final String? tableNumber;
  final String? customerName;
  final double totalPrice;
  final String status;
  final String paymentStatus;
  final String? paymentMethod;
  final String orderType;
  final DateTime createdAt;
  final List<OrderItem> items; // Add this

  Order({
    required this.id,
    this.tableNumber,
    this.customerName,
    required this.totalPrice,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    required this.orderType,
    required this.createdAt,
    required this.items, // Add this
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    // Parse items safely
    List<OrderItem> orderItems = [];
    if (json['items'] != null && json['items'] is List) {
      orderItems = (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList();
    }

    // Parse total price safely
    double total = 0.0;
    if (json['total_price'] is String) {
      total = double.tryParse(json['total_price']) ?? 0.0;
    } else if (json['total_price'] is num) {
      total = (json['total_price'] as num).toDouble();
    }

    return Order(
      id: json['id'] ?? 0,
      tableNumber: json['table_number']?.toString(),
      customerName: json['customer_name']?.toString(),
      totalPrice: total,
      status: json['status']?.toString() ?? 'pending',
      paymentStatus: json['payment_status']?.toString() ?? 'pending',
      paymentMethod: json['payment_method']?.toString(),
      orderType: json['order_type']?.toString() ?? 'dine_in',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      items: orderItems,
    );
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  // Order Type Display
  String get orderTypeDisplay {
    return orderType == 'takeaway' ? 'Takeaway' : 'Dine-in';
  }

  // Order Type Icon
  IconData get orderTypeIcon {
    return orderType == 'takeaway'
        ? Icons.shopping_bag
        : Icons.table_restaurant;
  }

  // Order Type Color
  Color get orderTypeColor {
    return orderType == 'takeaway' ? Colors.orange : Colors.blue;
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'preparing':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData get statusIcon {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'preparing':
        return Icons.restaurant;
      case 'pending':
        return Icons.access_time;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.question_mark;
    }
  }

  Color get paymentStatusColor {
    switch (paymentStatus.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData get paymentStatusIcon {
    switch (paymentStatus.toLowerCase()) {
      case 'paid':
        return Icons.payment;
      case 'pending':
        return Icons.pending;
      case 'failed':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  String get preparationType {
    return orderType == 'takeaway' ? 'Takeaway (Packaged)' : 'Dine-in (Plate)';
  }
}
