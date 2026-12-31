import 'package:material_ui/material_ui.dart';

import '../../models/driver.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/driver_form_fields.dart';
import '../../widgets/form_error_banner.dart';

/// Admin form to edit permitted driver details (`PUT /admin/drivers/{id}`).
class EditDriverScreen extends StatefulWidget {
  const EditDriverScreen({
    super.key,
    required this.driver,
    this.service,
  });

  final Driver driver;

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<EditDriverScreen> createState() => _EditDriverScreenState();
}

class _EditDriverScreenState extends State<EditDriverScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _licenseNumberController;
  late final TextEditingController _licenseExpiryController;
  late final TextEditingController _experienceYearsController;
  late final TextEditingController _driverCodeController;

  late final AdminManagementService _service;
  late final bool _ownsService;

  late String _selectedStatus;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AdminManagementService();

    final driver = widget.driver;
    _nameController = TextEditingController(text: driver.name);
    _phoneController = TextEditingController(text: driver.phone);
    _emailController = TextEditingController(text: driver.email);
    _licenseNumberController =
        TextEditingController(text: driver.licenseNumber ?? '');
    _licenseExpiryController =
        TextEditingController(text: driver.licenseExpiry ?? '');
    _experienceYearsController =
        TextEditingController(text: driver.experienceYears.toString());
    _driverCodeController = TextEditingController(text: driver.driverCode);
    _selectedStatus = DriverStatus.values.contains(driver.status)
        ? driver.status
        : DriverStatus.available;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _licenseNumberController.dispose();
    _licenseExpiryController.dispose();
    _experienceYearsController.dispose();
    _driverCodeController.dispose();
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
      final experienceText = _experienceYearsController.text.trim();
      final updated = await _service.updateDriver(
        widget.driver.id,
        name: _nameController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        status: _selectedStatus,
        driverCode: _driverCodeController.text,
        licenseNumber: _licenseNumberController.text,
        licenseExpiry: _licenseExpiryController.text,
        experienceYears:
            experienceText.isEmpty ? null : int.parse(experienceText),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Driver updated successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to update driver. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to update driver. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Driver'),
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
                  'Edit Driver Details',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Update the driver information permitted for administrator editing.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                DriverFormFields(
                  nameController: _nameController,
                  phoneController: _phoneController,
                  emailController: _emailController,
                  licenseNumberController: _licenseNumberController,
                  licenseExpiryController: _licenseExpiryController,
                  experienceYearsController: _experienceYearsController,
                  driverCodeController: _driverCodeController,
                  selectedStatus: _selectedStatus,
                  enabled: !_isSaving,
                  onStatusChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedStatus = value;
                      });
                    }
                  },
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  FormErrorBanner(message: _errorMessage!),
                ],
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Save Changes',
                  isLoading: _isSaving,
                  onPressed: _saveChanges,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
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
}
