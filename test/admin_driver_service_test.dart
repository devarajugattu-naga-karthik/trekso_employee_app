import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trekso_employee_app/models/driver.dart';
import 'package:trekso_employee_app/services/admin_management_service.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';

class _FakeStorage extends AuthStorageService {
  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<void> clearToken() async {}
}

Map<String, dynamic> _driverPayload() => {
      'id': 7,
      'driver_code': 'DRV007',
      'name': 'Ramesh Kumar',
      'phone': '9876543210',
      'email': 'ramesh@example.com',
      'license_number': 'LIC-007',
      'license_expiry': '2028-12-31',
      'experience_years': 4,
      'status': 'Available',
      'availability_status': 'Available',
      'assigned_bus': null,
    };

void main() {
  test('createDriver posts expected payload and parses driver', () async {
    http.Request? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Driver registered successfully.',
          'errors': null,
          'data': _driverPayload(),
        }),
        201,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = AdminManagementService(
      apiService: ApiService(client: client),
      authStorage: _FakeStorage(),
    );

    final driver = await service.createDriver(
      name: 'Ramesh Kumar',
      phone: '9876543210',
      email: 'ramesh@example.com',
      status: DriverStatus.available,
      licenseNumber: 'LIC-007',
      licenseExpiry: '2028-12-31',
      driverCode: 'DRV007',
      experienceYears: 4,
      password: 'Secret@123',
    );

    expect(captured, isNotNull);
    expect(captured!.method, 'POST');
    expect(captured!.url.path, endsWith('/api/v1/admin/drivers'));
    expect(captured!.headers['Authorization'], 'Bearer test-token');

    final body = jsonDecode(captured!.body) as Map<String, dynamic>;
    expect(body['name'], 'Ramesh Kumar');
    expect(body['phone'], '9876543210');
    expect(body['email'], 'ramesh@example.com');
    expect(body['status'], 'available');
    expect(body['license_number'], 'LIC-007');
    expect(body['license_expiry'], '2028-12-31');
    expect(body['driver_code'], 'DRV007');
    expect(body['experience_years'], 4);
    expect(body['password'], 'Secret@123');

    expect(driver.id, '7');
    expect(driver.driverCode, 'DRV007');
    expect(driver.name, 'Ramesh Kumar');
    expect(driver.status, DriverStatus.available);
  });

  test('createDriver omits optional blanks and updateDriver sends PUT', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Driver updated successfully.',
          'errors': null,
          'data': {
            ..._driverPayload(),
            'status': 'Inactive',
            'availability_status': 'Inactive',
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = AdminManagementService(
      apiService: ApiService(client: client),
      authStorage: _FakeStorage(),
    );

    await service.createDriver(
      name: 'Ramesh Kumar',
      phone: '9876543210',
      email: 'ramesh@example.com',
      status: DriverStatus.available,
      licenseNumber: 'LIC-007',
      licenseExpiry: '2028-12-31',
      driverCode: '',
      password: '',
    );

    final createBody =
        jsonDecode(requests.first.body) as Map<String, dynamic>;
    expect(createBody.containsKey('driver_code'), isFalse);
    expect(createBody.containsKey('experience_years'), isFalse);
    expect(createBody.containsKey('password'), isFalse);

    final updated = await service.updateDriver(
      '7',
      name: 'Ramesh Updated',
      phone: '9000000009',
      email: 'ramesh.updated@example.com',
      status: DriverStatus.inactive,
      driverCode: 'DRV007',
      licenseNumber: 'LIC-007',
      licenseExpiry: '2028-12-31',
      experienceYears: 5,
    );

    expect(requests.last.method, 'PUT');
    expect(requests.last.url.path, endsWith('/api/v1/admin/drivers/7'));

    final updateBody =
        jsonDecode(requests.last.body) as Map<String, dynamic>;
    expect(updateBody['name'], 'Ramesh Updated');
    expect(updateBody['phone'], '9000000009');
    expect(updateBody['email'], 'ramesh.updated@example.com');
    expect(updateBody['status'], 'inactive');
    expect(updateBody['license_number'], 'LIC-007');
    expect(updateBody['experience_years'], 5);
    expect(updateBody.containsKey('password'), isFalse);

    expect(updated.status, DriverStatus.inactive);
    expect(updated.name, 'Ramesh Kumar');
  });

  test('fetchDrivers surfaces backend error message', () async {
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'success': false,
          'message': 'You do not have permission to access this resource.',
          'errors': null,
          'data': null,
        }),
        403,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = AdminManagementService(
      apiService: ApiService(client: client),
      authStorage: _FakeStorage(),
    );

    expect(
      () => service.fetchDrivers(),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'statusCode', 403)
            .having(
              (error) => error.message,
              'message',
              'You do not have permission to access this resource.',
            ),
      ),
    );
  });
}
