import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/models/bus_route.dart';
import 'package:trekso_employee_app/models/route_stop.dart';
import 'package:trekso_employee_app/screens/admin/add_route_screen.dart';
import 'package:trekso_employee_app/screens/admin/edit_route_screen.dart';
import 'package:trekso_employee_app/screens/admin/route_list_screen.dart';
import 'package:trekso_employee_app/screens/admin/route_stops_screen.dart';
import 'package:trekso_employee_app/services/admin_management_service.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';

class _FakeStorage extends AuthStorageService {
  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<void> clearToken() async {}
}

class _FakeAdminService extends AdminManagementService {
  _FakeAdminService({
    List<BusRoute>? routes,
    List<RouteStop>? stops,
  })  : routes = routes ?? [],
        stops = stops ?? [],
        super(
          apiService: ApiService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
          authStorage: _FakeStorage(),
        );

  List<BusRoute> routes;
  List<RouteStop> stops;
  ApiException? fetchError;
  ApiException? createError;
  ApiException? statusError;

  Map<String, dynamic>? lastCreate;
  String? lastUpdateId;
  Map<String, dynamic>? lastUpdate;
  String? lastStatusId;
  String? lastStatus;
  String? lastRouteStopsId;
  Map<String, dynamic>? lastAddStop;
  String? lastUpdateStopRouteId;
  String? lastUpdateStopId;
  Map<String, dynamic>? lastUpdateStop;
  String? lastRemovedStopId;

  @override
  Future<List<BusRoute>> fetchRoutes({String? status}) async {
    if (fetchError != null) throw fetchError!;
    return List<BusRoute>.from(routes);
  }

  @override
  Future<BusRoute> createRoute({
    required String routeName,
    required String routeCode,
    required String startLocation,
    required String endLocation,
    required String status,
    String? description,
    int? estimatedDuration,
  }) async {
    lastCreate = {
      'routeName': routeName,
      'routeCode': routeCode,
      'startLocation': startLocation,
      'endLocation': endLocation,
      'status': status,
      'description': description,
      'estimatedDuration': estimatedDuration,
    };
    if (createError != null) throw createError!;
    final created = BusRoute(
      id: '${routes.length + 1}',
      routeName: routeName.trim(),
      routeCode: routeCode.trim(),
      startLocation: startLocation.trim(),
      endLocation: endLocation.trim(),
      status: status,
      description: description?.trim(),
      estimatedDuration: estimatedDuration,
    );
    routes = [...routes, created];
    return created;
  }

  @override
  Future<BusRoute> updateRoute(
    String id, {
    String? routeName,
    String? routeCode,
    String? startLocation,
    String? endLocation,
    String? status,
    String? description,
    int? estimatedDuration,
    bool clearDescription = false,
    bool clearEstimatedDuration = false,
  }) async {
    lastUpdateId = id;
    lastUpdate = {
      'routeName': routeName,
      'routeCode': routeCode,
      'startLocation': startLocation,
      'endLocation': endLocation,
      'status': status,
      'description': description,
      'estimatedDuration': estimatedDuration,
      'clearDescription': clearDescription,
      'clearEstimatedDuration': clearEstimatedDuration,
    };
    if (createError != null) throw createError!;
    final index = routes.indexWhere((route) => route.id == id);
    if (index == -1) {
      throw const ApiException('Route not found.', statusCode: 404);
    }
    final updated = routes[index].copyWith(
      routeName: routeName?.trim(),
      routeCode: routeCode?.trim(),
      startLocation: startLocation?.trim(),
      endLocation: endLocation?.trim(),
      status: status,
      description: clearDescription ? null : description?.trim(),
      clearDescription: clearDescription,
      estimatedDuration: clearEstimatedDuration ? null : estimatedDuration,
      clearEstimatedDuration: clearEstimatedDuration,
    );
    routes = [...routes]..[index] = updated;
    return updated;
  }

  @override
  Future<BusRoute> updateRouteStatus(String id, String status) async {
    lastStatusId = id;
    lastStatus = status;
    if (statusError != null) throw statusError!;
    final index = routes.indexWhere((route) => route.id == id);
    if (index == -1) {
      throw const ApiException('Route not found.', statusCode: 404);
    }
    final updated = routes[index].copyWith(status: status);
    routes = [...routes]..[index] = updated;
    return updated;
  }

