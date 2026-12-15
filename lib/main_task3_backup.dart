
import 'package:material_ui/material_ui.dart';
import 'screens/task2_demo_screen.dart';

void main() {
  runApp(const MyApp());
}

// Root widget – StatelessWidget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trekso Employee Bus Management',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 10, 138, 78),
        ),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const Task2DemoScreen(),
    );
  }
}
