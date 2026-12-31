import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/models/bus_route.dart';
import 'package:trekso_employee_app/models/route_stop.dart';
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

class _FakeStopService extends AdminManagementService {
  _FakeStopService({List<RouteStop>? stops})
      : stops = List<RouteStop>.from(stops ?? const []),
        super(
          apiService: ApiService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
          authStorage: _FakeStorage(),
        );

  List<RouteStop> stops;
  ApiException? fetchError;
  ApiException? saveError;

  int fetchCount = 0;
  String? lastRouteId;
  Map<String, dynamic>? lastAddStop;
  String? lastUpdateStopId;
  Map<String, dynamic>? lastUpdateStop;
  String? lastRemovedStopId;

  RouteStop _mockUpdate(
    String stopId, {
    String? stopName,
    String? address,
    bool clearAddress = false,
    int? stopOrder,
    bool? pickupAvailable,
    bool? dropAvailable,
  }) {
    final index = stops.indexWhere((stop) => stop.stopId == stopId);
    if (index == -1) {
      throw const ApiException('Stop not found on this route.', statusCode: 404);
    }

    final current = stops[index];
    final updated = current.copyWith(
      stopName: stopName?.trim(),
      address: clearAddress ? null : address?.trim(),
      clearAddress: clearAddress,
      pickupAvailable: pickupAvailable,
      dropAvailable: dropAvailable,
    );

    if (stopOrder == null) {
      stops = [...stops]..[index] = updated;
      return updated;
    }

    final others = [...stops]..removeAt(index);
    final targetIndex = (stopOrder - 1).clamp(0, others.length).toInt();
    others.insert(targetIndex, updated);
    stops = [
      for (var i = 0; i < others.length; i++)
        others[i].copyWith(stopOrder: i + 1),
    ];
    return stops.firstWhere((stop) => stop.stopId == stopId);
  }

