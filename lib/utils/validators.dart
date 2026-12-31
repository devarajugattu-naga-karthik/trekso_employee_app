/// Reusable form-validation helpers.
/// Every validator returns `null` when the value is valid, or an error message.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
  );

  /// Ensures a field is not empty or only whitespace.
  static String? requiredField(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates a full name (required, minimum 3 characters).
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }

    if (value.trim().length < 3) {
      return 'Full name must contain at least 3 characters';
    }

    return null;
  }

  /// Validates an email address.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }

    return null;
  }

  /// Validates an employee phone number: required, max 15 characters and
  /// only digits, spaces and common separators (+, -, parentheses).
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    final phone = value.trim();
    if (phone.length > 15) {
      return 'Phone number must not exceed 15 characters';
    }

    if (!RegExp(r'^[0-9+\-\s()]+$').hasMatch(phone)) {
      return 'Enter a valid phone number';
    }

    return null;
  }

  /// Validates an optional text field against a maximum length.
  static String? validateMaxLength(
    String? value,
    int maxLength, {
    String fieldName = 'This field',
  }) {
    if (value != null && value.trim().length > maxLength) {
      return '$fieldName must not exceed $maxLength characters';
    }
    return null;
  }

  /// Validates a password (minimum 8 characters).
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must contain at least 8 characters';
    }

    return null;
  }

  /// Ensures the confirmation field matches the original password.
  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != original) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Validates a bus registration number (required, max 50 characters).
  static String? validateBusRegistrationNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Registration number is required';
    }

    if (value.trim().length > 50) {
      return 'Registration number must not exceed 50 characters';
    }

    return null;
  }

  /// Validates bus capacity: required whole number between 1 and 100.
  static String? validateBusCapacity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Capacity is required';
    }

    final capacity = int.tryParse(value.trim());
    if (capacity == null) {
      return 'Enter a valid whole number';
    }

    if (capacity < 1 || capacity > 100) {
      return 'Capacity must be between 1 and 100';
    }

    return null;
  }

  /// Validates a driver full name: required, 3-100 characters.
  static String? validateDriverName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Driver name is required';
    }

    final name = value.trim();
    if (name.length < 3) {
      return 'Driver name must contain at least 3 characters';
    }

    if (name.length > 100) {
      return 'Driver name must not exceed 100 characters';
    }

    return null;
  }

  /// Validates a driver license number: required, max 100 characters.
  static String? validateLicenseNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'License number is required';
    }

    if (value.trim().length > 100) {
      return 'License number must not exceed 100 characters';
    }

    return null;
  }

  /// Validates a license expiry date in `YYYY-MM-DD` format.
  /// When [mustBeFuture] is true, dates before today are rejected.
  static String? validateLicenseExpiry(
    String? value, {
    bool mustBeFuture = false,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'License expiry date is required';
    }

    final raw = value.trim();
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw)) {
      return 'Enter date as YYYY-MM-DD';
    }

    final parsed = DateTime.tryParse(raw);
    if (parsed == null ||
        parsed.year.toString().padLeft(4, '0') != raw.substring(0, 4) ||
        parsed.month.toString().padLeft(2, '0') != raw.substring(5, 7) ||
        parsed.day.toString().padLeft(2, '0') != raw.substring(8, 10)) {
      return 'Enter a valid date';
    }

    if (mustBeFuture) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final date = DateTime(parsed.year, parsed.month, parsed.day);
      if (date.isBefore(today)) {
        return 'License expiry must be today or a future date';
      }
    }

    return null;
  }

  /// Validates optional experience years: whole number between 0 and 60.
  static String? validateExperienceYears(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final years = int.tryParse(value.trim());
    if (years == null) {
      return 'Enter a valid whole number';
    }

    if (years < 0 || years > 60) {
      return 'Experience must be between 0 and 60 years';
    }

    return null;
  }

  /// Validates an optional driver code: max 50 characters.
  static String? validateDriverCode(String? value) {
    if (value != null && value.trim().length > 50) {
      return 'Driver code must not exceed 50 characters';
    }
    return null;
  }

  /// Validates an optional password: minimum 8 characters when provided.
  static String? validateOptionalPassword(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    if (value.length < 8) {
      return 'Password must contain at least 8 characters';
    }
    return null;
  }

  /// Validates a route name: required, max 100 characters.
  static String? validateRouteName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Route name is required';
    }
    if (value.trim().length > 100) {
      return 'Route name must not exceed 100 characters';
    }
    return null;
  }

  /// Validates a route code: required, max 50 characters.
  static String? validateRouteCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Route code is required';
    }
    if (value.trim().length > 50) {
      return 'Route code must not exceed 50 characters';
    }
    return null;
  }

  /// Validates a route starting point: required, max 150 characters.
  static String? validateRouteStartLocation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Starting point is required';
    }
    if (value.trim().length > 150) {
      return 'Starting point must not exceed 150 characters';
    }
    return null;
  }

  /// Validates a route destination: required, max 150 characters and must
  /// differ from [startLocation].
  static String? validateRouteDestination(
    String? value, {
    String startLocation = '',
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Destination is required';
    }
    if (value.trim().length > 150) {
      return 'Destination must not exceed 150 characters';
    }
    if (startLocation.trim().isNotEmpty &&
        value.trim().toLowerCase() == startLocation.trim().toLowerCase()) {
      return 'Destination must be different from the starting point';
    }
    return null;
  }

  /// Validates an optional route description: max 1000 characters.
  static String? validateRouteDescription(String? value) {
    if (value != null && value.trim().length > 1000) {
      return 'Description must not exceed 1000 characters';
    }
    return null;
  }

  /// Validates an optional estimated duration in minutes (1 - 1440).
  static String? validateRouteEstimatedDuration(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final minutes = int.tryParse(value.trim());
    if (minutes == null) {
      return 'Enter a valid whole number';
    }
    if (minutes < 1 || minutes > 1440) {
      return 'Duration must be between 1 and 1440 minutes';
    }
    return null;
  }

  /// Validates a stop name: required, max 150 characters.
  static String? validateStopName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Stop name is required';
    }
    if (value.trim().length > 150) {
      return 'Stop name must not exceed 150 characters';
    }
    return null;
  }

  /// Validates an optional stop address/location: max 255 characters.
  static String? validateStopAddress(String? value) {
    if (value != null && value.trim().length > 255) {
      return 'Address must not exceed 255 characters';
    }
    return null;
  }

  /// Validates a stop sequence/order: required positive whole number.
  static String? validateStopOrder(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Stop order is required';
    }
    final order = int.tryParse(value.trim());
    if (order == null) {
      return 'Enter a valid whole number';
    }
    if (order < 1) {
      return 'Stop order must be a positive number';
    }
    return null;
  }
}

