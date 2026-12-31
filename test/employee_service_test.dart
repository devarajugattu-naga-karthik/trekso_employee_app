import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trekso_employee_app/config/api_config.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';
import 'package:trekso_employee_app/services/employee_service.dart';

class _FakeStorage extends AuthStorageService {
  String? token;

  @override
  Future<void> saveToken(String value) async {
    token = value;
  }

  @override
  Future<String?> getToken() async => token;

  @override
  Future<void> clearToken() async {
    token = null;
  }
}

Map<String, dynamic> _profileData({
  String? phone = '9000000002',
  String? address = '42 MG Road, Kochi',
  String? department = 'Technology',
  String? officeLocation = 'Kochi',
}) {
  return {
    'id': 1,
    'employee_code': 'EMP001',
    'full_name': 'Ravi Kumar',
    'email': 'employee1@example.test',
    'phone': phone,
    'department': department,
    'designation': 'Developer',
    'office_location': officeLocation,
    'address': address,
    'joining_date': '2026-01-15',
  };
}

Map<String, dynamic> _envelope(dynamic data) => {
      'success': true,
      'message': 'OK',
      'errors': null,
      'data': data,
    };

http.Response _jsonResponse(dynamic body, [int status = 200]) {
  return http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
}

void main() {
  test('fetchProfile calls GET /employee/profile with bearer token', () async {
    final storage = _FakeStorage()..token = 'emp-token';
    late http.Request captured;

    final service = EmployeeService(
      apiService: ApiService(client: MockClient((request) async {
        captured = request;
        return _jsonResponse(_envelope(_profileData()));
      })),
      authStorage: storage,
    );

    final profile = await service.fetchProfile();

    expect(captured.method, 'GET');
    expect(
      captured.url.toString(),
      'http://10.0.2.2:8000/api/v1/employee/profile',
    );
    expect(
      captured.headers['Authorization'] ?? captured.headers['authorization'],
      'Bearer emp-token',
    );
    expect(profile.employeeCode, 'EMP001');
    expect(profile.fullName, 'Ravi Kumar');
    expect(profile.email, 'employee1@example.test');
    expect(profile.phone, '9000000002');
    expect(profile.address, '42 MG Road, Kochi');
    expect(profile.department, 'Technology');
    expect(profile.designation, 'Developer');
    expect(profile.initials, 'RK');
  });

  test('fetchProfile throws 401 error when no token is stored', () async {
    final storage = _FakeStorage();
    final service = EmployeeService(
      apiService: ApiService(client: MockClient((_) async {
        fail('No HTTP request expected without a token');
      })),
      authStorage: storage,
    );

    await expectLater(
      service.fetchProfile,
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );
  });

  test('updateProfile PUTs only permitted fields', () async {
    final storage = _FakeStorage()..token = 'emp-token';
    late http.Request captured;

    final service = EmployeeService(
      apiService: ApiService(client: MockClient((request) async {
        captured = request;
        return _jsonResponse(_envelope(_profileData(
          phone: '9111111111',
          address: 'New Address',
          department: 'Operations',
        )));
      })),
      authStorage: storage,
    );

    final updated = await service.updateProfile(
      phone: '9111111111',
      address: 'New Address',
      department: 'Operations',
    );

    expect(captured.method, 'PUT');
    expect(
      captured.url.toString(),
      'http://10.0.2.2:8000/api/v1/employee/profile',
    );
    expect(jsonDecode(captured.body), {
      'phone': '9111111111',
      'address': 'New Address',
      'department': 'Operations',
    });
    expect(updated.phone, '9111111111');
    expect(updated.address, 'New Address');
    expect(updated.employeeCode, 'EMP001');
  });

  test('updateProfile sends null when clearing nullable fields', () async {
    final storage = _FakeStorage()..token = 'emp-token';
    late http.Request captured;

    final service = EmployeeService(
      apiService: ApiService(client: MockClient((request) async {
        captured = request;
        return _jsonResponse(_envelope(_profileData(
          address: null,
          department: null,
        )));
      })),
      authStorage: storage,
    );

    await service.updateProfile(address: '   ', department: '');

    expect(jsonDecode(captured.body), {
      'address': null,
      'department': null,
    });
  });

  test('updateProfile surfaces 422 field validation message', () async {
    final storage = _FakeStorage()..token = 'emp-token';

    final service = EmployeeService(
      apiService: ApiService(client: MockClient((_) async {
        return _jsonResponse({
          'success': false,
          'message': 'Validation failed.',
          'errors': {
            'phone': ['The phone field must not be greater than 15 characters.'],
          },
          'data': null,
        }, 422);
      })),
      authStorage: storage,
    );

    await expectLater(
      service.updateProfile(phone: '1234567890123456'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 422)
            .having(
              (e) => e.detailedMessage,
              'detailedMessage',
              'The phone field must not be greater than 15 characters.',
            ),
      ),
    );
  });

  test('fetchProfile converts network failures into ApiException', () async {
    final storage = _FakeStorage()..token = 'emp-token';
    final service = EmployeeService(
      apiService: ApiService(client: MockClient((_) async {
        throw http.ClientException('Connection refused');
      })),
      authStorage: storage,
    );

    await expectLater(
      service.fetchProfile,
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Unable to reach the server. Please check your internet connection.',
        ),
      ),
    );
  });

  test('fetchProfile rejects invalid JSON responses safely', () async {
    final storage = _FakeStorage()..token = 'emp-token';
    final service = EmployeeService(
      apiService: ApiService(client: MockClient((_) async {
        return http.Response(
          'not-valid-json',
          200,
          headers: {'content-type': 'application/json'},
        );
      })),
      authStorage: storage,
    );

    await expectLater(
      service.fetchProfile,
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Unexpected response from the server.',
        ),
      ),
    );
  });

  test('fetchProfile rejects a successful response without data', () async {
    final storage = _FakeStorage()..token = 'emp-token';
    final service = EmployeeService(
      apiService: ApiService(client: MockClient((_) async {
        return _jsonResponse({
          'success': true,
          'message': 'Employee profile retrieved successfully.',
          'errors': null,
          'data': null,
        });
      })),
      authStorage: storage,
    );

    await expectLater(
      service.fetchProfile,
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Unexpected response from the server.',
        ),
      ),
    );
  });

  test('401 clears the stored token so the user must login again', () async {
    final storage = _FakeStorage()..token = 'expired-token';
    final service = EmployeeService(
      apiService: ApiService(client: MockClient((_) async {
        return _jsonResponse({
          'success': false,
          'message': 'Unauthenticated.',
          'errors': null,
          'data': null,
        }, 401);
      })),
      authStorage: storage,
    );

    await expectLater(
      service.updateProfile(phone: '9111111111'),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );

    expect(storage.token, isNull);
  });

  test('fetchRoutes calls GET /employee/routes and parses ordered stops',
      () async {
    final storage = _FakeStorage()..token = 'emp-token';
    late http.Request captured;

    final service = EmployeeService(
      apiService: ApiService(client: MockClient((request) async {
        captured = request;
        return _jsonResponse(_envelope([
          {
            'id': 1,
            'route_name': 'Vijayawada to College',
            'route_code': 'VJA001',
            'start_location': 'Vijayawada',
            'starting_point': 'Vijayawada',
            'end_location': 'College',
            'destination': 'College',
            'status': 'active',
            'stops': [
              {
                'stop_name': 'Vijayawada Bus Stand',
                'stop_order': 1,
                'is_pickup_point': true,
                'is_drop_point': true,
              },
              {
                'stop_name': 'Benz Circle',
                'stop_order': 2,
                'is_pickup_point': true,
                'is_drop_point': false,
              },
            ],
          },
        ]));
      })),
      authStorage: storage,
    );

    final routes = await service.fetchRoutes();

    expect(captured.method, 'GET');
    expect(
      captured.url.toString(),
      'http://10.0.2.2:8000/api/v1/employee/routes',
    );
    expect(
      captured.headers['Authorization'] ?? captured.headers['authorization'],
      'Bearer emp-token',
    );
    expect(routes, hasLength(1));
    final route = routes.single;
    expect(route.id, '1');
    expect(route.routeName, 'Vijayawada to College');
    expect(route.routeCode, 'VJA001');
    expect(route.startLocation, 'Vijayawada');
    expect(route.endLocation, 'College');
    expect(route.isActive, isTrue);
    expect(route.stops, hasLength(2));
    expect(route.stops[0].stopName, 'Vijayawada Bus Stand');
    expect(route.stops[0].stopOrder, 1);
    expect(route.stops[0].isPickupPoint, isTrue);
    expect(route.stops[0].isDropPoint, isTrue);
    expect(route.stops[1].stopName, 'Benz Circle');
    expect(route.stops[1].stopOrder, 2);
    expect(route.stops[1].isPickupPoint, isTrue);
    expect(route.stops[1].isDropPoint, isFalse);
  });

  test('fetchRoutes clears token and throws 401 when unauthorized', () async {
    final storage = _FakeStorage()..token = 'expired-token';
    final service = EmployeeService(
      apiService: ApiService(client: MockClient((_) async {
        return _jsonResponse({
          'success': false,
          'message': 'Unauthenticated.',
          'errors': null,
          'data': null,
        }, 401);
      })),
      authStorage: storage,
    );

    await expectLater(
      service.fetchRoutes,
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );

    expect(storage.token, isNull);
  });

  test('fetchRoutes rejects malformed route list safely', () async {
    final storage = _FakeStorage()..token = 'emp-token';
    final service = EmployeeService(
      apiService: ApiService(client: MockClient((_) async {
        return _jsonResponse(_envelope({
          'unexpected': 'object',
        }));
      })),
      authStorage: storage,
    );

    await expectLater(
      service.fetchRoutes,
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Unexpected response from the server.',
        ),
      ),
    );
  });

  test('ApiConfig exposes the employee profile endpoint', () {
    expect(
      ApiConfig.employeeProfile,
      '${ApiConfig.baseUrl}/employee/profile',
    );
    expect(
      ApiConfig.employeeRoutes,
      '${ApiConfig.baseUrl}/employee/routes',
    );
  });
}
