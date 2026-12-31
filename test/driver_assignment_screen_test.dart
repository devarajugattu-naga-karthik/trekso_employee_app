import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/models/bus.dart';
import 'package:trekso_employee_app/models/driver.dart';
import 'package:trekso_employee_app/models/driver_assignment.dart';
import 'package:trekso_employee_app/screens/admin/driver_assignment_screen.dart';
import 'package:trekso_employee_app/services/admin_management_service.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';

class _FakeStorage extends AuthStorageService {
  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<void> clearToken() async {}
}

class _FakeAssignmentService extends AdminManagementService {
  _FakeAssignmentService({
    required List<Bus> buses,
    required List<Driver> drivers,
  })  : buses = List<Bus>.from(buses),
        drivers = List<Driver>.from(drivers),
        super(
          apiService: ApiService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
          authStorage: _FakeStorage(),
        );

  List<Bus> buses;
  List<Driver> drivers;

  int fetchBusesCount = 0;
  int fetchDriversCount = 0;
  int assignCount = 0;
  final List<String?> busStatusRequests = [];
  final List<String?> driverStatusRequests = [];
  Map<String, String>? lastAssign;

  ApiException? fetchError;
  ApiException? assignError;

  @override
  Future<List<Bus>> fetchBuses({String? status}) async {
    fetchBusesCount++;
    busStatusRequests.add(status);
    if (fetchError != null) throw fetchError!;
    if (status == null || status.trim().isEmpty) {
      return List<Bus>.from(buses);
    }
    return buses
        .where(
          (bus) => bus.status.toLowerCase() == status.trim().toLowerCase(),
        )
        .toList();
  }

  @override
  Future<List<Driver>> fetchDrivers({String? status}) async {
    fetchDriversCount++;
    driverStatusRequests.add(status);
    if (fetchError != null) throw fetchError!;
    if (status == null || status.trim().isEmpty) {
      return List<Driver>.from(drivers);
    }
    return drivers
        .where(
          (driver) =>
              driver.status.toLowerCase() == status.trim().toLowerCase(),
        )
        .toList();
  }

  @override
  Future<DriverAssignmentResult> assignDriver({
    required String busId,
    required String driverId,
  }) async {
    assignCount++;
    lastAssign = {'busId': busId, 'driverId': driverId};
    if (assignError != null) throw assignError!;

    final busIndex = buses.indexWhere((bus) => bus.id == busId);
    final driverIndex = drivers.indexWhere((driver) => driver.id == driverId);
    if (busIndex == -1) {
      throw const ApiException('Bus not found.', statusCode: 404);
    }
    if (driverIndex == -1) {
      throw const ApiException('Driver not found.', statusCode: 404);
    }

    final oldDriver = buses[busIndex].driver;
    if (oldDriver != null) {
      final oldIndex =
          drivers.indexWhere((driver) => driver.id == oldDriver.id);
      if (oldIndex != -1) {
        drivers[oldIndex] = drivers[oldIndex].copyWith(
          status: DriverStatus.available,
          clearAssignedBus: true,
        );
      }
    }

    final selectedDriver = drivers[driverIndex];
    final updatedDriver = selectedDriver.copyWith(
      status: DriverStatus.assigned,
      assignedBusId: buses[busIndex].id,
      assignedBusNumber: buses[busIndex].registrationNumber,
    );
    drivers[driverIndex] = updatedDriver;

    final updatedBus = buses[busIndex].copyWith(
      driverId: updatedDriver.id,
      driver: updatedDriver,
    );
    buses[busIndex] = updatedBus;

    return DriverAssignmentResult(
      message: 'Driver assigned successfully.',
      busId: busId,
      driverId: driverId,
      assigned: true,
      bus: updatedBus,
      driver: updatedDriver,
    );
  }

  @override
  void dispose() {}
}

const _availableDriver = Driver(
  id: '7',
  driverCode: 'DRV007',
  name: 'Ramesh Kumar',
  phone: '9876543210',
  email: 'ramesh@example.com',
  licenseNumber: 'LIC-007',
  licenseExpiry: '2028-12-31',
  experienceYears: 4,
  status: DriverStatus.available,
);

const _secondAvailableDriver = Driver(
  id: '8',
  driverCode: 'DRV008',
  name: 'Suresh Babu',
  phone: '9000000007',
  email: 'suresh@example.com',
  status: DriverStatus.available,
);

