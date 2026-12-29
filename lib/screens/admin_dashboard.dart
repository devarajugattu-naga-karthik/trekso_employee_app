import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';

import '../utils/app_routes.dart';
import '../utils/logout_helper.dart';
import '../widgets/custom_button.dart';
import '../widgets/info_card.dart';
import '../widgets/section_heading.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key, this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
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
              title: 'Welcome, Admin!',
              subtitle: 'Monitor buses, routes and employees',
            ),

            const SizedBox(height: 20),

            const InfoCard(
              title: 'Total Employees',
              value: '120',
              icon: Icons.groups,
            ),

            const InfoCard(
              title: 'Total Buses',
              value: '08',
              icon: Icons.directions_bus,
            ),

            const InfoCard(
              title: 'Active Routes',
              value: '05',
              icon: Icons.route,
            ),

            const InfoCard(
              title: 'Pending Requests',
              value: '02',
              icon: Icons.pending_actions,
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

