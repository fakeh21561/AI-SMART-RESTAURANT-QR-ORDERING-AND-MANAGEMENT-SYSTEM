class RestaurantSettings {
  String restaurantName;
  String address;
  String phone;
  String email;
  String whatsapp;
  String openingHours;
  String closingHours;
  bool isHalal;
  bool hasParking;
  bool hasDelivery;
  double deliveryFee;
  double taxRate;
  String currency;
  String primaryColor;
  String secondaryColor;
  Map<String, dynamic> emailConfig;
  Map<String, dynamic> paymentConfig;

  RestaurantSettings({
    required this.restaurantName,
    required this.address,
    required this.phone,
    required this.email,
    required this.whatsapp,
    required this.openingHours,
    required this.closingHours,
    required this.isHalal,
    required this.hasParking,
    required this.hasDelivery,
    required this.deliveryFee,
    required this.taxRate,
    required this.currency,
    required this.primaryColor,
    required this.secondaryColor,
    required this.emailConfig,
    required this.paymentConfig,
  });

  factory RestaurantSettings.fromJson(Map<String, dynamic> json) {
    return RestaurantSettings(
      restaurantName: json['restaurant_name'] ?? 'Arbhi Catering',
      address: json['address'] ?? 'Keramat, Kuala Lumpur',
      phone: json['phone'] ?? '011-2368 2019',
      email: json['email'] ?? 'kl240016617@student.uptm.edu.my',
      whatsapp: json['whatsapp'] ?? '61123682019',
      openingHours: json['opening_hours'] ?? '10:00',
      closingHours: json['closing_hours'] ?? '18:00',
      isHalal: json['is_halal'] ?? true,
      hasParking: json['has_parking'] ?? true,
      hasDelivery: json['has_delivery'] ?? true,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 3.0,
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 6.0,
      currency: json['currency'] ?? 'RM',
      primaryColor: json['primary_color'] ?? '#1A237E',
      secondaryColor: json['secondary_color'] ?? '#2E7D32',
      emailConfig: json['email_config'] ?? {},
      paymentConfig: json['payment_config'] ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'restaurant_name': restaurantName,
      'address': address,
      'phone': phone,
      'email': email,
      'whatsapp': whatsapp,
      'opening_hours': openingHours,
      'closing_hours': closingHours,
      'is_halal': isHalal,
      'has_parking': hasParking,
      'has_delivery': hasDelivery,
      'delivery_fee': deliveryFee,
      'tax_rate': taxRate,
      'currency': currency,
      'primary_color': primaryColor,
      'secondary_color': secondaryColor,
      'email_config': emailConfig,
      'payment_config': paymentConfig,
    };
  }
}
