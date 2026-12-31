import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trekso_employee_app/models/bus_route.dart';
import 'package:trekso_employee_app/services/admin_management_service.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';

class _FakeStorage extends AuthStorageService {
  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<void> clearToken() async {}
}

Map<String, dynamic> _routePayload({String status = 'Active'}) => {
      'id': 1,
      'route_name': 'Vijayawada - Guntur',
      'route_code': 'RTE001',
      'start_location': 'Vijayawada',
      'starting_point': 'Vijayawada',
      'end_location': 'Guntur',
      'destination': 'Guntur',
      'description': 'Daily route',
      'estimated_duration': 90,
      'status': status,
    };

Map<String, dynamic> _stopPayload({int order = 1}) => {
      'id': 5,
      'route_stop_id': 9,
      'route_id': 1,
      'stop_id': 5,
      'stop_name': 'Benz Circle',
      'address': 'Benz Circle Main Road',
      'location': 'Benz Circle Main Road',
      'stop_order': order,
      'sequence': order,
      'pickup_available': true,
      'drop_available': false,
      'arrival_time': null,
      'status': 'Active',
    };

void main() {
  test('createRoute posts payload and parses route', () async {
    http.Request? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Route created successfully.',
          'errors': null,
          'data': _routePayload(),
        }),
        201,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = AdminManagementService(
      apiService: ApiService(client: client),
      authStorage: _FakeStorage(),
    );

    final route = await service.createRoute(
      routeName: 'Vijayawada - Guntur',
      routeCode: 'RTE001',
      startLocation: 'Vijayawada',
      endLocation: 'Guntur',
      status: RouteStatus.active,
      description: 'Daily route',
      estimatedDuration: 90,
    );

    expect(captured, isNotNull);
    expect(captured!.method, 'POST');
    expect(captured!.url.path, endsWith('/api/v1/admin/routes'));
    expect(captured!.headers['Authorization'], 'Bearer test-token');

    final body = jsonDecode(captured!.body) as Map<String, dynamic>;
    expect(body['route_name'], 'Vijayawada - Guntur');
    expect(body['route_code'], 'RTE001');
    expect(body['start_location'], 'Vijayawada');
    expect(body['end_location'], 'Guntur');
    expect(body['status'], 'active');
    expect(body['description'], 'Daily route');
    expect(body['estimated_duration'], 90);

    expect(route.id, '1');
    expect(route.routeName, 'Vijayawada - Guntur');
    expect(route.startLocation, 'Vijayawada');
    expect(route.endLocation, 'Guntur');
    expect(route.estimatedDuration, 90);
    expect(route.status, RouteStatus.active);
  });

  test('updateRouteStatus sends PATCH and omits blank optional route fields',
      () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'Route updated successfully.',
          'errors': null,
          'data': _routePayload(status: 'Inactive'),
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = AdminManagementService(
      apiService: ApiService(client: client),
      authStorage: _FakeStorage(),
    );

    await service.createRoute(
      routeName: 'Vijayawada - Guntur',
      routeCode: 'RTE001',
      startLocation: 'Vijayawada',
      endLocation: 'Guntur',
      status: RouteStatus.active,
      description: '',
      estimatedDuration: null,
    );
    final createBody =
        jsonDecode(requests.first.body) as Map<String, dynamic>;
    expect(createBody.containsKey('description'), isFalse);
    expect(createBody.containsKey('estimated_duration'), isFalse);

    final updated = await service.updateRoute(
      '1',
      routeName: 'Vijayawada - Guntur Updated',
      status: RouteStatus.inactive,
    );
    expect(requests.last.method, 'PUT');
    expect(requests.last.url.path, endsWith('/api/v1/admin/routes/1'));
    final updateBody =
        jsonDecode(requests.last.body) as Map<String, dynamic>;
    expect(updateBody['route_name'], 'Vijayawada - Guntur Updated');
    expect(updateBody['status'], 'inactive');
    expect(updated.status, RouteStatus.inactive);

    final statusUpdated = await service.updateRouteStatus('1', RouteStatus.inactive);
    expect(requests.last.method, 'PATCH');
    expect(requests.last.url.path, endsWith('/api/v1/admin/routes/1/status'));
    final statusBody = jsonDecode(requests.last.body) as Map<String, dynamic>;
    expect(statusBody['status'], 'inactive');
    expect(statusUpdated.status, RouteStatus.inactive);
  });

  test('route stop endpoints use expected methods and parse availability',
      () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      final isList = request.url.path.endsWith('/routes/1/stops') &&
          request.method == 'GET';

      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'OK',
          'errors': null,
          'data': isList ? [_stopPayload()] : _stopPayload(order: 2),
        }),
        request.method == 'POST' ? 201 : 200,
        headers: {'content-type': 'application/json'},
      );
    });

    final service = AdminManagementService(
      apiService: ApiService(client: client),
      authStorage: _FakeStorage(),
    );

    final stops = await service.fetchRouteStops('1');
    expect(requests.last.method, 'GET');
    expect(requests.last.url.path, endsWith('/api/v1/admin/routes/1/stops'));
    expect(stops.single.stopName, 'Benz Circle');
    expect(stops.single.stopId, '5');
    expect(stops.single.pickupAvailable, isTrue);
    expect(stops.single.dropAvailable, isFalse);

    final added = await service.addRouteStop(
      '1',
      stopName: 'Benz Circle',
      address: 'Benz Circle Main Road',
      stopOrder: 2,
      pickupAvailable: true,
      dropAvailable: false,
    );
    expect(requests.last.method, 'POST');
    expect(requests.last.url.path, endsWith('/api/v1/admin/routes/1/stops'));
    final addBody = jsonDecode(requests.last.body) as Map<String, dynamic>;
    expect(addBody['stop_name'], 'Benz Circle');
    expect(addBody['address'], 'Benz Circle Main Road');
    expect(addBody['stop_order'], 2);
    expect(addBody['pickup_available'], true);
    expect(addBody['drop_available'], false);
    expect(added.stopOrder, 2);

    final updated = await service.updateRouteStop(
      '1',
      '5',
      stopOrder: 3,
      pickupAvailable: false,
    );
    expect(requests.last.method, 'PUT');
    expect(requests.last.url.path, endsWith('/api/v1/admin/routes/1/stops/5'));
    final updateBody = jsonDecode(requests.last.body) as Map<String, dynamic>;
    expect(updateBody['stop_order'], 3);
    expect(updateBody['pickup_available'], false);
    expect(updated.stopOrder, 2);

    await service.removeRouteStop('1', '5');
    expect(requests.last.method, 'DELETE');
    expect(requests.last.url.path, endsWith('/api/v1/admin/routes/1/stops/5'));
  });
}
