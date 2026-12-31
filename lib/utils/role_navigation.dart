import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import 'app_routes.dart';

/// Redirects the signed-in user to the dashboard matching the backend role.
/// The optional user argument carries authenticated profile data forward.
void navigateByRole(
  BuildContext context,
  String? role, {
  User? user,
}) {
  final UserRole? userRole = UserRole.tryParse(role);

  if (userRole == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invalid user role'),
      ),
    );
    return;
  }

  Navigator.pushReplacementNamed(
    context,
    AppRoutes.dashboardForRole(userRole),
    arguments: user,
  );
}
