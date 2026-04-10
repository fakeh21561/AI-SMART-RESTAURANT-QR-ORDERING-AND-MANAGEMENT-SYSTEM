import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/report_service.dart';
import '../models/sales_report.dart';
//import '../services/api_service.dart';  // ✅ Correct

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  SalesReport? _report;
  bool _isLoading = true;
  String _selectedPeriod = 'daily';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    try {
      _report = await ReportService.getSalesReport(
        startDate: _startDate,
        endDate: _endDate,
        type: _selectedPeriod,
      );
    } catch (e) {
      _showError('Failed to load report');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _exportReport() async {
    if (_startDate == null || _endDate == null) {
      _showError('Please select date range first');
      return;
    }

    try {
      final csv = await ReportService.exportReportCSV(
        startDate: _startDate!,
        endDate: _endDate!,
      );
      await Share.share(csv, subject: 'Sales Report');
      _showSuccess('Report exported');
    } catch (e) {
      _showError('Export failed');
    }
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadReport();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Reports'),
        backgroundColor: const Color(0xFF1A237E),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReport,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportReport,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _report == null
              ? const Center(child: Text('No data available'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Filters
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              DropdownButtonFormField<String>(
                                value: _selectedPeriod,
                                decoration: const InputDecoration(
                                  labelText: 'Period',
                                  border: OutlineInputBorder(),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'daily', child: Text('Daily')),
                                  DropdownMenuItem(
                                      value: 'weekly', child: Text('Weekly')),
                                  DropdownMenuItem(
                                      value: 'monthly', child: Text('Monthly')),
                                ],
                                onChanged: (value) {
                                  setState(() => _selectedPeriod = value!);
                                  _loadReport();
                                },
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _selectDateRange,
                                icon: const Icon(Icons.date_range),
                                label: Text(
                                  _startDate == null
                                      ? 'Select Date Range'
                                      : '${_startDate!.day}/${_startDate!.month} - ${_endDate!.day}/${_endDate!.month}',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Summary Cards
                      _buildSummarySection(),
                      const SizedBox(height: 16),

                      // Sales Chart (simplified)
                      _buildSalesSection(),
                      const SizedBox(height: 16),

                      // Top Items
                      _buildTopItemsSection(),
                      const SizedBox(height: 16),

                      // Payment Methods
                      _buildPaymentMethodsSection(),
                      const SizedBox(height: 16),

                      // Catering Summary
                      _buildCateringSection(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSummarySection() {
    final s = _report!.summary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Summary',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                    'Total Orders', '${s.totalOrders}', Icons.shopping_cart),
                _buildSummaryItem(
                    'Revenue',
                    'RM ${s.totalRevenue.toStringAsFixed(2)}',
                    Icons.attach_money),
                _buildSummaryItem('Avg Order',
                    'RM ${s.avgOrder.toStringAsFixed(2)}', Icons.trending_up),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                    'Customers', '${s.uniqueCustomers}', Icons.people),
                _buildSummaryItem(
                    'Active Days', '${s.activeDays}', Icons.calendar_today),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildSalesSection() {
    if (_report!.sales.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: const Center(child: Text('No sales data for this period')),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sales by Period',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ..._report!.sales
                .map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(item.period,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500)),
                              Text('RM ${item.totalSales.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green)),
                            ],
                          ),
                          Row(
                            children: [
                              Text('${item.orderCount} orders'),
                              const Spacer(),
                              Text(
                                  'Paid: RM ${item.paidSales.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          const Divider(),
                        ],
                      ),
                    ))
                .toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopItemsSection() {
    if (_report!.topItems.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: const Center(child: Text('No item sales data')),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Top Selling Items',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ..._report!.topItems
                .take(5)
                .map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text('${item.totalQuantity}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500)),
                                Text(item.category,
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          Text('RM ${item.revenue.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green)),
                        ],
                      ),
                    ))
                .toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsSection() {
    if (_report!.paymentMethods.isEmpty) {
      return const SizedBox();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Payment Methods',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ..._report!.paymentMethods
                .map((method) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _getPaymentColor(method.method),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(method.method.toUpperCase(),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500)),
                          ),
                          Text('${method.count} orders',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                          const SizedBox(width: 12),
                          Text('RM ${method.total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green)),
                        ],
                      ),
                    ))
                .toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildCateringSection() {
    final c = _report!.catering;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Catering Summary',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCateringItem(
                    'Bookings', '${c.totalBookings}', Icons.event),
                _buildCateringItem('Guests', '${c.totalGuests}', Icons.people),
                _buildCateringItem(
                    'Approved', '${c.approvedBookings}', Icons.check_circle),
                _buildCateringItem(
                    'Pending', '${c.pendingBookings}', Icons.access_time),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCateringItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.purple),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Color _getPaymentColor(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return Colors.orange;
      case 'card':
        return Colors.blue;
      case 'tng':
        return Colors.purple;
      case 'fpx':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
