import 'package:flutter_test/flutter_test.dart';
import 'package:trekso_employee_app/models/employee_profile.dart';

void main() {
  test('fromJson parses the Laravel employee profile payload', () {
    final profile = EmployeeProfile.fromJson({
      'id': 1,
      'employee_code': 'EMP001',
      'full_name': 'Ravi Kumar',
      'email': 'employee1@example.test',
      'phone': '9000000002',
      'department': 'Technology',
      'designation': 'Developer',
      'address': '42 MG Road, Kochi',
      'office_location': 'Kochi',
      'joining_date': '2026-01-15',
    });

    expect(profile.id, '1');
    expect(profile.employeeCode, 'EMP001');
    expect(profile.fullName, 'Ravi Kumar');
    expect(profile.email, 'employee1@example.test');
    expect(profile.phone, '9000000002');
    expect(profile.department, 'Technology');
    expect(profile.designation, 'Developer');
    expect(profile.address, '42 MG Road, Kochi');
    expect(profile.officeLocation, 'Kochi');
    expect(profile.joiningDate, '2026-01-15');
    expect(profile.initials, 'RK');
  });

  test('fromJson handles nullable and missing fields safely', () {
    final profile = EmployeeProfile.fromJson({
      'id': 2,
      'employee_code': 'EMP002',
      'full_name': 'Meena Sharma',
      'email': 'employee2@example.test',
      'phone': null,
      'department': null,
      'designation': '   ',
      'address': null,
    });

    expect(profile.phone, isNull);
    expect(profile.department, isNull);
    expect(profile.designation, isNull);
    expect(profile.address, isNull);
    expect(profile.officeLocation, isNull);
    expect(profile.joiningDate, isNull);
    expect(profile.initials, 'MS');
  });

  test('fromJson rejects a payload without an id', () {
    expect(
      () => EmployeeProfile.fromJson({
        'employee_code': 'EMP001',
        'full_name': 'Ravi Kumar',
        'email': 'employee1@example.test',
      }),
      throwsA(isA<FormatException>()),
    );
  });

  test('toJson round-trips the profile fields', () {
    const profile = EmployeeProfile(
      id: '1',
      employeeCode: 'EMP001',
      fullName: 'Ravi Kumar',
      email: 'employee1@example.test',
      phone: '9000000002',
      department: 'Technology',
      designation: 'Developer',
      address: '42 MG Road, Kochi',
      officeLocation: 'Kochi',
      joiningDate: '2026-01-15',
    );

    final json = profile.toJson();
    expect(json['id'], '1');
    expect(json['employee_code'], 'EMP001');
    expect(json['full_name'], 'Ravi Kumar');
    expect(json['email'], 'employee1@example.test');
    expect(json['phone'], '9000000002');
    expect(json['address'], '42 MG Road, Kochi');
    expect(json['office_location'], 'Kochi');
    expect(json['joining_date'], '2026-01-15');
  });

  test('copyWith updates only the provided fields', () {
    const profile = EmployeeProfile(
      id: '1',
      employeeCode: 'EMP001',
      fullName: 'Ravi Kumar',
      email: 'employee1@example.test',
      department: 'Technology',
    );

    final updated = profile.copyWith(phone: '9111111111');

    expect(updated.phone, '9111111111');
    expect(updated.employeeCode, 'EMP001');
    expect(updated.fullName, 'Ravi Kumar');
    expect(updated.department, 'Technology');
  });

  test('initials handles single names and empty names', () {
    const single = EmployeeProfile(
      id: '1',
      employeeCode: 'EMP001',
      fullName: 'Ravi',
      email: 'ravi@example.test',
    );
    const empty = EmployeeProfile(
      id: '2',
      employeeCode: 'EMP002',
      fullName: '',
      email: 'empty@example.test',
    );

    expect(single.initials, 'RA');
    expect(empty.initials, '?');
  });
}
