
import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'screens/login_screen.dart';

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
      home: const LoginScreen(),
    );
  }
}
