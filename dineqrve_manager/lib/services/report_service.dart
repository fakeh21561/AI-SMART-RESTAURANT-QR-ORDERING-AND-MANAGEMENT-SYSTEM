import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/sales_report.dart';
import 'api_service.dart';

class ReportService {
  static Future<SalesReport> getSalesReport({
    DateTime? startDate,
    DateTime? endDate,
    String type = 'daily',
  }) async {
    try {
      String url = '${ApiService.baseUrl}/reports/sales?type=$type';

      if (startDate != null) {
        url += '&startDate=${startDate.toIso8601String().split('T')[0]}';
      }
      if (endDate != null) {
        url += '&endDate=${endDate.toIso8601String().split('T')[0]}';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return SalesReport.fromJson(data['data']);
      } else {
        throw Exception('Failed to load report');
      }
    } catch (e) {
      print('Error loading report: $e');
      rethrow;
    }
  }

  static Future<String> exportReportCSV({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final start = startDate.toIso8601String().split('T')[0];
      final end = endDate.toIso8601String().split('T')[0];
      final url =
          '${ApiService.baseUrl}/reports/export?startDate=$start&endDate=$end';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Failed to export report');
      }
    } catch (e) {
      print('Error exporting report: $e');
      rethrow;
    }
  }
}
