import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/models/employee_route.dart';
import 'package:trekso_employee_app/screens/employee/employee_routes_screen.dart';
import 'package:trekso_employee_app/screens/employee_dashboard.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';
import 'package:trekso_employee_app/services/employee_service.dart';

class _FakeStorage extends AuthStorageService {
  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<void> clearToken() async {}
}

class _FakeEmployeeService extends EmployeeService {
  _FakeEmployeeService({List<EmployeeRoute>? routes})
      : routes = routes ?? const [],
        super(
          apiService: ApiService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
          authStorage: _FakeStorage(),
        );

  List<EmployeeRoute> routes;
  ApiException? fetchError;
  int fetchCount = 0;

  @override
  Future<List<EmployeeRoute>> fetchRoutes() async {
    fetchCount++;
    if (fetchError != null) throw fetchError!;
    return List<EmployeeRoute>.from(routes);
  }

  @override
  void dispose() {}
}

EmployeeRoute _route() {
  return const EmployeeRoute(
    id: '1',
    routeName: 'Vijayawada to College',
    routeCode: 'VJA001',
    startLocation: 'Vijayawada',
    endLocation: 'College',
    description: 'Daily office route',
    status: 'Active',
    stops: [
      // Intentionally unsorted to verify the screen displays sequence order.
      EmployeeRouteStop(
        id: '3',
        stopName: 'College',
        address: 'College Road',
        stopOrder: 3,
        isPickupPoint: false,
        isDropPoint: true,
      ),
      EmployeeRouteStop(
        id: '1',
        stopName: 'Vijayawada Bus Stand',
        address: 'PNBS',
        stopOrder: 1,
        isPickupPoint: true,
        isDropPoint: true,
      ),
      EmployeeRouteStop(
        id: '2',
        stopName: 'Benz Circle',
        address: 'Benz Circle Main Road',
        stopOrder: 2,
        isPickupPoint: true,
        isDropPoint: false,
      ),
    ],
  );
}

void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget home) => MaterialApp(home: home);

void main() {
  testWidgets('employee route list displays route details and stops in order',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService(routes: [_route()]);

    await tester.pumpWidget(_app(EmployeeRoutesScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Available Routes'), findsOneWidget);
    expect(find.text('Vijayawada to College'), findsOneWidget);
    expect(find.text('VJA001'), findsOneWidget);
    expect(find.text('Vijayawada'), findsOneWidget);
    expect(find.text('College'), findsNWidgets(2));
    expect(find.text('Stops (3)'), findsOneWidget);
    expect(find.text('Vijayawada Bus Stand'), findsOneWidget);
    expect(find.text('Benz Circle'), findsOneWidget);
    expect(find.text('Pickup: Yes'), findsNWidgets(2));
    expect(find.text('Pickup: No'), findsOneWidget);
    expect(find.text('Drop: Yes'), findsNWidgets(2));
    expect(find.text('Drop: No'), findsOneWidget);

    final firstY = tester.getTopLeft(find.text('Vijayawada Bus Stand')).dy;
    final secondY = tester.getTopLeft(find.text('Benz Circle')).dy;
    final thirdY = tester.getTopLeft(find.text('College').last).dy;
    expect(firstY, lessThan(secondY));
    expect(secondY, lessThan(thirdY));
  });

  testWidgets('employee route list shows retry state on load error',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService()
      ..fetchError = const ApiException('Server error', statusCode: 500);

    await tester.pumpWidget(_app(EmployeeRoutesScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Unable to load available routes.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    service.fetchError = null;
    service.routes = [_route()];
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Vijayawada to College'), findsOneWidget);
    expect(service.fetchCount, 2);
  });

  testWidgets('employee route list shows session expiry message on 401',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService()
      ..fetchError = const ApiException('Unauthenticated.', statusCode: 401);

    await tester.pumpWidget(_app(EmployeeRoutesScreen(service: service)));
    await tester.pumpAndSettle();

    expect(
      find.text('Your session has expired. Please login again.'),
      findsOneWidget,
    );
  });

  testWidgets('employee route list shows empty state when no active routes',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService(routes: const []);

    await tester.pumpWidget(_app(EmployeeRoutesScreen(service: service)));
    await tester.pumpAndSettle();

    expect(
      find.text('No active routes available right now.'),
      findsOneWidget,
    );
  });

  testWidgets('employee dashboard exposes Available Routes entry',
      (tester) async {
    _useTallSurface(tester);

    await tester.pumpWidget(_app(const EmployeeDashboard()));

    expect(find.text('Available Routes'), findsOneWidget);
    expect(find.text('View active routes and their stops'), findsOneWidget);
  });
}
