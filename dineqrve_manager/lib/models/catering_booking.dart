import 'package:flutter/material.dart';

class CateringBooking {
  final int id;
  final String customerName;
  final String contactNumber;
  final String? email;
  final DateTime eventDate;
  final String eventTime;
  final int guestCount;
  final String? menuPackage;
  final String? specialRequests;
  final String status;
  final DateTime createdAt;

  CateringBooking({
    required this.id,
    required this.customerName,
    required this.contactNumber,
    this.email,
    required this.eventDate,
    required this.eventTime,
    required this.guestCount,
    this.menuPackage,
    this.specialRequests,
    required this.status,
    required this.createdAt,
  });

  // Convert JSON to CateringBooking object
  factory CateringBooking.fromJson(Map<String, dynamic> json) {
    return CateringBooking(
      id: json['id'] as int,
      customerName: json['customer_name'] as String? ?? 'Unknown',
      contactNumber: json['contact_number'] as String? ?? '',
      email: json['email'] as String?,
      eventDate: DateTime.parse(json['event_date']),
      eventTime: json['event_time'] as String? ?? '12:00',
      guestCount: json['guest_count'] as int? ?? 0,
      menuPackage: json['menu_package'] as String?,
      specialRequests: json['special_requests'] as String?,
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  // Helper methods for UI
  String get formattedDate {
    return '${eventDate.day}/${eventDate.month}/${eventDate.year}';
  }

  String get formattedTime {
    try {
      final parts = eventTime.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = parts[1];
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour % 12 == 0 ? 12 : hour % 12;
        return '$displayHour:$minute $period';
      }
      return eventTime;
    } catch (e) {
      return eventTime;
    }
  }

  // Status color for UI
  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Status icon for UI
  IconData get statusIcon {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'pending':
        return Icons.access_time;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  // For debugging
  @override
  String toString() {
    return 'CateringBooking{id: $id, customer: $customerName, date: $formattedDate, status: $status}';
  }
}
