import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trekso_employee_app/services/admin_management_service.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';

class _FakeStorage extends AuthStorageService {
  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<void> clearToken() async {}
}

void main() {
  test('assignDriver posts driver_id to assign-driver endpoint', () async {
    http.Request? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Driver assigned successfully.',
          'errors': null,
          'data': {
            'bus_id': 1,
            'driver_id': 7,
            'assigned': true,
            'bus': {
              'id': 1,
              'bus_number': 'AP16AB1234',
              'registration_number': 'AP16AB1234',
              'bus_name': 'City Express',
              'capacity': 40,
              'bus_type': 'AC',
              'status': 'Active',
              'driver_id': 7,
              'driver': {
                'id': 7,
                'driver_code': 'DRV007',
                'name': 'Ramesh Kumar',
                'phone': '9876543210',
                'email': 'ramesh@example.com',
                'status': 'Assigned',
                'availability_status': 'Assigned',
              },
            },
            'driver': {
              'id': 7,
              'driver_code': 'DRV007',
              'name': 'Ramesh Kumar',
              'phone': '9876543210',
              'email': 'ramesh@example.com',
              'status': 'Assigned',
              'availability_status': 'Assigned',
            },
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

    final result = await service.assignDriver(busId: '1', driverId: '7');

    expect(captured, isNotNull);
    expect(captured!.method, 'POST');
    expect(captured!.url.path, endsWith('/api/v1/admin/buses/1/assign-driver'));
    expect(captured!.headers['Authorization'], 'Bearer test-token');

    final body = jsonDecode(captured!.body) as Map<String, dynamic>;
    expect(body['driver_id'], 7);

    expect(result.message, 'Driver assigned successfully.');
    expect(result.busId, '1');
    expect(result.driverId, '7');
    expect(result.assigned, isTrue);
    expect(result.bus?.registrationNumber, 'AP16AB1234');
    expect(result.driver?.name, 'Ramesh Kumar');
    expect(result.driver?.status, 'Assigned');
  });

  test('assignDriver surfaces backend conflict message', () async {
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'success': false,
          'message': 'Only available drivers can be assigned.',
          'errors': null,
          'data': null,
        }),
        409,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = AdminManagementService(
      apiService: ApiService(client: client),
      authStorage: _FakeStorage(),
    );

    await expectLater(
      service.assignDriver(busId: '1', driverId: '7'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'statusCode', 409)
            .having(
              (error) => error.message,
              'message',
              'Only available drivers can be assigned.',
            ),
      ),
    );
  });
}