const _existingDriver = Driver(
  id: '9',
  driverCode: 'DRV009',
  name: 'Existing Driver',
  phone: '9000000008',
  email: 'existing@example.com',
  status: DriverStatus.assigned,
  assignedBusId: '2',
  assignedBusNumber: 'KL07CD5678',
);

const _inactiveDriver = Driver(
  id: '10',
  driverCode: 'DRV010',
  name: 'Inactive Driver',
  phone: '9000000009',
  email: 'inactive@example.com',
  status: DriverStatus.inactive,
);

const _activeBusOne = Bus(
  id: '1',
  registrationNumber: 'AP16AB1234',
  capacity: 40,
  status: BusStatus.active,
  busName: 'City Express',
);

const _activeBusTwo = Bus(
  id: '2',
  registrationNumber: 'KL07CD5678',
  capacity: 32,
  status: BusStatus.active,
  busName: 'Hill Rider',
  driverId: '9',
  driver: _existingDriver,
);

const _inactiveBus = Bus(
  id: '3',
  registrationNumber: 'TN99ZZ0000',
  capacity: 20,
  status: BusStatus.inactive,
  busName: 'Retired Bus',
);

_FakeAssignmentService _defaultService() => _FakeAssignmentService(
      buses: const [_activeBusOne, _activeBusTwo, _inactiveBus],
      drivers: const [
        _availableDriver,
        _secondAvailableDriver,
        _existingDriver,
        _inactiveDriver,
      ],
    );

void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2600);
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

