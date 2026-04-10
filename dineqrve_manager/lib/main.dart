import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/menu_screen.dart'; // Add this
import 'screens/catering_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/reports_screen.dart'; // Add this
import 'screens/settings_screen.dart'; // Add this

void main() {
  runApp(const DineQRveManager());
}

class DineQRveManager extends StatelessWidget {
  const DineQRveManager({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DineQRve Manager',
      theme: ThemeData(
        primaryColor: const Color(0xFF1A237E),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.blue,
        ).copyWith(secondary: const Color(0xFF2E7D32)),
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/dashboard': (context) => const DashboardScreen(),
        '/orders': (context) => const OrdersScreen(),
        '/menu': (context) => const MenuScreen(),
        '/catering': (context) => const CateringScreen(),
        '/analytics': (context) => const AnalyticsScreen(),
        '/reports': (context) => const ReportsScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
