import 'package:material_ui/material_ui.dart';

class EmployeeInfoCard extends StatelessWidget {
  const EmployeeInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Employee Information',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Text('Employee Name: Karthik'),
            Text('Employee ID: TRK-EMP-001'),
            Text('Department: IT'),
            Text('Company: TREKSO PRIVATE LIMITED'),
          ],
        ),
      ),
    );
  }
}