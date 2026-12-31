import 'package:material_ui/material_ui.dart';

import '../../models/bus_route.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/form_error_banner.dart';
import '../../widgets/route_form_fields.dart';

/// Admin form to edit an existing route (`PUT /admin/routes/{id}`).
class EditRouteScreen extends StatefulWidget {
  const EditRouteScreen({
    super.key,
    required this.route,
    this.service,
  });

  final BusRoute route;

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<EditRouteScreen> createState() => _EditRouteScreenState();
}

class _EditRouteScreenState extends State<EditRouteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _routeNameController;
  late final TextEditingController _routeCodeController;
  late final TextEditingController _startLocationController;
  late final TextEditingController _endLocationController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _durationController;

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

    final route = widget.route;
    _routeNameController = TextEditingController(text: route.routeName);
    _routeCodeController = TextEditingController(text: route.routeCode);
    _startLocationController =
        TextEditingController(text: route.startLocation);
    _endLocationController = TextEditingController(text: route.endLocation);
    _descriptionController =
        TextEditingController(text: route.description ?? '');
    _durationController = TextEditingController(
      text: route.estimatedDuration != null
          ? route.estimatedDuration.toString()
          : '',
    );
    _selectedStatus = RouteStatus.values.contains(route.status)
        ? route.status
        : RouteStatus.active;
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
      final durationText = _durationController.text.trim();
      final duration = durationText.isEmpty ? null : int.tryParse(durationText);
      final description = _descriptionController.text.trim();

      final updated = await _service.updateRoute(
        widget.route.id,
        routeName: _routeNameController.text,
        routeCode: _routeCodeController.text,
        startLocation: _startLocationController.text,
        endLocation: _endLocationController.text,
        status: _selectedStatus,
        description: description.isEmpty ? null : description,
        clearDescription: description.isEmpty,
        estimatedDuration: duration,
        clearEstimatedDuration: duration == null,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Route updated successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to update route. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to update route. Please try again.';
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
      appBar: AppBar(title: const Text('Edit Route')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Edit Route Details',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Update the route name, code, endpoints, description or status.',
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
