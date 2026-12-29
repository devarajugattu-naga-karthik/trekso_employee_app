import 'package:material_ui/material_ui.dart';

import '../../models/employee_profile.dart';
import '../../services/api_service.dart';
import '../../services/employee_service.dart';
import '../../utils/validators.dart';
import '../../widgets/profile_info_card.dart';
import '../../widgets/profile_text_field.dart';

/// Allows an employee to edit only permitted profile fields:
/// phone number, address and department.
///
/// Employee code, full name, email and designation are read-only.
class EditEmployeeProfileScreen extends StatefulWidget {
  const EditEmployeeProfileScreen({
    super.key,
    required this.profile,
    this.service,
  });

  final EmployeeProfile profile;

  /// Injectable service for tests; production uses the default instance.
  final EmployeeService? service;

  @override
  State<EditEmployeeProfileScreen> createState() =>
      _EditEmployeeProfileScreenState();
}

class _EditEmployeeProfileScreenState
    extends State<EditEmployeeProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _departmentController;

  late final EmployeeService _service;
  late final bool _ownsService;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? EmployeeService();

    final profile = widget.profile;
    _phoneController = TextEditingController(text: profile.phone ?? '');
    _addressController = TextEditingController(text: profile.address ?? '');
    _departmentController =
        TextEditingController(text: profile.department ?? '');
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _addressController.dispose();
    _departmentController.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final updated = await _service.updateProfile(
        phone: _phoneController.text,
        address: _addressController.text,
        department: _departmentController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Employee profile updated successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _messageFor(error);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to update profile. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _messageFor(ApiException error) {
    if (error.statusCode == 401) {
      return 'Your session has expired. Please login again.';
    }
    if (error.statusCode == 403) {
      return 'You do not have permission to update this profile.';
    }
    if (error.statusCode == 404) {
      return 'Employee profile not found.';
    }
    if (error.statusCode == 422) {
      return error.detailedMessage;
    }
    return error.message;
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Editable Information',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You can update your phone number, address and department.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                ProfileTextField(
                  label: 'Phone Number',
                  hint: 'Enter your phone number',
                  controller: _phoneController,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  maxLength: 15,
                  enabled: !_isSaving,
                  validator: Validators.validatePhone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                ),
                const SizedBox(height: 16),
                ProfileTextField(
                  label: 'Address',
                  hint: 'Enter your address',
                  controller: _addressController,
                  prefixIcon: Icons.location_on_outlined,
                  keyboardType: TextInputType.multiline,
                  maxLines: 3,
                  maxLength: 255,
                  enabled: !_isSaving,
                  validator: (value) => Validators.validateMaxLength(
                    value,
                    255,
                    fieldName: 'Address',
                  ),
                ),
                const SizedBox(height: 16),
                ProfileTextField(
                  label: 'Department',
                  hint: 'Enter your department',
                  controller: _departmentController,
                  prefixIcon: Icons.apartment_outlined,
                  maxLength: 100,
                  enabled: !_isSaving,
                  validator: (value) => Validators.validateMaxLength(
                    value,
                    100,
                    fieldName: 'Department',
                  ),
                ),
                const SizedBox(height: 24),
                ProfileInfoCard(
                  title: 'Read-only Information',
                  icon: Icons.lock_outline,
                  children: [
                    ProfileInfoRow(
                      label: 'Full Name',
                      value: _display(profile.fullName),
                      icon: Icons.person_outline,
                      isSensitive: true,
                    ),
                    const Divider(height: 1),
                    ProfileInfoRow(
                      label: 'Employee Code',
                      value: _display(profile.employeeCode),
                      icon: Icons.badge_outlined,
                      isSensitive: true,
                    ),
                    const Divider(height: 1),
                    ProfileInfoRow(
                      label: 'Email Address',
                      value: _display(profile.email),
                      icon: Icons.email_outlined,
                      isSensitive: true,
                    ),
                    const Divider(height: 1),
                    ProfileInfoRow(
                      label: 'Designation',
                      value: _display(profile.designation),
                      icon: Icons.assignment_ind_outlined,
                      isSensitive: true,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'These fields are managed by the administrator and cannot be changed here.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSaving ? null : _saveChanges,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: _isSaving
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text('Saving...'),
                          ],
                        )
                      : const Text('Save Changes'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('Cancel'),
                ),
              ],
            ),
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
