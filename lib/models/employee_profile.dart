/// Employee profile returned by `GET /api/v1/employee/profile`.
///
/// Field names mirror the Laravel `EmployeeProfileController` payload.
/// Passwords, tokens and other confidential fields are never part of this model.
class EmployeeProfile {
  const EmployeeProfile({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.email,
    this.phone,
    this.department,
    this.designation,
    this.address,
    this.officeLocation,
    this.joiningDate,
  });

  final String id;
  final String employeeCode;
  final String fullName;
  final String email;
  final String? phone;
  final String? department;
  final String? designation;
  final String? address;
  final String? officeLocation;
  final String? joiningDate;

  factory EmployeeProfile.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id == null) {
      throw const FormatException('Employee profile id is missing.');
    }

    return EmployeeProfile(
      id: id.toString(),
      employeeCode: json['employee_code']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: _nullableString(json['phone']),
      department: _nullableString(json['department']),
      designation: _nullableString(json['designation']),
      address: _nullableString(json['address']),
      officeLocation: _nullableString(json['office_location']),
      joiningDate: _nullableString(json['joining_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_code': employeeCode,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'department': department,
      'designation': designation,
      'address': address,
      'office_location': officeLocation,
      'joining_date': joiningDate,
    };
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  /// Two-letter initials used by the profile avatar placeholder.
  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  EmployeeProfile copyWith({
    String? id,
    String? employeeCode,
    String? fullName,
    String? email,
    String? phone,
    String? department,
    String? designation,
    String? address,
    String? officeLocation,
    String? joiningDate,
  }) {
    return EmployeeProfile(
      id: id ?? this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      address: address ?? this.address,
      officeLocation: officeLocation ?? this.officeLocation,
      joiningDate: joiningDate ?? this.joiningDate,
    );
  }
}