  @override
  Future<List<RouteStop>> fetchRouteStops(String routeId) async {
    lastRouteStopsId = routeId;
    if (fetchError != null) throw fetchError!;
    return List<RouteStop>.from(stops);
  }

  @override
  Future<RouteStop> addRouteStop(
    String routeId, {
    String? stopId,
    String? stopName,
    String? address,
    required int stopOrder,
    bool pickupAvailable = true,
    bool dropAvailable = true,
    double? latitude,
    double? longitude,
    String? arrivalTime,
    String? status,
  }) async {
    lastAddStop = {
      'routeId': routeId,
      'stopName': stopName,
      'address': address,
      'stopOrder': stopOrder,
      'pickupAvailable': pickupAvailable,
      'dropAvailable': dropAvailable,
    };
    if (createError != null) throw createError!;
    final created = RouteStop(
      id: '${stops.length + 10}',
      routeStopId: '${stops.length + 10}',
      routeId: routeId,
      stopId: '${stops.length + 10}',
      stopName: stopName?.trim() ?? '',
      address: address?.trim(),
      stopOrder: stopOrder,
      pickupAvailable: pickupAvailable,
      dropAvailable: dropAvailable,
    );
    stops = [...stops, created]
      ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));
    return created;
  }

  @override
  Future<RouteStop> updateRouteStop(
    String routeId,
    String stopId, {
    String? stopName,
    String? address,
    int? stopOrder,
    bool? pickupAvailable,
    bool? dropAvailable,
    double? latitude,
    double? longitude,
    String? arrivalTime,
    String? status,
    bool clearAddress = false,
  }) async {
    lastUpdateStopRouteId = routeId;
    lastUpdateStopId = stopId;
    lastUpdateStop = {
      'stopName': stopName,
      'address': address,
      'stopOrder': stopOrder,
      'pickupAvailable': pickupAvailable,
      'dropAvailable': dropAvailable,
      'clearAddress': clearAddress,
    };
    if (createError != null) throw createError!;
    final index = stops.indexWhere((stop) => stop.stopId == stopId);
    if (index == -1) {
      throw const ApiException('Stop not found on this route.', statusCode: 404);
    }
    final updated = stops[index].copyWith(
      stopName: stopName?.trim(),
      address: clearAddress ? null : address?.trim(),
      clearAddress: clearAddress,
      stopOrder: stopOrder,
      pickupAvailable: pickupAvailable,
      dropAvailable: dropAvailable,
    );
    stops = [...stops]..[index] = updated;
    stops.sort((a, b) => a.stopOrder.compareTo(b.stopOrder));
    return updated;
  }

  @override
  Future<void> removeRouteStop(String routeId, String stopId) async {
    lastRemovedStopId = stopId;
    if (createError != null) throw createError!;
    stops = stops.where((stop) => stop.stopId != stopId).toList();
  }

  @override
  void dispose() {}
}

const _activeRoute = BusRoute(
  id: '1',
  routeName: 'Vijayawada - Guntur',
  routeCode: 'RTE001',
  startLocation: 'Vijayawada',
  endLocation: 'Guntur',
  status: RouteStatus.active,
  description: 'Daily office route',
  estimatedDuration: 90,
);

const _inactiveRoute = BusRoute(
  id: '2',
  routeName: 'Vijayawada - Tenali',
  routeCode: 'RTE002',
  startLocation: 'Vijayawada',
  endLocation: 'Tenali',
  status: RouteStatus.inactive,
);

const _stops = [
  RouteStop(
    id: '1',
    routeStopId: '1',
    routeId: '1',
    stopId: '1',
    stopName: 'Vijayawada Bus Stand',
    address: 'Pandit Nehru Bus Station',
    stopOrder: 1,
    pickupAvailable: true,
    dropAvailable: true,
  ),
  RouteStop(
    id: '2',
    routeStopId: '2',
    routeId: '1',
    stopId: '2',
    stopName: 'College',
    address: 'College Road',
    stopOrder: 2,
    pickupAvailable: false,
    dropAvailable: true,
  ),
];

void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Widget _app(Widget home) => MaterialApp(home: home);

