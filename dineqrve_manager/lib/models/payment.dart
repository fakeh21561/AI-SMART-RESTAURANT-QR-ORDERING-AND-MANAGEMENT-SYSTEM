class Payment {
  final int id;
  final int orderId;
  final String paymentMethod;
  final double amount;
  final String paymentStatus;
  final String transactionId;
  final DateTime paymentDate;

  Payment({
    required this.id,
    required this.orderId,
    required this.paymentMethod,
    required this.amount,
    required this.paymentStatus,
    required this.transactionId,
    required this.paymentDate,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as int,
      orderId: json['order_id'] as int,
      paymentMethod: json['payment_method'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentStatus: json['payment_status'] as String,
      transactionId: json['transaction_id'] as String,
      paymentDate: DateTime.parse(json['payment_date']),
    );
  }

  String get formattedAmount => 'RM ${amount.toStringAsFixed(2)}';

  String get formattedDate {
    return '${paymentDate.day}/${paymentDate.month}/${paymentDate.year} ${paymentDate.hour}:${paymentDate.minute}';
  }
}
