import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/payment_service.dart';
import '../models/order.dart';

class PaymentScreen extends StatefulWidget {
  final Order order;

  const PaymentScreen({super.key, required this.order});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? selectedMethod;
  bool isLoading = false;
  Map<String, dynamic>? qrData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: const Color(0xFF1A237E),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Summary',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildSummaryRow(
                      'Order ID',
                      '#${widget.order.id}',
                    ),
                    _buildSummaryRow(
                      'Table',
                      widget.order.tableNumber ?? 'Takeaway',
                    ),
                    _buildSummaryRow(
                      'Customer',
                      widget.order.customerName ?? 'Guest',
                    ),
                    const Divider(height: 20),
                    _buildSummaryRow(
                      'Total Amount',
                      'RM ${widget.order.totalPrice.toStringAsFixed(2)}',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Payment Methods Title
            const Text(
              'Select Payment Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            // Payment Methods Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: PaymentService.getPaymentMethods().map((method) {
                return _buildPaymentMethodCard(method);
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Dynamic Payment Section
            if (selectedMethod != null) _buildPaymentSection(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: isTotal ? Colors.green : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(Map<String, dynamic> method) {
    final isSelected = selectedMethod == method['id'];

    return InkWell(
      onTap: () {
        setState(() {
          selectedMethod = method['id'];
          qrData = null;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? method['color'].withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? method['color'] : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              method['icon'],
              color: method['color'],
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              method['name'],
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? method['color'] : Colors.black,
              ),
            ),
            Text(
              method['description'],
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSection() {
    switch (selectedMethod) {
      case 'fpx':
      case 'tng':
        return _buildToyyibPaySection();
      case 'qr':
        return _buildQRSection();
      case 'cash':
        return _buildCashSection();
      case 'card':
        return _buildCardSection();
      default:
        return const SizedBox();
    }
  }

  Widget _buildToyyibPaySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Image.network(
              'https://toyyibpay.com/images/logo.png',
              height: 50,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.payment, size: 50, color: Colors.blue);
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'You will be redirected to ToyyibPay secure payment page',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Text(
              'Amount: RM ${widget.order.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _processToyyibPay,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      selectedMethod == 'fpx' ? Colors.blue : Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : Text(
                        selectedMethod == 'fpx'
                            ? 'Pay with FPX'
                            : 'Pay with Touch \'n Go',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQRSection() {
    qrData ??= PaymentService.generateQRPayment(
        widget.order.id,
        widget.order.totalPrice,
        type: 'duitnow',
      );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Scan QR Code to Pay',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(10),
              ),
              child: qrData != null && qrData!['qr_image'] != null
                  ? Image.network(
                      qrData!['qr_image'],
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.qr_code,
                                    size: 80, color: Colors.grey),
                                Text(
                                  'Order #${widget.order.id}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  'RM ${widget.order.totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : const Center(child: CircularProgressIndicator()),
            ),
            const SizedBox(height: 20),
            Text(
              'Amount: RM ${widget.order.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Scan with TNG eWallet, Maybank, or any banking app',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _showPaymentConfirmation('QR payment completed');
                    },
                    child: const Text('I\'ve Paid'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        qrData = PaymentService.generateQRPayment(
                          widget.order.id,
                          widget.order.totalPrice,
                        );
                      });
                    },
                    child: const Text('Refresh QR'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashSection() {
    final TextEditingController receivedController = TextEditingController();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.money, size: 60, color: Colors.orange),
            const SizedBox(height: 10),
            const Text(
              'Cash Payment',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              'Amount to pay: RM ${widget.order.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: receivedController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount Received',
                prefixText: 'RM ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () => _processCashPayment(receivedController.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text('Confirm Cash Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.credit_card, size: 60, color: Colors.red),
            const SizedBox(height: 10),
            const Text(
              'Credit / Debit Card',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Card Number',
                hintText: '1234 5678 9012 3456',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'MM/YY',
                      hintText: '12/25',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'CVV',
                      hintText: '123',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                labelText: 'Card Holder Name',
                hintText: 'John Doe',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _processCardPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text('Pay Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processToyyibPay() async {
    setState(() => isLoading = true);

    try {
      final result = await PaymentService.createToyyibPayBill(
        widget.order.id,
        widget.order.customerName ?? 'Customer',
        widget.order.totalPrice,
      );

      if (result['success']) {
        // Open payment URL in browser
        final url = Uri.parse(result['payment_url']);
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } else {
          _showError('Could not launch payment page');
        }
      } else {
        _showError(result['error'] ?? 'Payment failed');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _processCashPayment(String receivedStr) async {
    setState(() => isLoading = true);

    try {
      double received = double.tryParse(receivedStr) ?? 0;

      final result = await PaymentService.processCashPayment(
        widget.order.id,
        widget.order.totalPrice,
        receivedAmount: received,
      );

      if (result['success']) {
        double change = result['change'] ?? 0;

        _showSuccess('Payment recorded');

        // Show change dialog
        if (change > 0) {
          _showDialog(
            'Change',
            'Amount received: RM ${received.toStringAsFixed(2)}\n'
                'Change to return: RM ${change.toStringAsFixed(2)}',
          );
        }

        // Navigate back with success
        Navigator.pop(context, true);
      } else {
        _showError(result['error'] ?? 'Payment failed');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _processCardPayment() async {
    setState(() => isLoading = true);

    // Mock card payment - in real app, integrate with payment gateway
    await Future.delayed(const Duration(seconds: 2));

    _showSuccess('Card payment successful (demo)');
    Navigator.pop(context, true);

    setState(() => isLoading = false);
  }

  void _showPaymentConfirmation(String message) {
    _showDialog(
      'Payment Confirmation',
      message,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context); // Close dialog
            Navigator.pop(context, true); // Return success
          },
          child: const Text('Confirm'),
        ),
      ],
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showDialog(String title, String message, {List<Widget>? actions}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: actions ??
            [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
      ),
    );
  }
}
