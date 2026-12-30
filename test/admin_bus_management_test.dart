import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/models/bus.dart';
import 'package:trekso_employee_app/models/driver.dart';
import 'package:trekso_employee_app/screens/admin/add_bus_screen.dart';
import 'package:trekso_employee_app/screens/admin/bus_list_screen.dart';
import 'package:trekso_employee_app/screens/admin/edit_bus_screen.dart';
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
  _FakeAdminService({List<Bus>? buses, List<Driver>? drivers})
      : buses = buses ?? [],
        drivers = drivers ?? [],
        super(
          apiService: ApiService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
          authStorage: _FakeStorage(),
        );

  List<Bus> buses;
  List<Driver> drivers;
  ApiException? fetchError;
  ApiException? createError;
  ApiException? updateError;
  ApiException? deleteError;

  Map<String, dynamic>? lastCreate;
  String? lastUpdateId;
  Map<String, dynamic>? lastUpdate;
  String? lastDeletedId;

  @override
  Future<List<Bus>> fetchBuses({String? status}) async {
    if (fetchError != null) throw fetchError!;
    return List<Bus>.from(buses);
  }

  @override
  Future<Bus> createBus({
    required String registrationNumber,
    required int capacity,
    required String status,
    String? busName,
    String? busType,
  }) async {
    lastCreate = {
      'registrationNumber': registrationNumber,
      'capacity': capacity,
      'status': status,
    };
    if (createError != null) throw createError!;
    final created = Bus(
      id: '${buses.length + 1}',
      registrationNumber: registrationNumber.trim(),
      capacity: capacity,
      status: status,
      busName: busName,
      busType: busType,
    );
    buses = [...buses, created];
    return created;
  }

  @override
  Future<Bus> updateBus(
    String id, {
    String? registrationNumber,
    int? capacity,
    String? status,
    String? busName,
    String? busType,
  }) async {
    lastUpdateId = id;
    lastUpdate = {
      'registrationNumber': registrationNumber,
      'capacity': capacity,
      'status': status,
    };
    if (updateError != null) throw updateError!;
    final index = buses.indexWhere((bus) => bus.id == id);
    if (index == -1) {
      throw const ApiException('Bus not found.', statusCode: 404);
    }
    final updated = buses[index].copyWith(
      registrationNumber: registrationNumber,
      capacity: capacity,
      status: status,
      busName: busName,
      busType: busType,
    );
    buses = [...buses]..[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteBus(String id) async {
    lastDeletedId = id;
    if (deleteError != null) throw deleteError!;
    buses = buses.where((bus) => bus.id != id).toList();
  }

  @override
  void dispose() {}
}

const _assignedDriver = Driver(
  id: '7',
  driverCode: 'DRV007',
  name: 'Ramesh Kumar',
  phone: '9876543210',
  email: 'ramesh@example.com',
  status: DriverStatus.assigned,
  assignedBusId: '1',
  assignedBusNumber: 'AP16AB1234',
);

const _activeBus = Bus(
  id: '1',
  registrationNumber: 'AP16AB1234',
  capacity: 40,
  status: BusStatus.active,
  busName: 'City Express',
  driverId: '7',
  driver: _assignedDriver,
);

const _maintenanceBus = Bus(
  id: '2',
  registrationNumber: 'KL07CD5678',
  capacity: 32,
  status: BusStatus.maintenance,
  busName: 'Hill Rider',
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

void main() {
  testWidgets('bus list displays registration, capacity, status and driver',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(
      buses: const [_activeBus, _maintenanceBus],
    );

    await tester.pumpWidget(_app(BusListScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Bus Management'), findsOneWidget);
    expect(find.text('AP16AB1234'), findsOneWidget);
    expect(find.text('City Express'), findsOneWidget);
    expect(find.text('40 seats'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Ramesh Kumar'), findsOneWidget);
    expect(find.text('KL07CD5678'), findsOneWidget);
    expect(find.text('32 seats'), findsOneWidget);
    expect(find.text('Maintenance'), findsOneWidget);
    expect(find.text('Not assigned'), findsOneWidget);
    expect(find.text('Edit'), findsNWidgets(2));
    expect(find.text('Delete'), findsNWidgets(2));
    expect(find.text('Deactivate'), findsNWidgets(2));
    expect(find.text('Add Bus'), findsOneWidget);
  });

  testWidgets('bus list shows retry state on load error', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService()
      ..fetchError = const ApiException('Server error', statusCode: 500);

    await tester.pumpWidget(_app(BusListScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Unable to load buses.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    service.fetchError = null;
    service.buses = const [_activeBus];
    await _tapVisible(tester, find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('AP16AB1234'), findsOneWidget);
  });

  testWidgets('bus list deactivates an active bus', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(buses: const [_activeBus]);

    await tester.pumpWidget(_app(BusListScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Deactivate'));
    await tester.pumpAndSettle();

    expect(service.lastUpdateId, '1');
    expect(service.lastUpdate?['status'], BusStatus.inactive);
    expect(find.text('Inactive'), findsOneWidget);
  });

  testWidgets('bus list deletes after confirmation', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(buses: const [_activeBus]);

    await tester.pumpWidget(_app(BusListScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Delete'));
    expect(find.text('Delete Bus?'), findsOneWidget);

    // Cancel leaves data unchanged.
    await _tapVisible(tester, find.text('Cancel').last);
    expect(service.lastDeletedId, isNull);
    expect(find.text('AP16AB1234'), findsOneWidget);

    await _tapVisible(tester, find.text('Delete'));
    await _tapVisible(tester, find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(service.lastDeletedId, '1');
    expect(find.text('No buses registered yet.'), findsOneWidget);
  });

  testWidgets('bus list shows conflict message when delete is blocked',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(buses: const [_activeBus])
      ..deleteError = const ApiException(
        'Bus cannot be deleted because it is associated with existing trips.',
        statusCode: 409,
      );

    await tester.pumpWidget(_app(BusListScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Delete'));
    await _tapVisible(tester, find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Bus cannot be deleted because it is associated with existing trips.',
      ),
      findsOneWidget,
    );
    expect(find.text('AP16AB1234'), findsOneWidget);
  });

  testWidgets('add bus validates fields and capacity before submitting',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService();

    await tester.pumpWidget(_app(AddBusScreen(service: service)));

    await _tapVisible(tester, find.text('Save Bus'));
    expect(find.text('Registration number is required'), findsOneWidget);
    expect(find.text('Capacity is required'), findsOneWidget);
    expect(service.lastCreate, isNull);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'AP16AB1234',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '150');
    await _tapVisible(tester, find.text('Save Bus'));

    expect(find.text('Capacity must be between 1 and 100'), findsOneWidget);
    expect(service.lastCreate, isNull);
  });

  testWidgets('add bus submits valid data and returns created bus',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService();
    Bus? created;

    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  created = await Navigator.push<Bus>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddBusScreen(service: service),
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

    expect(find.text('Add Bus'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'AP16AB1234');
    await tester.enterText(find.byType(TextFormField).at(1), '40');
    await _tapVisible(tester, find.text('Save Bus'));
    await tester.pumpAndSettle();

    expect(service.lastCreate?['registrationNumber'], 'AP16AB1234');
    expect(service.lastCreate?['capacity'], 40);
    expect(service.lastCreate?['status'], BusStatus.active);
    expect(created?.registrationNumber, 'AP16AB1234');
    expect(find.text('Open Add'), findsOneWidget);
  });

  testWidgets('add bus shows server validation error message', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService()
      ..createError = const ApiException(
        'Validation failed.',
        statusCode: 422,
        fieldErrors: {
          'bus_number': ['The bus number has already been taken.'],
        },
      );

    await tester.pumpWidget(_app(AddBusScreen(service: service)));

    await tester.enterText(find.byType(TextFormField).at(0), 'AP16AB1234');
    await tester.enterText(find.byType(TextFormField).at(1), '40');
    await _tapVisible(tester, find.text('Save Bus'));
    await tester.pumpAndSettle();

    expect(
      find.text('The bus number has already been taken.'),
      findsOneWidget,
    );
  });

  testWidgets('edit bus pre-fills details and saves changes', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(buses: const [_activeBus]);
    Bus? updated;

    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  updated = await Navigator.push<Bus>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditBusScreen(
                        bus: _activeBus,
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

    final registrationField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    final capacityField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(1));
    expect(registrationField.controller?.text, 'AP16AB1234');
    expect(capacityField.controller?.text, '40');
    expect(find.text('Active'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '45');
    await _tapVisible(tester, find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Inactive').last);
    await _tapVisible(tester, find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(service.lastUpdateId, '1');
    expect(service.lastUpdate?['registrationNumber'], 'AP16AB1234');
    expect(service.lastUpdate?['capacity'], 45);
    expect(service.lastUpdate?['status'], BusStatus.inactive);
    expect(updated?.capacity, 45);
    expect(updated?.status, BusStatus.inactive);
  });

  testWidgets('edit bus displays conflict error from API', (tester) async {
    _useTallSurface(tester);
    final service = _FakeAdminService(buses: const [_activeBus])
      ..updateError = const ApiException(
        'Registration number already exists.',
        statusCode: 409,
      );

    await tester.pumpWidget(
      _app(EditBusScreen(bus: _activeBus, service: service)),
    );

    await _tapVisible(tester, find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Registration number already exists.'), findsOneWidget);
  });
}
