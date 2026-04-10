import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/catering_booking.dart';

class CateringService {
  // Use this for Chrome/Web
  static const String baseUrl =
      'https://web-production-4c9c0.up.railway.app/api/catering';

  // FOR ANDROID EMULATOR: Use this instead
  // static const String baseUrl = 'http://10.0.2.2:5000/api/catering';

  // FOR iOS SIMULATOR: Use this instead
  // static const String baseUrl = 'http://127.0.0.1:5000/api/catering';

  // GET all catering bookings
  static Future<List<CateringBooking>> fetchAllBookings() async {
    try {
      print('🌐 Fetching catering bookings from: $baseUrl');

      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
      );

      print('📡 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print('✅ Received ${data.length} bookings');
        return data.map((json) => CateringBooking.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching bookings: $e');
      return []; // Return empty list on error
    }
  }

  // UPDATE booking status
  static Future<bool> updateBookingStatus(int id, String newStatus) async {
    try {
      print('🔄 Updating booking $id to status: $newStatus');

      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': newStatus}),
      );

      if (response.statusCode == 200) {
        print('✅ Status updated successfully');
        return true;
      } else {
        print('❌ Failed to update: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Error updating status: $e');
      return false;
    }
  }

  // GET statistics
  static Map<String, dynamic> calculateStats(List<CateringBooking> bookings) {
    final now = DateTime.now();

    // Today's bookings
    final todayBookings = bookings.where((b) {
      return b.eventDate.year == now.year &&
          b.eventDate.month == now.month &&
          b.eventDate.day == now.day;
    }).length;

    // Upcoming bookings (future dates)
    final upcomingBookings = bookings.where((b) {
      return b.eventDate.isAfter(now) && b.status != 'rejected';
    }).length;

    // Count by status
    final pendingBookings = bookings.where((b) => b.status == 'pending').length;
    final approvedBookings =
        bookings.where((b) => b.status == 'approved').length;
    final rejectedBookings =
        bookings.where((b) => b.status == 'rejected').length;

    // Calculate estimated revenue (RM 30 per person)
    double totalRevenue = 0;
    for (var b in bookings) {
      if (b.status == 'approved') {
        totalRevenue += b.guestCount * 30.0;
      }
    }

    return {
      'total': bookings.length,
      'today': todayBookings,
      'upcoming': upcomingBookings,
      'pending': pendingBookings,
      'approved': approvedBookings,
      'rejected': rejectedBookings,
      'revenue': totalRevenue,
    };
  }
}
