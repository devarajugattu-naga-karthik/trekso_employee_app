import 'package:material_ui/material_ui.dart';

import 'config/app_theme.dart';
import 'screens/task2_demo_screen.dart';

void main() {
  runApp(const TreksoEmployeeApp());
}

// Root widget – StatelessWidget
class TreksoEmployeeApp extends StatelessWidget {
  const TreksoEmployeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trekso Employee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const Task2DemoScreen(),
    );
  }
}
