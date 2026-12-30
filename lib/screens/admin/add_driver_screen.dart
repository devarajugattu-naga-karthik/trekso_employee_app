import 'package:material_ui/material_ui.dart';

import '../../models/driver.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/driver_form_fields.dart';
import '../../widgets/form_error_banner.dart';

/// Admin form to register a new driver (`POST /admin/drivers`).
class AddDriverScreen extends StatefulWidget {
  const AddDriverScreen({super.key, this.service});

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<AddDriverScreen> createState() => _AddDriverScreenState();
}

class _AddDriverScreenState extends State<AddDriverScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _licenseExpiryController = TextEditingController();
  final _experienceYearsController = TextEditingController();
  final _driverCodeController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AdminManagementService _service;
  late final bool _ownsService;

  String _selectedStatus = DriverStatus.available;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AdminManagementService();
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
    _passwordController.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _saveDriver() async {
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
      final driver = await _service.createDriver(
        name: _nameController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        status: _selectedStatus,
        licenseNumber: _licenseNumberController.text,
        licenseExpiry: _licenseExpiryController.text,
        driverCode: _driverCodeController.text,
        experienceYears:
            experienceText.isEmpty ? null : int.parse(experienceText),
        password: _passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Driver registered successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, driver);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to register driver. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to register driver. Please try again.';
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
        title: const Text('Add Driver'),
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
                  'Register a New Driver',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enter the driver details, license information and status.',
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
                  passwordController: _passwordController,
                  selectedStatus: _selectedStatus,
                  enabled: !_isSaving,
                  futureOnlyExpiry: true,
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
                  text: 'Save Driver',
                  isLoading: _isSaving,
                  onPressed: _saveDriver,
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
