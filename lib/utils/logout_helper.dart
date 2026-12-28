import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import 'app_routes.dart';

/// Clears the secure session/token through [AuthService.logout] and then
/// returns to the login screen.
///
/// [authService] is injectable for tests; production screens use the default.
Future<void> logoutAndReturnToLogin(
  BuildContext context, {
  AuthService? authService,
}) async {
  final service = authService ?? AuthService();
  try {
    await service.logout();
  } finally {
    if (authService == null) {
      service.dispose();
    }
  }

  if (!context.mounted) return;

  Navigator.pushNamedAndRemoveUntil(
    context,
    AppRoutes.login,
    (route) => false,
  );
}
