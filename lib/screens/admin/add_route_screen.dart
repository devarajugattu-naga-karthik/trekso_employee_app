import 'package:material_ui/material_ui.dart';

import '../../models/bus_route.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/form_error_banner.dart';
import '../../widgets/route_form_fields.dart';

/// Admin form to create a new route (`POST /admin/routes`).
class AddRouteScreen extends StatefulWidget {
  const AddRouteScreen({super.key, this.service});

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<AddRouteScreen> createState() => _AddRouteScreenState();
}

class _AddRouteScreenState extends State<AddRouteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _routeNameController = TextEditingController();
  final _routeCodeController = TextEditingController();
  final _startLocationController = TextEditingController();
  final _endLocationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();

  late final AdminManagementService _service;
  late final bool _ownsService;

  String _selectedStatus = RouteStatus.active;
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
    _routeNameController.dispose();
    _routeCodeController.dispose();
    _startLocationController.dispose();
    _endLocationController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _saveRoute() async {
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
      final route = await _service.createRoute(
        routeName: _routeNameController.text,
        routeCode: _routeCodeController.text,
        startLocation: _startLocationController.text,
        endLocation: _endLocationController.text,
        status: _selectedStatus,
        description: _descriptionController.text,
        estimatedDuration: int.tryParse(_durationController.text.trim()),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Route created successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, route);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to create route. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to create route. Please try again.';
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
      appBar: AppBar(title: const Text('Add Route')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Create a New Route',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enter the route name, code, starting point and destination.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                RouteFormFields(
                  routeNameController: _routeNameController,
                  routeCodeController: _routeCodeController,
                  startLocationController: _startLocationController,
                  endLocationController: _endLocationController,
                  descriptionController: _descriptionController,
                  durationController: _durationController,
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
                  text: 'Save Route',
                  isLoading: _isSaving,
                  onPressed: _saveRoute,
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