void main() {
  testWidgets('route list displays name, code, locations, status and actions',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(
      routes: const [_activeRoute, _inactiveRoute],
    );

    await tester.pumpWidget(_app(RouteListScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Route Management'), findsOneWidget);
    expect(find.text('Add Route'), findsOneWidget);
    expect(find.text('Vijayawada - Guntur'), findsOneWidget);
    expect(find.text('RTE001'), findsOneWidget);
    expect(find.text('Vijayawada'), findsNWidgets(2));
    expect(find.text('Guntur'), findsOneWidget);
    expect(find.text('Vijayawada - Tenali'), findsOneWidget);
    expect(find.text('RTE002'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('Manage Stops'), findsNWidgets(2));
    expect(find.text('Edit'), findsNWidgets(2));
    expect(find.text('Deactivate'), findsOneWidget);
    expect(find.text('Activate'), findsOneWidget);
  });

  testWidgets('route list toggles route status', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(routes: const [_activeRoute]);

    await tester.pumpWidget(_app(RouteListScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Deactivate'));
    await tester.pumpAndSettle();

    expect(service.lastStatusId, '1');
    expect(service.lastStatus, RouteStatus.inactive);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('Activate'), findsOneWidget);
  });

  testWidgets('route list shows retry state on load error', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService()
      ..fetchError = const ApiException('Server error', statusCode: 500);

    await tester.pumpWidget(_app(RouteListScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Unable to load routes.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    service.fetchError = null;
    service.routes = const [_activeRoute];
    await _tapVisible(tester, find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('RTE001'), findsOneWidget);
  });

  testWidgets('add route validates required fields and endpoint mismatch',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService();

    await tester.pumpWidget(_app(AddRouteScreen(service: service)));

    await _tapVisible(tester, find.text('Save Route'));
    expect(find.text('Route name is required'), findsOneWidget);
    expect(find.text('Route code is required'), findsOneWidget);
    expect(find.text('Starting point is required'), findsOneWidget);
    expect(find.text('Destination is required'), findsOneWidget);
    expect(service.lastCreate, isNull);

    await tester.enterText(find.byType(TextFormField).at(0), 'Same Route');
    await tester.enterText(find.byType(TextFormField).at(1), 'RTE050');
    await tester.enterText(find.byType(TextFormField).at(2), 'Vijayawada');
    await tester.enterText(find.byType(TextFormField).at(3), 'vijayawada');
    await _tapVisible(tester, find.text('Save Route'));

    expect(
      find.text('Destination must be different from the starting point'),
      findsOneWidget,
    );
    expect(service.lastCreate, isNull);
  });

  testWidgets('add route submits valid data and returns created route',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService();
    BusRoute? created;

    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  created = await Navigator.push<BusRoute>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddRouteScreen(service: service),
                    ),
                  );
                },
                child: const Text('Open Add'),
              ),
            ),
          ),
        ),
      ),
    );

    await _tapVisible(tester, find.text('Open Add'));
    await tester.pumpAndSettle();

    expect(find.text('Add Route'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Vijayawada - Tenali',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'RTE003');
    await tester.enterText(find.byType(TextFormField).at(2), 'Vijayawada');
    await tester.enterText(find.byType(TextFormField).at(3), 'Tenali');
    await tester.enterText(
      find.byType(TextFormField).at(4),
      'Office route description',
    );
    await tester.enterText(find.byType(TextFormField).at(5), '75');
    await _tapVisible(tester, find.text('Save Route'));
    await tester.pumpAndSettle();

    expect(service.lastCreate?['routeName'], 'Vijayawada - Tenali');
    expect(service.lastCreate?['routeCode'], 'RTE003');
    expect(service.lastCreate?['startLocation'], 'Vijayawada');
    expect(service.lastCreate?['endLocation'], 'Tenali');
    expect(service.lastCreate?['status'], RouteStatus.active);
    expect(service.lastCreate?['description'], 'Office route description');
    expect(service.lastCreate?['estimatedDuration'], 75);
    expect(created?.routeCode, 'RTE003');
    expect(find.text('Open Add'), findsOneWidget);
  });

  testWidgets('add route shows server validation error message', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService()
      ..createError = const ApiException(
        'Validation failed.',
        statusCode: 422,
        fieldErrors: {
          'route_code': ['The route code has already been taken.'],
        },
      );

    await tester.pumpWidget(_app(AddRouteScreen(service: service)));

    await tester.enterText(find.byType(TextFormField).at(0), 'Duplicate');
    await tester.enterText(find.byType(TextFormField).at(1), 'RTE001');
    await tester.enterText(find.byType(TextFormField).at(2), 'Vijayawada');
    await tester.enterText(find.byType(TextFormField).at(3), 'Guntur');
    await _tapVisible(tester, find.text('Save Route'));
    await tester.pumpAndSettle();

    expect(
      find.text('The route code has already been taken.'),
      findsOneWidget,
    );
  });

  testWidgets('edit route pre-fills details and saves changes', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(routes: const [_activeRoute]);
    BusRoute? updated;

    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  updated = await Navigator.push<BusRoute>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditRouteScreen(
                        route: _activeRoute,
                        service: service,
                      ),
                    ),
                  );
                },
                child: const Text('Open Edit'),
              ),
            ),
          ),
        ),
      ),
    );

    await _tapVisible(tester, find.text('Open Edit'));
    await tester.pumpAndSettle();

    final nameField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    final codeField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(1));
    expect(nameField.controller?.text, 'Vijayawada - Guntur');
    expect(codeField.controller?.text, 'RTE001');
    expect(find.text('Active'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Vijayawada - Guntur Express',
    );
    await _tapVisible(tester, find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Inactive').last);
    await _tapVisible(tester, find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(service.lastUpdateId, '1');
    expect(service.lastUpdate?['routeName'], 'Vijayawada - Guntur Express');
    expect(service.lastUpdate?['routeCode'], 'RTE001');
    expect(service.lastUpdate?['status'], RouteStatus.inactive);
    expect(updated?.routeName, 'Vijayawada - Guntur Express');
    expect(updated?.status, RouteStatus.inactive);
  });

  testWidgets('route stops screen shows ordered stops and availability',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(stops: _stops);

    await tester.pumpWidget(
      _app(RouteStopsScreen(route: _activeRoute, service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Manage Stops'), findsOneWidget);
    expect(find.text('Vijayawada - Guntur'), findsOneWidget);
    expect(service.lastRouteStopsId, '1');
    expect(find.text('Vijayawada Bus Stand'), findsOneWidget);
    expect(find.text('College'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Pickup: Yes'), findsOneWidget);
    expect(find.text('Pickup: No'), findsOneWidget);
    expect(find.text('Drop: Yes'), findsNWidgets(2));
    expect(find.text('Add Stop'), findsOneWidget);
  });

  testWidgets('route stops screen adds a stop via dialog', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(stops: _stops);

    await tester.pumpWidget(
      _app(RouteStopsScreen(route: _activeRoute, service: service)),
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Add Stop'));
    await tester.pumpAndSettle();

    expect(find.text('Add Stop'), findsNWidgets(3));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Benz Circle');
    await tester.enterText(fields.at(1), 'Benz Circle Main Road');
    await tester.enterText(fields.at(2), '3');
    await _tapVisible(tester, find.text('Add Stop').last);
    await tester.pumpAndSettle();

    expect(service.lastAddStop?['stopName'], 'Benz Circle');
    expect(service.lastAddStop?['address'], 'Benz Circle Main Road');
    expect(service.lastAddStop?['stopOrder'], 3);
    expect(service.lastAddStop?['pickupAvailable'], true);
    expect(service.lastAddStop?['dropAvailable'], true);
    expect(find.text('Benz Circle'), findsOneWidget);
  });

  testWidgets('route stops screen edits and removes a stop', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(stops: _stops);

    await tester.pumpWidget(
      _app(RouteStopsScreen(route: _activeRoute, service: service)),
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Edit').at(1));
    await tester.pumpAndSettle();

    expect(find.text('Edit Stop'), findsOneWidget);
    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.at(0)).controller?.text,
      'College',
    );
    await tester.enterText(fields.at(2), '3');
    await _tapVisible(tester, find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(service.lastUpdateStopId, '2');
    expect(service.lastUpdateStop?['stopOrder'], 3);

    await _tapVisible(tester, find.text('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('Remove Stop?'), findsOneWidget);
    await _tapVisible(tester, find.text('Remove').last);
    await tester.pumpAndSettle();

    expect(service.lastRemovedStopId, isNotNull);
    expect(find.text('Vijayawada Bus Stand'), findsNothing);
  });
}
