import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/catering_booking.dart';
import '../services/catering_service.dart';

class CateringScreen extends StatefulWidget {
  const CateringScreen({super.key});

  @override
  State<CateringScreen> createState() => _CateringScreenState();
}

class _CateringScreenState extends State<CateringScreen> {
  List<CateringBooking> _allBookings = [];
  List<CateringBooking> _displayedBookings = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  String _selectedFilter = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Load data from API
  Future<void> _loadData() async {
    print('🔄 Loading catering data...');
    setState(() => _isLoading = true);

    try {
      final bookings = await CateringService.fetchAllBookings();
      print('📊 Loaded ${bookings.length} bookings');

      setState(() {
        _allBookings = bookings;
        _displayedBookings = bookings;
        _stats = CateringService.calculateStats(bookings);
        _isLoading = false;
      });

      print('📊 Stats: $_stats');
    } catch (e) {
      print('❌ Error: $e');
      setState(() => _isLoading = false);
      _showSnackBar('Failed to load bookings: $e', isError: true);
    }
  }

  // Filter bookings based on status and search
  void _filterBookings() {
    List<CateringBooking> filtered = List.from(_allBookings);

    if (_selectedFilter != 'all') {
      filtered = filtered.where((b) => b.status == _selectedFilter).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((b) {
        return b.customerName
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            b.contactNumber.contains(_searchQuery) ||
            (b.email?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                false) ||
            (b.menuPackage
                    ?.toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ??
                false);
      }).toList();
    }

    filtered.sort((a, b) => b.eventDate.compareTo(a.eventDate));
    setState(() => _displayedBookings = filtered);
  }