  @override
  Future<List<RouteStop>> fetchRouteStops(String routeId) async {
    fetchCount++;
    lastRouteId = routeId;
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
    if (saveError != null) throw saveError!;

    final maxId = stops.fold<int>(
      0,
      (max, stop) =>
          int.tryParse(stop.stopId) != null && int.parse(stop.stopId) > max
              ? int.parse(stop.stopId)
              : max,
    );
    final newId = '${maxId + 1}';
    final created = RouteStop(
      id: newId,
      routeStopId: newId,
      routeId: routeId,
      stopId: newId,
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
    lastUpdateStopId = stopId;
    lastUpdateStop = {
      'routeId': routeId,
      'stopName': stopName,
      'address': address,
      'clearAddress': clearAddress,
      'stopOrder': stopOrder,
      'pickupAvailable': pickupAvailable,
      'dropAvailable': dropAvailable,
    };
    if (saveError != null) throw saveError!;
    return _mockUpdate(
      stopId,
      stopName: stopName,
      address: address,
      clearAddress: clearAddress,
      stopOrder: stopOrder,
      pickupAvailable: pickupAvailable,
      dropAvailable: dropAvailable,
    );
  }

  @override
  Future<void> removeRouteStop(String routeId, String stopId) async {
    lastRemovedStopId = stopId;
    if (saveError != null) throw saveError!;
    final remaining = stops.where((stop) => stop.stopId != stopId).toList();
    stops = [
      for (var i = 0; i < remaining.length; i++)
        remaining[i].copyWith(stopOrder: i + 1),
    ];
  }

  @override
  void dispose() {}
}

const _route = BusRoute(
  id: '1',
  routeName: 'Vijayawada - Guntur',
  routeCode: 'RTE001',
  startLocation: 'Vijayawada',
  endLocation: 'Guntur',
  status: RouteStatus.active,
);

const _stopA = RouteStop(
  id: '1',
  routeStopId: '1',
  routeId: '1',
  stopId: '1',
  stopName: 'Vijayawada Bus Stand',
  address: 'Pandit Nehru Bus Station',
  stopOrder: 1,
  pickupAvailable: true,
  dropAvailable: false,
);

const _stopB = RouteStop(
  id: '2',
  routeStopId: '2',
  routeId: '1',
  stopId: '2',
  stopName: 'Benz Circle',
  address: 'Benz Circle Main Road',
  stopOrder: 2,
  pickupAvailable: true,
  dropAvailable: true,
);

const _stopC = RouteStop(
  id: '3',
  routeStopId: '3',
  routeId: '1',
  stopId: '3',
  stopName: 'Guntur Bus Stand',
  address: 'Guntur',
  stopOrder: 3,
  pickupAvailable: false,
  dropAvailable: true,
);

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

void _expectVerticalOrder(WidgetTester tester, List<String> names) {
  for (var i = 0; i < names.length - 1; i++) {
    final upper = tester.getTopLeft(find.text(names[i])).dy;
    final lower = tester.getTopLeft(find.text(names[i + 1])).dy;
    expect(
      upper,
      lessThan(lower),
      reason: '${names[i]} should appear above ${names[i + 1]}',
    );
  }
}

void main() {
  testWidgets('stop screen shows route name and sorts stops by sequence',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeStopService(
      stops: const [
        _stopC,
        _stopA,
        _stopB,
      ],
    );

    await tester.pumpWidget(_app(RouteStopsScreen(route: _route, service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Manage Stops'), findsOneWidget);
    expect(find.text('Vijayawada - Guntur'), findsOneWidget);
    expect(find.textContaining('RTE001'), findsOneWidget);
    expect(service.lastRouteId, '1');
    _expectVerticalOrder(
      tester,
      const ['Vijayawada Bus Stand', 'Benz Circle', 'Guntur Bus Stand'],
    );

    final upButtons = tester
        .widgetList<IconButton>(
          find.widgetWithIcon(IconButton, Icons.arrow_upward),
        )
        .toList();
    final downButtons = tester
        .widgetList<IconButton>(
          find.widgetWithIcon(IconButton, Icons.arrow_downward),
        )
        .toList();
    expect(upButtons.first.onPressed, isNull);
    expect(upButtons.last.onPressed, isNotNull);
    expect(downButtons.first.onPressed, isNotNull);
    expect(downButtons.last.onPressed, isNull);
  });

  testWidgets('stop screen moves stops up and down and renumbers sequence',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeStopService(stops: const [_stopA, _stopB, _stopC]);

    await tester.pumpWidget(_app(RouteStopsScreen(route: _route, service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.byTooltip('Move Down').first);
    await tester.pumpAndSettle();

    expect(service.lastUpdateStopId, '1');
    expect(service.lastUpdateStop?['stopOrder'], 2);
    _expectVerticalOrder(
      tester,
      const ['Benz Circle', 'Vijayawada Bus Stand', 'Guntur Bus Stand'],
    );

    await _tapVisible(tester, find.byTooltip('Move Up').last);
    await tester.pumpAndSettle();

    expect(service.lastUpdateStopId, '3');
    expect(service.lastUpdateStop?['stopOrder'], 2);
    _expectVerticalOrder(
      tester,
      const ['Benz Circle', 'Guntur Bus Stand', 'Vijayawada Bus Stand'],
    );
  });

  testWidgets('add stop validates fields, defaults next order and saves selection',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeStopService(stops: const [_stopA, _stopB, _stopC]);

    await tester.pumpWidget(_app(RouteStopsScreen(route: _route, service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Add Stop'));
    await tester.pumpAndSettle();

    expect(find.text('Add Stop'), findsNWidgets(3));
    expect(find.text('Pickup & Drop Points'), findsOneWidget);
    expect(find.text('Pickup Point'), findsOneWidget);
    expect(find.text('Drop Point'), findsOneWidget);

    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.at(2)).controller?.text,
      '4',
    );
    await tester.enterText(fields.at(2), '0');
    await _tapVisible(tester, find.text('Add Stop').last);

    expect(find.text('Stop name is required'), findsOneWidget);
    expect(find.text('Stop order must be a positive number'), findsOneWidget);
    expect(service.lastAddStop, isNull);

    await tester.enterText(fields.at(0), 'NTR Bus Station');
    await tester.enterText(fields.at(1), 'Guntur Road');
    await tester.enterText(fields.at(2), '4');
    await _tapVisible(tester, find.text('Pickup Point'));
    await _tapVisible(tester, find.text('Add Stop').last);
    await tester.pumpAndSettle();

    expect(service.lastAddStop?['stopName'], 'NTR Bus Station');
    expect(service.lastAddStop?['address'], 'Guntur Road');
    expect(service.lastAddStop?['stopOrder'], 4);
    expect(service.lastAddStop?['pickupAvailable'], false);
    expect(service.lastAddStop?['dropAvailable'], true);
    expect(find.text('NTR Bus Station'), findsOneWidget);
  });

  testWidgets('edit stop updates order and pickup/drop selection',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeStopService(stops: const [_stopA, _stopB, _stopC]);

    await tester.pumpWidget(_app(RouteStopsScreen(route: _route, service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Edit').at(1));
    await tester.pumpAndSettle();

    expect(find.text('Edit Stop'), findsOneWidget);
    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.at(0)).controller?.text,
      'Benz Circle',
    );
    expect(
      tester.widget<TextFormField>(fields.at(2)).controller?.text,
      '2',
    );

    await tester.enterText(fields.at(2), '1');
    await _tapVisible(tester, find.text('Pickup Point'));
    await _tapVisible(tester, find.text('Drop Point'));
    await _tapVisible(tester, find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(service.lastUpdateStopId, '2');
    expect(service.lastUpdateStop?['stopOrder'], 1);
    expect(service.lastUpdateStop?['pickupAvailable'], false);
    expect(service.lastUpdateStop?['dropAvailable'], false);
    _expectVerticalOrder(
      tester,
      const ['Benz Circle', 'Vijayawada Bus Stand', 'Guntur Bus Stand'],
    );
  });

  testWidgets('remove stop asks for confirmation and refreshes sequence',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeStopService(stops: const [_stopA, _stopB, _stopC]);

    await tester.pumpWidget(_app(RouteStopsScreen(route: _route, service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Remove').first);
    await tester.pumpAndSettle();

    expect(find.text('Remove Stop?'), findsOneWidget);
    await _tapVisible(tester, find.text('Remove').last);
    await tester.pumpAndSettle();

    expect(service.lastRemovedStopId, '1');
    expect(find.text('Vijayawada Bus Stand'), findsNothing);
    _expectVerticalOrder(
      tester,
      const ['Benz Circle', 'Guntur Bus Stand'],
    );
  });
}
