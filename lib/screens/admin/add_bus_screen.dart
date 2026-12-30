import 'package:material_ui/material_ui.dart';

import '../../models/bus.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../widgets/bus_form_fields.dart';
import '../../widgets/custom_button.dart';

/// Admin form to register a new bus (`POST /admin/buses`).
class AddBusScreen extends StatefulWidget {
  const AddBusScreen({super.key, this.service});

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<AddBusScreen> createState() => _AddBusScreenState();
}

class _AddBusScreenState extends State<AddBusScreen> {
  final _formKey = GlobalKey<FormState>();
  final _registrationController = TextEditingController();
  final _capacityController = TextEditingController();

  late final AdminManagementService _service;
  late final bool _ownsService;

  String _selectedStatus = BusStatus.active;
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
    _registrationController.dispose();
    _capacityController.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _saveBus() async {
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
      final bus = await _service.createBus(
        registrationNumber: _registrationController.text,
        capacity: int.parse(_capacityController.text.trim()),
        status: _selectedStatus,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bus registered successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, bus);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to register bus. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to register bus. Please try again.';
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
        title: const Text('Add Bus'),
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
                  'Register a New Bus',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enter the bus registration number, seating capacity and status.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                BusFormFields(
                  registrationController: _registrationController,
                  capacityController: _capacityController,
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
                  _ErrorBanner(message: _errorMessage!),
                ],
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Save Bus',
                  isLoading: _isSaving,
                  onPressed: _saveBus,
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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: colorScheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colorScheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
