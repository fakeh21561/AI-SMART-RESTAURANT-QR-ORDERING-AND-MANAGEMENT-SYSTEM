class SalesReport {
  final List<SalesData> sales;
  final Summary summary;
  final List<PaymentMethod> paymentMethods;
  final List<TopItem> topItems;
  final CateringSummary catering;
  final DateRange dateRange;

  SalesReport({
    required this.sales,
    required this.summary,
    required this.paymentMethods,
    required this.topItems,
    required this.catering,
    required this.dateRange,
  });

  factory SalesReport.fromJson(Map<String, dynamic> json) {
    return SalesReport(
      sales: (json['sales'] as List?)
              ?.map((item) => SalesData.fromJson(item))
              .toList() ??
          [],
      summary: Summary.fromJson(json['summary'] ?? {}),
      paymentMethods: (json['payment_methods'] as List?)
              ?.map((item) => PaymentMethod.fromJson(item))
              .toList() ??
          [],
      topItems: (json['top_items'] as List?)
              ?.map((item) => TopItem.fromJson(item))
              .toList() ??
          [],
      catering: CateringSummary.fromJson(json['catering'] ?? {}),
      dateRange: DateRange.fromJson(json['date_range'] ?? {}),
    );
  }
}

class SalesData {
  final String period;
  final int orderCount;
  final double totalSales;
  final double averageOrderValue;
  final double paidSales;
  final int paidOrders;

  SalesData({
    required this.period,
    required this.orderCount,
    required this.totalSales,
    required this.averageOrderValue,
    required this.paidSales,
    required this.paidOrders,
  });

  factory SalesData.fromJson(Map<String, dynamic> json) {
    return SalesData(
      period: json['period']?.toString() ?? '',
      orderCount: _toInt(json['order_count']),
      totalSales: _toDouble(json['total_sales']),
      averageOrderValue: _toDouble(json['average_order_value']),
      paidSales: _toDouble(json['paid_sales']),
      paidOrders: _toInt(json['paid_orders']),
    );
  }
}

class Summary {
  final int totalOrders;
  final double totalRevenue;
  final double avgOrder;
  final int uniqueCustomers;
  final int activeDays;

  Summary({
    required this.totalOrders,
    required this.totalRevenue,
    required this.avgOrder,
    required this.uniqueCustomers,
    required this.activeDays,
  });

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      totalOrders: _toInt(json['total_orders']),
      totalRevenue: _toDouble(json['total_revenue']),
      avgOrder: _toDouble(json['avg_order']),
      uniqueCustomers: _toInt(json['unique_customers']),
      activeDays: _toInt(json['active_days']),
    );
  }
}

class PaymentMethod {
  final String method;
  final int count;
  final double total;

  PaymentMethod({
    required this.method,
    required this.count,
    required this.total,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      method: json['payment_method']?.toString() ?? 'Unknown',
      count: _toInt(json['count']),
      total: _toDouble(json['total']),
    );
  }
}

class TopItem {
  final String name;
  final String category;
  final int orderCount;
  final int totalQuantity;
  final double revenue;

  TopItem({
    required this.name,
    required this.category,
    required this.orderCount,
    required this.totalQuantity,
    required this.revenue,
  });

  factory TopItem.fromJson(Map<String, dynamic> json) {
    return TopItem(
      name: json['name']?.toString() ?? 'Unknown',
      category: json['category']?.toString() ?? 'Uncategorized',
      orderCount: _toInt(json['order_count']),
      totalQuantity: _toInt(json['total_quantity']),
      revenue: _toDouble(json['revenue']),
    );
  }
}

class CateringSummary {
  final int totalBookings;
  final int totalGuests;
  final int approvedBookings;
  final int pendingBookings;

  CateringSummary({
    required this.totalBookings,
    required this.totalGuests,
    required this.approvedBookings,
    required this.pendingBookings,
  });

  factory CateringSummary.fromJson(Map<String, dynamic> json) {
    return CateringSummary(
      totalBookings: _toInt(json['total_bookings']),
      totalGuests: _toInt(json['total_guests']),
      approvedBookings: _toInt(json['approved_bookings']),
      pendingBookings: _toInt(json['pending_bookings']),
    );
  }
}

class DateRange {
  final String? start;
  final String? end;
  final String type;

  DateRange({
    this.start,
    this.end,
    required this.type,
  });

  factory DateRange.fromJson(Map<String, dynamic> json) {
    return DateRange(
      start: json['start']?.toString(),
      end: json['end']?.toString(),
      type: json['type']?.toString() ?? 'daily',
    );
  }
}

// Helper functions
int _toInt(dynamic value, {int defaultValue = 0}) {
  if (value == null) return defaultValue;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? defaultValue;
  return defaultValue;
}

double _toDouble(dynamic value, {double defaultValue = 0.0}) {
  if (value == null) return defaultValue;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? defaultValue;
  return defaultValue;
}
