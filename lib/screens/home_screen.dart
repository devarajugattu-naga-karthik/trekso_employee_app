
import 'package:material_ui/material_ui.dart';

import '../widgets/custom_button.dart';
import '../widgets/info_card.dart';
import '../widgets/section_heading.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              title: 'Welcome, Employee!',
              subtitle: 'Your travel dashboard',
            ),

            const SizedBox(height: 20),

            const InfoCard(
              title: 'Total Bookings',
              value: '12',
              icon: Icons.confirmation_number,
            ),

            const InfoCard(
              title: 'Available Seats',
              value: '08',
              icon: Icons.event_seat,
            ),

            const InfoCard(
              title: 'Assigned Route',
              value: 'Route A',
              icon: Icons.route,
            ),

            const InfoCard(
              title: 'Upcoming Trips',
              value: '03',
              icon: Icons.directions_bus,
            ),

            const SizedBox(height: 20),

            CustomButton(
              text: 'View My Profile',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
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
