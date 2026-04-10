import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {
  static const String baseUrl =
      'https://web-production-4c9c0.up.railway.app/api/payments';

  // Process cash payment
  static Future<Map<String, dynamic>> processCashPayment(
      int orderId, double amount,
      {double? receivedAmount}) async {
    try {
      print('💵 Processing cash payment for order $orderId: RM $amount');

      final response = await http.post(
        Uri.parse('$baseUrl/cash'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'order_id': orderId,
          'amount': amount,
          'received_amount': receivedAmount ?? amount,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Cash payment recorded: $data');
        return {'success': true, ...data};
      } else {
        print('❌ Cash payment failed: ${response.body}');
        return {'success': false, 'error': 'Payment failed'};
      }
    } catch (e) {
      print('❌ Error processing cash payment: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // Create ToyyibPay bill
  static Future<Map<String, dynamic>> createToyyibPayBill(
      int orderId, String customerName, double amount,
      {String? email, String? phone}) async {
    try {
      print('🧾 Creating ToyyibPay bill for order $orderId');

      final response = await http.post(
        Uri.parse('$baseUrl/toyyibpay/create'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'order_id': orderId,
          'customer_name': customerName,
          'customer_email': email ?? '',
          'customer_phone': phone ?? '',
          'amount': amount,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ ToyyibPay bill created: $data');
        return {'success': true, ...data};
      } else {
        print('❌ ToyyibPay failed: ${response.body}');
        return {'success': false, 'error': 'Failed to create payment bill'};
      }
    } catch (e) {
      print('❌ Error creating ToyyibPay bill: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // Generate QR payment
  static Map<String, dynamic> generateQRPayment(int orderId, double amount,
      {String type = 'duitnow'}) {
    final qrData = {
      'order_id': orderId,
      'amount': amount,
      'reference': 'QR${DateTime.now().millisecondsSinceEpoch}',
      'type': type,
    };

    final qrString = json.encode(qrData);
    final qrImageUrl =
        'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=$qrString';

    return {
      'success': true,
      'qr_data': qrData,
      'qr_image': qrImageUrl,
      'amount': amount,
      'order_id': orderId,
    };
  }

  // Check payment status
  static Future<Map<String, dynamic>> checkPaymentStatus(int orderId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/status/$orderId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'payment_status': 'unknown'};
      }
    } catch (e) {
      print('❌ Error checking payment status: $e');
      return {'payment_status': 'unknown', 'error': e.toString()};
    }
  }

  // Get payment methods list
  static List<Map<String, dynamic>> getPaymentMethods() {
    return [
      {
        'id': 'fpx',
        'name': 'FPX',
        'description': 'Online Banking',
        'icon': Icons.account_balance,
        'color': Colors.blue,
      },
      {
        'id': 'tng',
        'name': 'Touch \'n Go',
        'description': 'eWallet',
        'icon': Icons.phone_android,
        'color': Colors.purple,
      },
      {
        'id': 'qr',
        'name': 'QR Pay',
        'description': 'DuitNow QR',
        'icon': Icons.qr_code_scanner,
        'color': Colors.green,
      },
      {
        'id': 'cash',
        'name': 'Cash',
        'description': 'Pay at counter',
        'icon': Icons.money,
        'color': Colors.orange,
      },
      {
        'id': 'card',
        'name': 'Credit Card',
        'description': 'Visa/Mastercard',
        'icon': Icons.credit_card,
        'color': Colors.red,
      },
    ];
  }
}
