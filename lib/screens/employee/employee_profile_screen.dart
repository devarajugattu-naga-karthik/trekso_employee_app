import 'package:material_ui/material_ui.dart';

import '../../models/employee_profile.dart';
import '../../services/api_service.dart';
import '../../services/employee_service.dart';
import '../../widgets/profile_info_card.dart';
import 'edit_employee_profile_screen.dart';

/// Displays the authenticated employee's profile fetched from
/// `GET /api/v1/employee/profile`.
class EmployeeProfileScreen extends StatefulWidget {
  const EmployeeProfileScreen({super.key, this.service});

  /// Injectable service for tests; production uses the default instance.
  final EmployeeService? service;

  @override
  State<EmployeeProfileScreen> createState() => _EmployeeProfileScreenState();
}

class _EmployeeProfileScreenState extends State<EmployeeProfileScreen> {
  late final EmployeeService _service;
  late final bool _ownsService;

  EmployeeProfile? _profile;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? EmployeeService();
    _loadProfile();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await _service.fetchProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.statusCode == 401
            ? 'Your session has expired. Please login again.'
            : error.detailedMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load profile. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openEditScreen() async {
    final profile = _profile;
    if (profile == null) return;

    final updated = await Navigator.push<EmployeeProfile>(
      context,
      MaterialPageRoute(
        builder: (_) => EditEmployeeProfileScreen(
          profile: profile,
          service: _service,
        ),
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _profile = updated;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Profile'),
      ),
      body: SafeArea(
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading && _profile == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading profile...'),
          ],
        ),
      );
    }

    final profile = _profile;
    if (profile == null) {
      return _buildErrorState(context);
    }

    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProfileHeader(profile: profile),
            const SizedBox(height: 24),
            ProfileInfoCard(
              title: 'Personal Information',
              icon: Icons.person_outline,
              children: [
                ProfileInfoRow(
                  label: 'Full Name',
                  value: _display(profile.fullName),
                  icon: Icons.badge_outlined,
                ),
                const Divider(height: 1),
                ProfileInfoRow(
                  label: 'Employee Code',
                  value: _display(profile.employeeCode),
                  icon: Icons.badge,
                ),
                const Divider(height: 1),
                ProfileInfoRow(
                  label: 'Email Address',
                  value: _display(profile.email),
                  icon: Icons.email_outlined,
                ),
                const Divider(height: 1),
                ProfileInfoRow(
                  label: 'Phone Number',
                  value: _display(profile.phone),
                  icon: Icons.phone_outlined,
                ),
                const Divider(height: 1),
                ProfileInfoRow(
                  label: 'Address',
                  value: _display(profile.address),
                  icon: Icons.location_on_outlined,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ProfileInfoCard(
              title: 'Employment Information',
              icon: Icons.work_outline,
              children: [
                ProfileInfoRow(
                  label: 'Department',
                  value: _display(profile.department),
                  icon: Icons.apartment_outlined,
                ),
                const Divider(height: 1),
                ProfileInfoRow(
                  label: 'Designation',
                  value: _display(profile.designation),
                  icon: Icons.assignment_ind_outlined,
                  isSensitive: true,
                ),
                const Divider(height: 1),
                ProfileInfoRow(
                  label: 'Office Location',
                  value: _display(profile.officeLocation),
                  icon: Icons.business_outlined,
                ),
                if (profile.joiningDate != null) ...[
                  const Divider(height: 1),
                  ProfileInfoRow(
                    label: 'Joining Date',
                    value: _display(profile.joiningDate),
                    icon: Icons.event_outlined,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isLoading ? null : _openEditScreen,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Profile'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'TREKSO PRIVATE LIMITED',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 16),
            const Text(
              'Unable to load employee profile.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loadProfile,
              child: const Text('Retry'),
            ),
          ],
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

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final EmployeeProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: profile.initials == '?'
              ? Icon(
                  Icons.person,
                  size: 55,
                  color: theme.colorScheme.primary,
                )
              : Text(
                  profile.initials,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        const SizedBox(height: 16),
        Text(
          profile.fullName.isEmpty ? 'Employee' : profile.fullName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          profile.email,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 10),
        Chip(
          avatar: const Icon(Icons.badge_outlined, size: 18),
          label: Text(
            profile.employeeCode.isEmpty ? 'N/A' : profile.employeeCode,
          ),
        ),
      ],
    );
  }
}