  // ========== FIXED: Update booking status with proper refresh ==========
  Future<void> _updateStatus(int id, String newStatus) async {
    // Close bottom sheet
    Navigator.pop(context);

    // Show loading
    setState(() => _isLoading = true);

    try {
      print('🔄 Updating booking $id to $newStatus');

      final success = await CateringService.updateBookingStatus(id, newStatus);

      if (success) {
        _showSnackBar('Status updated to $newStatus');

        // CRITICAL: Reload data AFTER successful update
        await _loadData();

        // Apply current filters to show updated data
        _filterBookings();

        print('✅ Data reloaded, status should now be $newStatus');
      } else {
        _showSnackBar('Failed to update status', isError: true);
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('❌ Update error: $e');
      _showSnackBar('Error: $e', isError: true);
      setState(() => _isLoading = false);
    }
  }

  // Resend confirmation email
  Future<void> _resendConfirmation(CateringBooking booking) async {
    Navigator.pop(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resend Confirmation'),
        content: Text('Send confirmation email to ${booking.customerName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(
            'https://web-production-4c9c0.up.railway.app/api/catering/${booking.id}/resend'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        _showSnackBar('Confirmation email sent successfully');
      } else {
        _showSnackBar('Failed to send email', isError: true);
      }
    } catch (e) {
      _showSnackBar('Error: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Show booking details bottom sheet
  void _showBookingDetails(CateringBooking booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Booking #${booking.id}',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: booking.statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: booking.statusColor),
                        ),
                        child: Text(
                          booking.status.toUpperCase(),
                          style: TextStyle(
                            color: booking.statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        _buildSection('Customer Details', Icons.person, [
                          _buildDetailRow('Name:', booking.customerName),
                          _buildDetailRow('Phone:', booking.contactNumber),
                          if (booking.email != null)
                            _buildDetailRow('Email:', booking.email!),
                        ]),
                        const SizedBox(height: 20),
                        _buildSection('Event Details', Icons.event, [
                          _buildDetailRow('Date:', booking.formattedDate),
                          _buildDetailRow('Time:', booking.formattedTime),
                          _buildDetailRow(
                              'Guests:', '${booking.guestCount} people'),
                        ]),
                        const SizedBox(height: 20),
                        _buildSection(
                            'Package Details', Icons.restaurant_menu, [
                          _buildDetailRow(
                              'Package:', booking.menuPackage ?? 'Standard'),
                        ]),
                        if (booking.specialRequests != null &&
                            booking.specialRequests!.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildSection('Special Requests', Icons.note, [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(booking.specialRequests!),
                            ),
                          ]),
                        ],
                        const SizedBox(height: 20),
                        _buildSection('Estimated Cost', Icons.attach_money, [
                          _buildDetailRow('Rate:', 'RM 30.00 per person'),
                          _buildDetailRow('Total:',
                              'RM ${(booking.guestCount * 30.0).toStringAsFixed(2)}'),
                        ]),
                        const SizedBox(height: 30),
                        if (booking.status != 'approved')
                          _buildActionButton(
                              'Approve Booking',
                              Icons.check_circle,
                              Colors.green,
                              () => _updateStatus(booking.id, 'approved')),
                        if (booking.status != 'rejected')
                          _buildActionButton(
                              'Reject Booking',
                              Icons.cancel,
                              Colors.red,
                              () => _updateStatus(booking.id, 'rejected')),
                        if (booking.status != 'pending')
                          _buildActionButton(
                              'Mark as Pending',
                              Icons.access_time,
                              Colors.orange,
                              () => _updateStatus(booking.id, 'pending')),
                        _buildActionButton('Resend Confirmation', Icons.email,
                            Colors.blue, () => _resendConfirmation(booking)),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Helper to build sections
  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.blue),
            const SizedBox(width: 8),
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        const Divider(),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  // Helper to build detail rows
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // Helper to build action buttons
  Widget _buildActionButton(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catering Management'),
        backgroundColor: const Color(0xFF1A237E),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: Column(
        children: [
          // Statistics Cards
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildStatCard('Total', '${_stats['total'] ?? 0}', Icons.event,
                    Colors.blue),
                _buildStatCard('Today', '${_stats['today'] ?? 0}', Icons.today,
                    Colors.green),
                _buildStatCard('Pending', '${_stats['pending'] ?? 0}',
                    Icons.access_time, Colors.orange),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Estimated Revenue:',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                  'RM ${(_stats['revenue'] ?? 0.0).toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name, phone, email...',
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
                _filterBookings();
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('All', 'all'),
                _buildFilterChip('Pending', 'pending'),
                _buildFilterChip('Approved', 'approved'),
                _buildFilterChip('Rejected', 'rejected'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _displayedBookings.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.event_busy,
                                size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text('No bookings found',
                                style: TextStyle(
                                    fontSize: 18, color: Colors.grey[600])),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _displayedBookings.length,
                          itemBuilder: (context, index) {
                            return _buildBookingCard(_displayedBookings[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: _selectedFilter == value,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? value : 'all';
            _filterBookings();
          });
        },
        backgroundColor: Colors.grey[200],
        selectedColor: value == 'approved'
            ? Colors.green
            : value == 'pending'
                ? Colors.orange
                : value == 'rejected'
                    ? Colors.red
                    : Colors.blue,
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
            color: _selectedFilter == value ? Colors.white : Colors.black),
      ),
    );
  }

  Widget _buildBookingCard(CateringBooking booking) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showBookingDetails(booking),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: booking.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(booking.statusIcon,
                        color: booking.statusColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(booking.customerName,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(
                            '${booking.guestCount} guests • ${booking.contactNumber}',
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: booking.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: booking.statusColor),
                    ),
                    child: Text(booking.status.toUpperCase(),
                        style: TextStyle(
                            color: booking.statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(booking.formattedDate,
                      style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(booking.formattedTime,
                      style: TextStyle(color: Colors.grey[600])),
                ],
              ),
              if (booking.menuPackage != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.restaurant_menu,
                        size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                        child: Text(booking.menuPackage!,
                            style: TextStyle(color: Colors.grey[600]))),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
