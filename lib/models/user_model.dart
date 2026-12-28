/// Roles supported by the Trekso employee application.
enum UserRole {
  employee,
  driver,
  admin;

  static UserRole? tryParse(String? value) {
    final normalized = value?.trim().toLowerCase();

    if (normalized == null || normalized.isEmpty) return null;

    for (final role in UserRole.values) {
      if (role.name == normalized) return role;
    }

    return null;
  }
}

/// Authenticated user information returned by Laravel.
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.employeeId,
    this.department,
    this.phone,
    this.status,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? employeeId;
  final String? department;
  final String? phone;
  final String? status;

  factory User.fromJson(Map<String, dynamic> json) {
    final role = UserRole.tryParse(json['role']?.toString());

    if (role == null) {
      throw const FormatException('Missing or invalid user role.');
    }

    return User(
      id: (json['id'] ?? '').toString(),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: role,
      employeeId: json['employee_id']?.toString(),
      department: json['department']?.toString(),
      phone: json['phone']?.toString(),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'employee_id': employeeId,
      'department': department,
      'phone': phone,
      'status': status,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? employeeId,
    String? department,
    String? phone,
    String? status,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      employeeId: employeeId ?? this.employeeId,
      department: department ?? this.department,
      phone: phone ?? this.phone,
      status: status ?? this.status,
    );
  }
}