Future<void> _selectBus(WidgetTester tester, String label) async {
  await _tapVisible(
    tester,
    find.byType(DropdownButtonFormField<String>).at(0),
  );
  await tester.pumpAndSettle();
  await _tapVisible(tester, find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _selectDriver(WidgetTester tester, String label) async {
  await _tapVisible(
    tester,
    find.byType(DropdownButtonFormField<String>).at(1),
  );
  await tester.pumpAndSettle();
  await _tapVisible(tester, find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'loads active buses and available drivers and enables assignment after selection',
      (tester) async {
    _useTallSurface(tester);
    final service = _defaultService();

    await tester.pumpWidget(
      _app(DriverAssignmentScreen(service: service)),
    );
    await tester.pumpAndSettle();

    expect(service.busStatusRequests, ['active']);
    expect(service.driverStatusRequests, ['available']);
    expect(find.text('Driver Assignment'), findsOneWidget);
    expect(find.text('BUS AND DRIVER ASSIGNMENT'), findsOneWidget);
    expect(find.text('Select a bus'), findsOneWidget);
    expect(find.text('Select a driver'), findsOneWidget);
    expect(
      find.text('Select a bus to view its current assignment.'),
      findsOneWidget,
    );

    final assignButton = find.byKey(const Key('assign-driver-button'));
    expect(tester.widget<FilledButton>(assignButton).onPressed, isNull);

    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(0),
    );
    await tester.pumpAndSettle();
    expect(find.text('AP16AB1234 - City Express'), findsWidgets);
    expect(find.text('KL07CD5678 - Hill Rider'), findsOneWidget);
    expect(find.text('TN99ZZ0000 - Retired Bus'), findsNothing);
    await _tapVisible(tester, find.text('AP16AB1234 - City Express').last);
    await tester.pumpAndSettle();

    expect(find.text('40 Seats'), findsOneWidget);
    expect(
      find.text('No driver is currently assigned to AP16AB1234.'),
      findsOneWidget,
    );

    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ramesh Kumar - DRV007'), findsWidgets);
    expect(find.text('Suresh Babu - DRV008'), findsOneWidget);
    expect(find.text('Existing Driver - DRV009'), findsNothing);
    expect(find.text('Inactive Driver - DRV010'), findsNothing);
    await _tapVisible(tester, find.text('Ramesh Kumar - DRV007').last);
    await tester.pumpAndSettle();

    expect(find.text('Available'), findsOneWidget);
    expect(tester.widget<FilledButton>(assignButton).onPressed, isNotNull);
  });

  testWidgets(
      'assigns driver, displays API response and refreshes buses and drivers',
      (tester) async {
    _useTallSurface(tester);
    final service = _defaultService();

    await tester.pumpWidget(
      _app(DriverAssignmentScreen(service: service)),
    );
    await tester.pumpAndSettle();

    await _selectBus(tester, 'AP16AB1234 - City Express');
    await _selectDriver(tester, 'Ramesh Kumar - DRV007');

    await _tapVisible(
      tester,
      find.byKey(const Key('assign-driver-button')),
    );
    await tester.pumpAndSettle();

    expect(service.assignCount, 1);
    expect(service.lastAssign?['busId'], '1');
    expect(service.lastAssign?['driverId'], '7');
    expect(service.fetchBusesCount, 2);
    expect(service.fetchDriversCount, 2);
    expect(service.busStatusRequests, ['active', 'active']);
    expect(service.driverStatusRequests, ['available', 'available']);

    expect(find.byKey(const Key('assignment-success-banner')), findsOneWidget);
    expect(find.text('Driver assigned successfully.'), findsWidgets);
    expect(
      find.text('AP16AB1234 is assigned to Ramesh Kumar.'),
      findsOneWidget,
    );

    // Driver selection is reset after refresh and the driver is no longer
    // listed as available.
    expect(find.text('Select a driver'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('assign-driver-button')),
          )
          .onPressed,
      isNull,
    );

    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ramesh Kumar - DRV007'), findsNothing);
    expect(find.text('Suresh Babu - DRV008'), findsOneWidget);
  });

  testWidgets('shows existing assignment and supports changing the driver',
      (tester) async {
    _useTallSurface(tester);
    final service = _defaultService();

    await tester.pumpWidget(
      _app(DriverAssignmentScreen(service: service)),
    );
    await tester.pumpAndSettle();

    await _selectBus(tester, 'KL07CD5678 - Hill Rider');

    expect(find.text('32 Seats'), findsOneWidget);
    expect(
      find.text('KL07CD5678 is assigned to Existing Driver.'),
      findsOneWidget,
    );
    expect(find.text('Existing Driver'), findsOneWidget);
    expect(find.text('DRV009'), findsOneWidget);

    await _selectDriver(tester, 'Ramesh Kumar - DRV007');
    expect(
      find.text(
        'Assigning Ramesh Kumar will replace the current driver assignment.',
      ),
      findsOneWidget,
    );

    await _tapVisible(
      tester,
      find.byKey(const Key('assign-driver-button')),
    );
    await tester.pumpAndSettle();

    expect(service.assignCount, 1);
    expect(service.lastAssign?['busId'], '2');
    expect(service.lastAssign?['driverId'], '7');
    expect(
      find.text('KL07CD5678 is assigned to Ramesh Kumar.'),
      findsOneWidget,
    );

    // The previously assigned driver is released and returns to available.
    await _tapVisible(
      tester,
      find.byType(DropdownButtonFormField<String>).at(1),
    );
    await tester.pumpAndSettle();
    expect(find.text('Existing Driver - DRV009'), findsOneWidget);
    expect(find.text('Ramesh Kumar - DRV007'), findsNothing);
  });

  testWidgets('displays API conflict error and keeps current selection',
      (tester) async {
    _useTallSurface(tester);
    final service = _defaultService()
      ..assignError = const ApiException(
        'Only active buses can be assigned a driver.',
        statusCode: 409,
      );

    await tester.pumpWidget(
      _app(DriverAssignmentScreen(service: service)),
    );
    await tester.pumpAndSettle();

    await _selectBus(tester, 'AP16AB1234 - City Express');
    await _selectDriver(tester, 'Ramesh Kumar - DRV007');

    await _tapVisible(
      tester,
      find.byKey(const Key('assign-driver-button')),
    );
    await tester.pumpAndSettle();

    expect(service.assignCount, 1);
    expect(service.fetchBusesCount, 1);
    expect(
      find.text('Only active buses can be assigned a driver.'),
      findsOneWidget,
    );
    expect(find.text('40 Seats'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('assign-driver-button')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('shows load error and recovers on retry', (tester) async {
    _useTallSurface(tester);
    final service = _defaultService()
      ..fetchError = const ApiException('Server error', statusCode: 500);

    await tester.pumpWidget(
      _app(DriverAssignmentScreen(service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load buses and drivers.'), findsOneWidget);
    expect(find.text('Server error'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    service.fetchError = null;
    await _tapVisible(tester, find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('BUS AND DRIVER ASSIGNMENT'), findsOneWidget);
    expect(service.fetchBusesCount, 2);
    expect(service.fetchDriversCount, 2);
  });

  testWidgets('shows empty messages and disables assignment when no data',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeAssignmentService(
      buses: const [_inactiveBus],
      drivers: const [_inactiveDriver],
    );

    await tester.pumpWidget(
      _app(DriverAssignmentScreen(service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('No active buses available.'), findsOneWidget);
    expect(find.text('No available drivers found.'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('assign-driver-button')),
          )
          .onPressed,
      isNull,
    );
  });
}
