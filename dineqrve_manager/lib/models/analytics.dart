class PopularItem {
  final int id;
  final String name;
  final double price;
  final String category;
  final int orderCount;
  final int totalQuantity;
  final double popularityScore;
  final String? imageUrl;

  PopularItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.orderCount,
    required this.totalQuantity,
    required this.popularityScore,
    this.imageUrl,
  });

  factory PopularItem.fromJson(Map<String, dynamic> json) {
    // Helper to convert string to double
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // Helper to convert string to int
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return PopularItem(
      id: parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      price: parseDouble(json['price']),
      category: json['category']?.toString() ?? '',
      orderCount: parseInt(json['order_count']),
      totalQuantity: parseInt(json['total_quantity']),
      popularityScore: parseDouble(json['popularity_score']),
      imageUrl: json['image_url']?.toString(),
    );
  }
}

class PeakHour {
  final int hourOfDay;
  final int dayOfWeek;
  final double avgOrders;
  final double confidence;
  final String dayName;
  final String timeRange;

  PeakHour({
    required this.hourOfDay,
    required this.dayOfWeek,
    required this.avgOrders,
    required this.confidence,
    required this.dayName,
    required this.timeRange,
  });

  factory PeakHour.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return PeakHour(
      hourOfDay: parseInt(json['hour_of_day']),
      dayOfWeek: parseInt(json['day_of_week']),
      avgOrders: parseDouble(json['avg_orders']),
      confidence: parseDouble(json['confidence']),
      dayName: json['day_name']?.toString() ?? '',
      timeRange: json['time_range']?.toString() ?? '',
    );
  }
}

class SalesPrediction {
  final String date;
  final double predictedSales;
  final double confidence;

  SalesPrediction({
    required this.date,
    required this.predictedSales,
    required this.confidence,
  });

  factory SalesPrediction.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return SalesPrediction(
      date: json['date']?.toString() ?? '',
      predictedSales: parseDouble(json['predicted_sales']),
      confidence: parseDouble(json['confidence']),
    );
  }
}
