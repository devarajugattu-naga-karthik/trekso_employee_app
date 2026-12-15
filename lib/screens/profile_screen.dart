
import 'package:material_ui/material_ui.dart';

import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/section_heading.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Profile'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeading(
              title: 'My Profile',
              subtitle: 'View and update employee information',
            ),

            const SizedBox(height: 25),

            const CustomTextField(
              label: 'Employee Name',
              hint: 'Enter employee name',
              prefixIcon: Icons.person_outline,
            ),

            const SizedBox(height: 18),

            const CustomTextField(
              label: 'Employee ID',
              hint: 'Enter employee ID',
              prefixIcon: Icons.badge_outlined,
            ),

            const SizedBox(height: 18),

            const CustomTextField(
              label: 'Department',
              hint: 'Enter department',
              prefixIcon: Icons.business_outlined,
            ),

            const SizedBox(height: 25),

            CustomButton(
              text: 'Save Profile',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Profile save demonstration completed.',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

