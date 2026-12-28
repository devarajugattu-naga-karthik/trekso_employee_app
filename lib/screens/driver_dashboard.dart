import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';

import '../utils/app_routes.dart';
import '../utils/logout_helper.dart';
import '../widgets/custom_button.dart';
import '../widgets/info_card.dart';
import '../widgets/section_heading.dart';

class DriverDashboard extends StatelessWidget {
  const DriverDashboard({super.key, this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile, arguments: user);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => logoutAndReturnToLogin(context),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              title: 'Welcome, Driver!',
              subtitle: 'Your trips and schedule at a glance',
            ),

            const SizedBox(height: 20),

            const InfoCard(
              title: 'Assigned Bus',
              value: 'Bus 07',
              icon: Icons.directions_bus,
            ),

            const InfoCard(
              title: 'Assigned Route',
              value: 'Route A',
              icon: Icons.route,
            ),

            const InfoCard(
              title: 'Upcoming Trips',
              value: '03',
              icon: Icons.schedule,
            ),

            const InfoCard(
              title: 'Passengers Today',
              value: '24',
              icon: Icons.groups,
            ),

            const SizedBox(height: 20),

            CustomButton(
              text: 'View My Profile',
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.profile, arguments: user);
              },
            ),
          ],
        ),
      ),
    );
  }
}

