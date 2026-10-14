import 'package:flutter/material.dart';

import 'models/app_user.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/customer/customer_dashboard_screen.dart';
import 'screens/driver/driver_dashboard_screen.dart';

void main() {
  runApp(const TransportCompanyApp());
}

abstract final class AppRoutes {
  static const login = '/';
  static const adminDashboard = '/admin-dashboard';
  static const customerDashboard = '/customer-dashboard';
  static const driverDashboard = '/driver-dashboard';
}

class TransportCompanyApp extends StatelessWidget {
  const TransportCompanyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Transport Company System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D4ED8),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        fontFamily: 'Arial',
        visualDensity: VisualDensity.standard,
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.login,
      routes: {
        AppRoutes.login: (context) {
          return LoginScreen(
            onLogin: (user) {
              Navigator.of(
                context,
              ).pushReplacementNamed(_routeForRole(user.role), arguments: user);
            },
          );
        },
        AppRoutes.adminDashboard: (context) {
          return AdminDashboardScreen(user: _userFromRoute(context));
        },
        AppRoutes.driverDashboard: (context) {
          return DriverDashboardScreen(user: _userFromRoute(context));
        },
        AppRoutes.customerDashboard: (context) {
          return CustomerDashboardScreen(user: _userFromRoute(context));
        },
      },
    );
  }

  String _routeForRole(AppRole role) {
    return switch (role) {
      AppRole.admin => AppRoutes.adminDashboard,
      AppRole.driver => AppRoutes.driverDashboard,
      AppRole.customer => AppRoutes.customerDashboard,
    };
  }

  AppUser? _userFromRoute(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    return arguments is AppUser ? arguments : null;
  }
}
