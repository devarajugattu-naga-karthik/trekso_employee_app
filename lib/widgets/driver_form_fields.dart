import 'package:material_ui/material_ui.dart';

import '../models/driver.dart';
import '../utils/validators.dart';
import 'custom_text_field.dart';

/// Shared form fields for adding and editing a driver.
class DriverFormFields extends StatelessWidget {
  const DriverFormFields({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.licenseNumberController,
    required this.licenseExpiryController,
    required this.experienceYearsController,
    required this.driverCodeController,
    required this.selectedStatus,
    required this.onStatusChanged,
    this.passwordController,
    this.enabled = true,
    this.futureOnlyExpiry = false,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController licenseNumberController;
  final TextEditingController licenseExpiryController;
  final TextEditingController experienceYearsController;
  final TextEditingController driverCodeController;
  final TextEditingController? passwordController;
  final String selectedStatus;
  final ValueChanged<String?> onStatusChanged;
  final bool enabled;
  final bool futureOnlyExpiry;

  Future<void> _pickExpiryDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = futureOnlyExpiry ? today : DateTime(2000);
    final lastDate = DateTime(now.year + 30, 12, 31);

    DateTime initialDate = today;
    final parsed = DateTime.tryParse(licenseExpiryController.text.trim());
    if (parsed != null) {
      initialDate = DateTime(parsed.year, parsed.month, parsed.day);
    }
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }
    if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');
      licenseExpiryController.text = '${picked.year}-$month-$day';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextField(
          label: 'Driver Name',
          hint: 'e.g. Ramesh Kumar',
          prefixIcon: Icons.person_outline,
          controller: nameController,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          validator: Validators.validateDriverName,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Phone Number',
          hint: 'e.g. 9876543210',
          prefixIcon: Icons.phone_outlined,
          controller: phoneController,
          enabled: enabled,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          validator: Validators.validatePhone,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Email Address',
          hint: 'e.g. driver@example.com',
          prefixIcon: Icons.email_outlined,
          controller: emailController,
          enabled: enabled,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          validator: Validators.validateEmail,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: DriverStatus.values.contains(selectedStatus)
              ? selectedStatus
              : DriverStatus.available,
          decoration: const InputDecoration(
            labelText: 'Driver Status',
            prefixIcon: Icon(Icons.flag_outlined),
          ),
          items: DriverStatus.values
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
              return 'Driver status is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'License Number',
          hint: 'e.g. AP-DRV-00000099',
          prefixIcon: Icons.badge_outlined,
          controller: licenseNumberController,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          validator: Validators.validateLicenseNumber,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: licenseExpiryController,
          enabled: enabled,
          keyboardType: TextInputType.datetime,
          textInputAction: TextInputAction.next,
          validator: (value) => Validators.validateLicenseExpiry(
            value,
            mustBeFuture: futureOnlyExpiry,
          ),
          decoration: InputDecoration(
            labelText: 'License Expiry',
            hintText: 'YYYY-MM-DD',
            prefixIcon: const Icon(Icons.event_outlined),
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_month_outlined),
              tooltip: 'Select date',
              onPressed: enabled ? () => _pickExpiryDate(context) : null,
            ),
          ),
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Experience (Years) - Optional',
          hint: 'e.g. 4',
          prefixIcon: Icons.timeline_outlined,
          controller: experienceYearsController,
          enabled: enabled,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          validator: Validators.validateExperienceYears,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Driver Code - Optional',
          hint: 'Auto-generated if left blank',
          prefixIcon: Icons.tag_outlined,
          controller: driverCodeController,
          enabled: enabled,
          textInputAction: passwordController != null
              ? TextInputAction.next
              : TextInputAction.done,
          validator: Validators.validateDriverCode,
        ),
        if (passwordController != null) ...[
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Password - Optional',
            hint: 'Minimum 8 characters',
            prefixIcon: Icons.lock_outline,
            controller: passwordController,
            enabled: enabled,
            isPassword: true,
            textInputAction: TextInputAction.done,
            validator: Validators.validateOptionalPassword,
          ),
        ],
      ],
    );
  }
}
