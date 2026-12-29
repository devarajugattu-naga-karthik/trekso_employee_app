import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../screens/admin_dashboard.dart';
import '../screens/authenticated_route.dart';
import '../screens/driver_dashboard.dart';
import '../screens/employee_dashboard.dart';
import '../screens/employee/employee_profile_screen.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';

/// Central registry of named routes.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';
  static const String employeeProfile = '/employee/profile';
  static const String employeeDashboard = '/employee-dashboard';
  static const String driverDashboard = '/driver-dashboard';
  static const String adminDashboard = '/admin-dashboard';

  static User? userFrom(BuildContext context) {
    final Object? arguments = ModalRoute.of(context)?.settings.arguments;
    return arguments is User ? arguments : null;
  }

  static Map<String, WidgetBuilder> get routes => {
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),

        profile: (_) => AuthenticatedRoute(
              builder: (context, user) => ProfileScreen(user: user),
            ),

        employeeDashboard: (_) => AuthenticatedRoute(
              requiredRole: UserRole.employee,
              builder: (context, user) => EmployeeDashboard(user: user),
            ),

        employeeProfile: (_) => const AuthenticatedRoute(
              requiredRole: UserRole.employee,
              builder: _buildEmployeeProfile,
            ),

        driverDashboard: (_) => AuthenticatedRoute(
              requiredRole: UserRole.driver,
              builder: (context, user) => DriverDashboard(user: user),
            ),

        adminDashboard: (_) => AuthenticatedRoute(
              requiredRole: UserRole.admin,
              builder: (context, user) => AdminDashboard(user: user),
            ),
      };

  static Widget _buildEmployeeProfile(BuildContext context, User user) {
    return const EmployeeProfileScreen();
  }

  static String dashboardForRole(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return adminDashboard;
      case UserRole.driver:
        return driverDashboard;
      case UserRole.employee:
        return employeeDashboard;
    }
  }
}
