import 'package:material_ui/material_ui.dart';

import '../../models/driver.dart';
import '../../services/admin_management_service.dart';
import '../../widgets/profile_info_card.dart';
import 'edit_driver_screen.dart';

/// Displays a driver's full information with an action to edit permitted fields.
class DriverDetailsScreen extends StatefulWidget {
  const DriverDetailsScreen({
    super.key,
    required this.driver,
    this.service,
  });

  final Driver driver;

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<DriverDetailsScreen> createState() => _DriverDetailsScreenState();
}

class _DriverDetailsScreenState extends State<DriverDetailsScreen> {
  late final AdminManagementService _service;
  late final bool _ownsService;

  late Driver _driver;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AdminManagementService();
    _driver = widget.driver;
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _openEditDriver() async {
    final updated = await Navigator.push<Driver>(
      context,
      MaterialPageRoute(
        builder: (_) => EditDriverScreen(
          driver: _driver,
          service: _service,
        ),
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _driver = updated;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final driver = _driver;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Driver',
            onPressed: _openEditDriver,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 44,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _display(driver.name),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _display(driver.driverCode),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              Center(
                child: Chip(
                  avatar: const Icon(Icons.flag_outlined, size: 18),
                  label: Text(_display(driver.status)),
                ),
              ),
              const SizedBox(height: 20),
              ProfileInfoCard(
                title: 'Personal Information',
                icon: Icons.person_outline,
                children: [
                  ProfileInfoRow(
                    label: 'Driver Name',
                    value: _display(driver.name),
                    icon: Icons.badge_outlined,
                  ),
                  const Divider(height: 1),
                  ProfileInfoRow(
                    label: 'Phone Number',
                    value: _display(driver.phone),
                    icon: Icons.phone_outlined,
                  ),
                  const Divider(height: 1),
                  ProfileInfoRow(
                    label: 'Email Address',
                    value: _display(driver.email),
                    icon: Icons.email_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ProfileInfoCard(
                title: 'License & Assignment',
                icon: Icons.badge_outlined,
                children: [
                  ProfileInfoRow(
                    label: 'License Number',
                    value: _display(driver.licenseNumber),
                    icon: Icons.credit_card_outlined,
                  ),
                  const Divider(height: 1),
                  ProfileInfoRow(
                    label: 'License Expiry',
                    value: _display(driver.licenseExpiry),
                    icon: Icons.event_outlined,
                  ),
                  const Divider(height: 1),
                  ProfileInfoRow(
                    label: 'Experience',
                    value: '${driver.experienceYears} years',
                    icon: Icons.timeline_outlined,
                  ),
                  const Divider(height: 1),
                  ProfileInfoRow(
                    label: 'Assigned Bus',
                    value: driver.assignedBusLabel,
                    icon: Icons.directions_bus_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _openEditDriver,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Driver'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _display(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Not provided';
    }
    return value;
  }
}
