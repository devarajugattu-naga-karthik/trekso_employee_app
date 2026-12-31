/// Driver status values supported by the backend (`drivers.availability_status`).
class DriverStatus {
  DriverStatus._();

  static const String available = 'Available';
  static const String assigned = 'Assigned';
  static const String inactive = 'Inactive';

  static const List<String> values = [available, assigned, inactive];
}

/// Driver record returned by the admin driver management API.
class Driver {
  const Driver({
    required this.id,
    required this.driverCode,
    required this.name,
    required this.phone,
    required this.email,
    this.licenseNumber,
    this.licenseExpiry,
    this.experienceYears = 0,
    required this.status,
    this.assignedBusId,
    this.assignedBusNumber,
  });

  final String id;
  final String driverCode;
  final String name;
  final String phone;
  final String email;
  final String? licenseNumber;
  final String? licenseExpiry;
  final int experienceYears;
  final String status;
  final String? assignedBusId;
  final String? assignedBusNumber;

  factory Driver.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId == null) {
      throw const FormatException('Driver id is missing.');
    }

    final assignedBus = json['assigned_bus'];
    String? assignedBusId;
    String? assignedBusNumber;

    if (assignedBus is Map) {
      final busMap = Map<String, dynamic>.from(assignedBus);
      assignedBusId = busMap['id']?.toString();
      assignedBusNumber =
          (busMap['registration_number'] ?? busMap['bus_number'])?.toString();
    }

    return Driver(
      id: rawId.toString(),
      driverCode: json['driver_code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      licenseNumber: _nullableString(json['license_number']),
      licenseExpiry: _nullableString(json['license_expiry']),
      experienceYears:
          int.tryParse(json['experience_years']?.toString() ?? '') ?? 0,
      status: _normalizeStatus(
        json['status'] ?? json['availability_status'],
      ),
      assignedBusId: assignedBusId,
      assignedBusNumber: assignedBusNumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_code': driverCode,
      'name': name,
      'phone': phone,
      'email': email,
      'license_number': licenseNumber,
      'license_expiry': licenseExpiry,
      'experience_years': experienceYears,
      'status': status,
      'availability_status': status,
      'assigned_bus': (assignedBusId != null || assignedBusNumber != null)
          ? {
              'id': assignedBusId,
              'registration_number': assignedBusNumber,
              'bus_number': assignedBusNumber,
            }
          : null,
    };
  }

  static String _normalizeStatus(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return DriverStatus.available;
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  String get assignedBusLabel =>
      (assignedBusNumber != null && assignedBusNumber!.isNotEmpty)
          ? assignedBusNumber!
          : 'Not assigned';

  Driver copyWith({
    String? id,
    String? driverCode,
    String? name,
    String? phone,
    String? email,
    String? licenseNumber,
    String? licenseExpiry,
    int? experienceYears,
    String? status,
    String? assignedBusId,
    String? assignedBusNumber,
    bool clearAssignedBus = false,
  }) {
    return Driver(
      id: id ?? this.id,
      driverCode: driverCode ?? this.driverCode,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseExpiry: licenseExpiry ?? this.licenseExpiry,
      experienceYears: experienceYears ?? this.experienceYears,
      status: status ?? this.status,
      assignedBusId:
          clearAssignedBus ? null : (assignedBusId ?? this.assignedBusId),
      assignedBusNumber: clearAssignedBus
          ? null
          : (assignedBusNumber ?? this.assignedBusNumber),
    );
  }
}
