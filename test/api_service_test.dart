import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trekso_employee_app/config/api_config.dart';
import 'package:trekso_employee_app/services/api_service.dart';

void main() {
  test('ApiConfig points at the Laravel v1 API and centralizes headers', () {
    expect(ApiConfig.baseUrl, 'http://10.0.2.2:8000/api/v1');
    expect(ApiConfig.login, '${ApiConfig.baseUrl}/login');
    expect(ApiConfig.logout, '${ApiConfig.baseUrl}/logout');
    expect(ApiConfig.profile, '${ApiConfig.baseUrl}/profile');
    expect(ApiConfig.employeeDashboard, '${ApiConfig.baseUrl}/employee/dashboard');
    expect(ApiConfig.driverDashboard, '${ApiConfig.baseUrl}/driver/dashboard');
    expect(ApiConfig.adminDashboard, '${ApiConfig.baseUrl}/admin/dashboard');
    expect(ApiConfig.defaultHeaders['Accept'], 'application/json');

    final headers = ApiConfig.authHeaders('sample-token');
    expect(headers['Authorization'], 'Bearer sample-token');
    expect(headers['Accept'], 'application/json');
  });

  test('ApiService sends bearer token and Accept header to protected endpoints',
      () async {
    late http.Request captured;

    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'user': {'id': 1, 'name': 'Test', 'email': 't@example.com'},
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final api = ApiService(client: client);
    api.setAuthToken('secret-token');

    final data = await api.get(ApiConfig.profile);

    expect(captured.url.toString(), 'http://10.0.2.2:8000/api/v1/profile');
    expect(
      captured.headers['Authorization'] ?? captured.headers['authorization'],
      'Bearer secret-token',
    );
    expect(
      captured.headers['Accept'] ?? captured.headers['accept'],
      'application/json',
    );
    expect(data, isA<Map<String, dynamic>>());

    api.dispose();
  });
}
