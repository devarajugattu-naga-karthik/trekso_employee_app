import 'package:material_ui/material_ui.dart';

import '../widgets/welcome_widget.dart';
import '../widgets/counter_widget.dart';
import '../widgets/employee_info_card.dart';
import '../widgets/seat_selection_widget.dart';

class Task2DemoScreen extends StatelessWidget {
  const Task2DemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 2 - Widget Demo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Center(
              child: WelcomeWidget(),
            ),

            SizedBox(height: 25),

            Text(
              '1. Counter Demonstration',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            CounterWidget(),

            SizedBox(height: 25),

            Text(
              '2. Employee Information',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            EmployeeInfoCard(),

            SizedBox(height: 25),

            Text(
              '3. Seat Selection',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SeatSelectionWidget(),
          ],
        ),
      ),
    );
  }
}