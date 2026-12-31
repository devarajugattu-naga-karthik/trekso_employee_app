import 'package:material_ui/material_ui.dart';

import '../models/bus_route.dart';
import '../utils/validators.dart';
import 'custom_text_field.dart';

/// Shared form fields for adding and editing a route.
class RouteFormFields extends StatelessWidget {
  const RouteFormFields({
    super.key,
    required this.routeNameController,
    required this.routeCodeController,
    required this.startLocationController,
    required this.endLocationController,
    required this.descriptionController,
    required this.durationController,
    required this.selectedStatus,
    required this.onStatusChanged,
    this.enabled = true,
  });

  final TextEditingController routeNameController;
  final TextEditingController routeCodeController;
  final TextEditingController startLocationController;
  final TextEditingController endLocationController;
  final TextEditingController descriptionController;
  final TextEditingController durationController;
  final String selectedStatus;
  final ValueChanged<String?> onStatusChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextField(
          label: 'Route Name',
          hint: 'e.g. Vijayawada - Guntur',
          prefixIcon: Icons.route_outlined,
          controller: routeNameController,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          validator: Validators.validateRouteName,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Route Code',
          hint: 'e.g. RTE003',
          prefixIcon: Icons.confirmation_number_outlined,
          controller: routeCodeController,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          validator: Validators.validateRouteCode,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Starting Point',
          hint: 'e.g. Vijayawada',
          prefixIcon: Icons.trip_origin,
          controller: startLocationController,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          validator: Validators.validateRouteStartLocation,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Destination',
          hint: 'e.g. Guntur',
          prefixIcon: Icons.location_on_outlined,
          controller: endLocationController,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          validator: (value) => Validators.validateRouteDestination(
            value,
            startLocation: startLocationController.text,
          ),
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Description (Optional)',
          hint: 'Short description of the route',
          prefixIcon: Icons.notes_outlined,
          controller: descriptionController,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          validator: Validators.validateRouteDescription,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Estimated Duration (minutes, optional)',
          hint: 'e.g. 75',
          prefixIcon: Icons.timer_outlined,
          controller: durationController,
          enabled: enabled,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          validator: Validators.validateRouteEstimatedDuration,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: RouteStatus.values.contains(selectedStatus)
              ? selectedStatus
              : RouteStatus.active,
          decoration: const InputDecoration(
            labelText: 'Route Status',
            prefixIcon: Icon(Icons.flag_outlined),
          ),
          items: RouteStatus.values
              .map(
                (status) => DropdownMenuItem<String>(
                  value: status,
                  child: Text(status),
                ),
              )
              .toList(),
          onChanged: enabled ? onStatusChanged : null,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Route status is required';
            }
            return null;
          },
        ),
      ],
    );
  }
}
