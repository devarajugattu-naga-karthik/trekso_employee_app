import 'package:material_ui/material_ui.dart';

import '../models/bus.dart';
import '../utils/validators.dart';
import 'custom_text_field.dart';

/// Shared form fields for registering and editing a bus.
class BusFormFields extends StatelessWidget {
  const BusFormFields({
    super.key,
    required this.registrationController,
    required this.capacityController,
    required this.selectedStatus,
    required this.onStatusChanged,
    this.enabled = true,
  });

  final TextEditingController registrationController;
  final TextEditingController capacityController;
  final String selectedStatus;
  final ValueChanged<String?> onStatusChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextField(
          label: 'Registration Number',
          hint: 'e.g. AP16AB1234',
          prefixIcon: Icons.confirmation_number_outlined,
          controller: registrationController,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          validator: Validators.validateBusRegistrationNumber,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Bus Capacity',
          hint: 'Enter capacity (1 - 100)',
          prefixIcon: Icons.event_seat_outlined,
          controller: capacityController,
          enabled: enabled,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          validator: Validators.validateBusCapacity,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: BusStatus.values.contains(selectedStatus)
              ? selectedStatus
              : BusStatus.active,
          decoration: const InputDecoration(
            labelText: 'Bus Status',
            prefixIcon: Icon(Icons.flag_outlined),
          ),
          items: BusStatus.values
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
              return 'Bus status is required';
            }
            return null;
          },
        ),
      ],
    );
  }
}
