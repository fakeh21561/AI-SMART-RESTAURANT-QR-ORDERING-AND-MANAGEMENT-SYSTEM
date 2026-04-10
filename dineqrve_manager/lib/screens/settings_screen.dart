import 'package:flutter/material.dart';
import '../models/settings_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late RestaurantSettings settings;
  bool isLoading = false;
  bool isSaving = false;

  // Controllers
  late TextEditingController nameController;
  late TextEditingController addressController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController whatsappController;
  late TextEditingController openingController;
  late TextEditingController closingController;
  late TextEditingController deliveryFeeController;
  late TextEditingController taxRateController;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    // Load from shared preferences or API
    // For now, use default values
    settings = RestaurantSettings(
      restaurantName: 'Arbhi Catering',
      address: 'No. 23, Jalan Keramat, 54000 Kuala Lumpur',
      phone: '011-2368 2019',
      email: 'kl2408016617@student.uptm.edu.my',
      whatsapp: '601123682019',
      openingHours: '10:00',
      closingHours: '18:00',
      isHalal: true,
      hasParking: true,
      hasDelivery: true,
      deliveryFee: 3.0,
      taxRate: 6.0,
      currency: 'RM',
      primaryColor: '#1A237E',
      secondaryColor: '#2E7D32',
      emailConfig: {},
      paymentConfig: {},
    );

    _initControllers();
  }

  void _initControllers() {
    nameController = TextEditingController(text: settings.restaurantName);
    addressController = TextEditingController(text: settings.address);
    phoneController = TextEditingController(text: settings.phone);
    emailController = TextEditingController(text: settings.email);
    whatsappController = TextEditingController(text: settings.whatsapp);
    openingController = TextEditingController(text: settings.openingHours);
    closingController = TextEditingController(text: settings.closingHours);
    deliveryFeeController =
        TextEditingController(text: settings.deliveryFee.toString());
    taxRateController =
        TextEditingController(text: settings.taxRate.toString());
  }

  Future<void> _saveSettings() async {
    setState(() => isSaving = true);

    // Update settings from controllers
    settings.restaurantName = nameController.text;
    settings.address = addressController.text;
    settings.phone = phoneController.text;
    settings.email = emailController.text;
    settings.whatsapp = whatsappController.text;
    settings.openingHours = openingController.text;
    settings.closingHours = closingController.text;
    settings.deliveryFee = double.tryParse(deliveryFeeController.text) ?? 3.0;
    settings.taxRate = double.tryParse(taxRateController.text) ?? 6.0;

    // Simulate save delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() => isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF1A237E),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: isSaving ? null : _saveSettings,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Restaurant Info Section
                  _buildSection(
                    'Restaurant Information',
                    Icons.restaurant,
                    [
                      _buildTextField(
                          'Restaurant Name', nameController, Icons.store),
                      _buildTextField(
                          'Address', addressController, Icons.location_on,
                          maxLines: 3),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Contact Info Section
                  _buildSection(
                    'Contact Information',
                    Icons.contact_phone,
                    [
                      _buildTextField(
                          'Phone Number', phoneController, Icons.phone,
                          hint: '011-2368 2019'),
                      _buildTextField(
                          'Email Address', emailController, Icons.email,
                          hint: 'kl2408016617@student.uptm.edu.my'),
                      _buildTextField(
                          'WhatsApp Number', whatsappController, Icons.message,
                          hint: '601123682019'),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Operating Hours Section
                  _buildSection(
                    'Operating Hours',
                    Icons.access_time,
                    [
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                                'Open', openingController, Icons.wb_sunny,
                                hint: '10:00'),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                                'Close', closingController, Icons.nights_stay,
                                hint: '18:00'),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Business Settings
                  _buildSection(
                    'Business Settings',
                    Icons.business,
                    [
                      SwitchListTile(
                        title: const Text('Halal Certified'),
                        value: settings.isHalal,
                        onChanged: (value) {
                          setState(() => settings.isHalal = value);
                        },
                        secondary: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: settings.isHalal
                                ? Colors.green.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            settings.isHalal
                                ? Icons.check_circle
                                : Icons.cancel,
                            color:
                                settings.isHalal ? Colors.green : Colors.grey,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        title: const Text('Parking Available'),
                        value: settings.hasParking,
                        onChanged: (value) {
                          setState(() => settings.hasParking = value);
                        },
                        secondary: Icon(
                          settings.hasParking
                              ? Icons.local_parking
                              : Icons.no_accounts,
                          color:
                              settings.hasParking ? Colors.blue : Colors.grey,
                        ),
                      ),
                      SwitchListTile(
                        title: const Text('Delivery Service'),
                        value: settings.hasDelivery,
                        onChanged: (value) {
                          setState(() => settings.hasDelivery = value);
                        },
                        secondary: Icon(
                          settings.hasDelivery
                              ? Icons.delivery_dining
                              : Icons.delivery_dining_outlined,
                          color: settings.hasDelivery
                              ? Colors.orange
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Financial Settings
                  _buildSection(
                    'Financial Settings',
                    Icons.attach_money,
                    [
                      _buildTextField('Delivery Fee (RM)',
                          deliveryFeeController, Icons.delivery_dining,
                          hint: '3.00', keyboardType: TextInputType.number),
                      _buildTextField(
                          'Tax Rate (%)', taxRateController, Icons.percent,
                          hint: '6.0', keyboardType: TextInputType.number),
                      _buildDropdown(
                          'Currency',
                          settings.currency,
                          ['RM', 'USD', 'SGD'],
                          (value) =>
                              setState(() => settings.currency = value!)),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Email Configuration
                  _buildSection(
                    'Email Settings',
                    Icons.email,
                    [
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.email, color: Colors.blue),
                        ),
                        title: const Text('SMTP Configuration'),
                        subtitle: const Text('Configure email server'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          // Navigate to email config
                        },
                      ),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.payment, color: Colors.green),
                        ),
                        title: const Text('Payment Gateways'),
                        subtitle: const Text('Configure FPX, TNG, etc.'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          // Navigate to payment config
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Danger Zone
                  Card(
                    elevation: 2,
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Danger Zone',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            leading:
                                const Icon(Icons.backup, color: Colors.red),
                            title: const Text('Export All Data'),
                            subtitle:
                                const Text('Download all orders and settings'),
                            onTap: () {
                              // Export data
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.delete_forever,
                                color: Colors.red),
                            title: const Text('Reset Settings'),
                            subtitle: const Text('Restore to default values'),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Reset Settings?'),
                                  content: const Text(
                                      'This will restore all settings to default values. This action cannot be undone.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        _loadSettings();
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Settings reset to default'),
                                            backgroundColor: Colors.orange,
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      child: const Text('Reset'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 2,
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
                    color: const Color(0xFF1A237E).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: const Color(0xFF1A237E), size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label, TextEditingController controller, IconData icon,
      {String? hint, int maxLines = 1, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF1A237E)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF1A237E), width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items,
      Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon:
              const Icon(Icons.currency_exchange, color: Color(0xFF1A237E)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isDense: true,
            onChanged: onChanged,
            items: items.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
