import 'package:material_ui/material_ui.dart';

/// Reusable text field for employee profile forms.
///
/// Supports read-only display, validation, length limits and multi-line input.
class ProfileTextField extends StatelessWidget {
  const ProfileTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helperText,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.maxLength,
    this.maxLines = 1,
    this.readOnly = false,
    this.enabled = true,
    this.prefixIcon,
    this.autofillHints,
  });

  final String label;
  final String? hint;
  final String? helperText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final int? maxLength;
  final int maxLines;
  final bool readOnly;
  final bool enabled;
  final IconData? prefixIcon;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      enabled: enabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLength: maxLength,
      maxLines: maxLines,
      validator: validator,
      autofillHints: autofillHints,
      style: readOnly
          ? TextStyle(color: theme.colorScheme.onSurfaceVariant)
          : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        counterText: '',
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        filled: !readOnly,
        fillColor: readOnly
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
            : null,
      ),
    );
  }
}
