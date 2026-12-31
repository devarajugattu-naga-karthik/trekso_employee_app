import 'package:material_ui/material_ui.dart';

import 'config/app_theme.dart';
import 'screens/auth_gate.dart';
import 'utils/app_routes.dart';

void main() {
  runApp(const TreksoEmployeeApp());
}

class TreksoEmployeeApp extends StatelessWidget {
  const TreksoEmployeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trekso Employee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
      routes: AppRoutes.routes,
    );
  }
}
