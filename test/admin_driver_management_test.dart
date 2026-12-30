import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/models/driver.dart';
import 'package:trekso_employee_app/screens/admin/add_driver_screen.dart';
import 'package:trekso_employee_app/screens/admin/driver_list_screen.dart';
import 'package:trekso_employee_app/screens/admin/edit_driver_screen.dart';
import 'package:trekso_employee_app/services/admin_management_service.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';

class _FakeStorage extends AuthStorageService {
  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<void> clearToken() async {}
}

class _FakeDriverService extends AdminManagementService {
  _FakeDriverService({List<Driver>? drivers})
      : drivers = drivers ?? [],
        super(
          apiService: ApiService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
          authStorage: _FakeStorage(),
        );

  List<Driver> drivers;
  int fetchCount = 0;
  int nextId = 100;

  ApiException? fetchError;
  ApiException? createError;
  ApiException? updateError;

  Map<String, dynamic>? lastCreate;
  String? lastUpdateId;
  Map<String, dynamic>? lastUpdate;

  @override
  Future<List<Driver>> fetchDrivers({String? status}) async {
    fetchCount++;
    if (fetchError != null) throw fetchError!;
    return List<Driver>.from(drivers);
  }

  @override
  Future<Driver> createDriver({
    required String name,
    required String phone,
    required String email,
    required String status,
    required String licenseNumber,
    required String licenseExpiry,
    String? driverCode,
    int? experienceYears,
    String? password,
  }) async {
    lastCreate = {
      'name': name,
      'phone': phone,
      'email': email,
      'status': status,
      'licenseNumber': licenseNumber,
      'licenseExpiry': licenseExpiry,
      'driverCode': driverCode,
      'experienceYears': experienceYears,
      'password': password,
    };
    if (createError != null) throw createError!;

    final created = Driver(
      id: '${nextId++}',
      driverCode: (driverCode == null || driverCode.trim().isEmpty)
          ? 'DRV$nextId'
          : driverCode.trim(),
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      licenseNumber: licenseNumber.trim(),
      licenseExpiry: licenseExpiry.trim(),
      experienceYears: experienceYears ?? 0,
      status: status,
    );
    drivers = [...drivers, created];
    return created;
  }

  @override
  Future<Driver> updateDriver(
    String id, {
    String? name,
    String? phone,
    String? email,
    String? status,
    String? driverCode,
    String? licenseNumber,
    String? licenseExpiry,
    int? experienceYears,
  }) async {
    lastUpdateId = id;
    lastUpdate = {
      'name': name,
      'phone': phone,
      'email': email,
      'status': status,
      'driverCode': driverCode,
      'licenseNumber': licenseNumber,
      'licenseExpiry': licenseExpiry,
      'experienceYears': experienceYears,
    };
    if (updateError != null) throw updateError!;

    final index = drivers.indexWhere((driver) => driver.id == id);
    if (index == -1) {
      throw const ApiException('Driver not found.', statusCode: 404);
    }
    final existing = drivers[index];
    final updated = existing.copyWith(
      name: name?.trim(),
      phone: phone?.trim(),
      email: email?.trim(),
      status: status,
      driverCode: (driverCode == null || driverCode.trim().isEmpty)
          ? existing.driverCode
          : driverCode.trim(),
      licenseNumber: licenseNumber?.trim(),
      licenseExpiry: licenseExpiry?.trim(),
      experienceYears: experienceYears,
    );
    drivers = [...drivers]..[index] = updated;
    return updated;
  }

  @override
  void dispose() {}
}

const _availableDriver = Driver(
  id: '1',
  driverCode: 'DRV001',
  name: 'Ramesh Kumar',
  phone: '9876543210',
  email: 'ramesh@example.com',
  licenseNumber: 'AP-DRV-00000099',
  licenseExpiry: '2028-12-31',
  experienceYears: 4,
  status: DriverStatus.available,
);

const _assignedDriver = Driver(
  id: '2',
  driverCode: 'DRV002',
  name: 'Kiran Reddy',
  phone: '9000000007',
  email: 'kiran@example.com',
  licenseNumber: 'AP-DRV-00000100',
  licenseExpiry: '2029-06-30',
  experienceYears: 6,
  status: DriverStatus.assigned,
  assignedBusId: '5',
  assignedBusNumber: 'AP16AB1234',
);

const _inactiveDriver = Driver(
  id: '3',
  driverCode: 'DRV003',
  name: 'Anil Kumar',
  phone: '9000000008',
  email: 'anil@example.com',
  status: DriverStatus.inactive,
);

String _futureDate() {
  final date = DateTime.now().add(const Duration(days: 365));
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _pastDate() {
  final date = DateTime.now().subtract(const Duration(days: 1));
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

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

Future<void> _fillValidAddForm(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'Ramesh Kumar');
  await tester.enterText(find.byType(TextFormField).at(1), '9876543210');
  await tester.enterText(find.byType(TextFormField).at(2), 'ramesh@example.com');
  await tester.enterText(find.byType(TextFormField).at(3), 'AP-DRV-00000099');
  await tester.enterText(find.byType(TextFormField).at(4), _futureDate());
  await tester.enterText(find.byType(TextFormField).at(5), '4');
  await tester.enterText(find.byType(TextFormField).at(6), 'DRV500');
  await tester.enterText(find.byType(TextFormField).at(7), 'Secret@123');
}

void main() {
  testWidgets('driver list displays details, status, assigned bus and actions',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService(
      drivers: const [_availableDriver, _assignedDriver, _inactiveDriver],
    );

    await tester.pumpWidget(_app(DriverListScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Driver Management'), findsOneWidget);
    expect(find.text('Ramesh Kumar'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('ramesh@example.com'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('Assigned Bus: Not assigned'), findsNWidgets(2));
    expect(find.text('Kiran Reddy'), findsOneWidget);
    expect(find.text('Assigned'), findsOneWidget);
    expect(find.text('Assigned Bus: AP16AB1234'), findsOneWidget);
    expect(find.text('Anil Kumar'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('View'), findsNWidgets(3));
    expect(find.text('Edit'), findsNWidgets(3));
    // Inactive driver cannot be deactivated again.
    expect(find.text('Deactivate'), findsNWidgets(2));
    expect(find.text('Add Driver'), findsOneWidget);
  });

  testWidgets('driver list shows retry state on load error', (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService()
      ..fetchError = const ApiException('Server error', statusCode: 500);

    await tester.pumpWidget(_app(DriverListScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Unable to load drivers.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    service.fetchError = null;
    service.drivers = const [_availableDriver];
    await _tapVisible(tester, find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Ramesh Kumar'), findsOneWidget);
  });

  testWidgets('driver list deactivates driver and refreshes list',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService(drivers: const [_availableDriver]);

    await tester.pumpWidget(_app(DriverListScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Deactivate'));
    expect(find.text('Deactivate Driver?'), findsOneWidget);

    await _tapVisible(tester, find.text('Deactivate').last);
    await tester.pumpAndSettle();

    expect(service.lastUpdateId, '1');
    expect(service.lastUpdate?['status'], DriverStatus.inactive);
    expect(service.fetchCount, 2);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('Deactivate'), findsNothing);
  });

  testWidgets('driver list shows conflict message if deactivation fails',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService(drivers: const [_availableDriver])
      ..updateError = const ApiException(
        'Driver cannot be updated right now.',
        statusCode: 409,
      );

    await tester.pumpWidget(_app(DriverListScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Deactivate'));
    await _tapVisible(tester, find.text('Deactivate').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Driver cannot be updated right now.'),
      findsOneWidget,
    );
    expect(find.text('Ramesh Kumar'), findsOneWidget);
  });

  testWidgets('add driver validates all fields with clear messages',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService();

    await tester.pumpWidget(_app(AddDriverScreen(service: service)));

    await _tapVisible(tester, find.text('Save Driver'));
    expect(find.text('Driver name is required'), findsOneWidget);
    expect(find.text('Phone number is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('License number is required'), findsOneWidget);
    expect(find.text('License expiry date is required'), findsOneWidget);
    expect(service.lastCreate, isNull);

    await tester.enterText(find.byType(TextFormField).at(0), 'A');
    await tester.enterText(find.byType(TextFormField).at(1), 'abc');
    await tester.enterText(find.byType(TextFormField).at(2), 'invalid-email');
    await tester.enterText(find.byType(TextFormField).at(3), 'LIC-001');
    await tester.enterText(find.byType(TextFormField).at(4), _pastDate());
    await tester.enterText(find.byType(TextFormField).at(5), '61');
    await tester.enterText(find.byType(TextFormField).at(7), 'short');
    await _tapVisible(tester, find.text('Save Driver'));

    expect(
      find.text('Driver name must contain at least 3 characters'),
      findsOneWidget,
    );
    expect(find.text('Enter a valid phone number'), findsOneWidget);
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('License expiry must be today or a future date'),
      findsOneWidget,
    );
    expect(find.text('Experience must be between 0 and 60 years'), findsOneWidget);
    expect(
      find.text('Password must contain at least 8 characters'),
      findsOneWidget,
    );
    expect(service.lastCreate, isNull);
  });

  testWidgets('admin can add a driver and list refreshes with new driver',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService();

    await tester.pumpWidget(_app(DriverListScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('No drivers registered yet.'), findsOneWidget);

    await _tapVisible(tester, find.text('Add Driver'));
    await tester.pumpAndSettle();
    expect(find.text('Register a New Driver'), findsOneWidget);

    await _fillValidAddForm(tester);
    await _tapVisible(tester, find.text('Save Driver'));
    await tester.pumpAndSettle();

    expect(service.lastCreate?['name'], 'Ramesh Kumar');
    expect(service.lastCreate?['phone'], '9876543210');
    expect(service.lastCreate?['email'], 'ramesh@example.com');
    expect(service.lastCreate?['status'], DriverStatus.available);
    expect(service.lastCreate?['licenseNumber'], 'AP-DRV-00000099');
    expect(service.lastCreate?['driverCode'], 'DRV500');
    expect(service.lastCreate?['experienceYears'], 4);
    expect(service.lastCreate?['password'], 'Secret@123');
    expect(service.fetchCount, 2);
    expect(find.text('Ramesh Kumar'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('ramesh@example.com'), findsOneWidget);
  });

  testWidgets('add driver shows API validation error', (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService()
      ..createError = const ApiException(
        'Validation failed.',
        statusCode: 422,
        fieldErrors: {
          'email': ['The email has already been taken.'],
        },
      );

    await tester.pumpWidget(_app(AddDriverScreen(service: service)));
    await _fillValidAddForm(tester);
    await _tapVisible(tester, find.text('Save Driver'));
    await tester.pumpAndSettle();

    expect(
      find.text('The email has already been taken.'),
      findsOneWidget,
    );
  });

  testWidgets('admin can view driver details and open edit from details',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService(drivers: const [_assignedDriver]);

    await tester.pumpWidget(_app(DriverListScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('View'));
    await tester.pumpAndSettle();

    expect(find.text('Driver Details'), findsOneWidget);
    expect(find.text('Kiran Reddy'), findsWidgets);
    expect(find.text('DRV002'), findsOneWidget);
    expect(find.text('9000000007'), findsOneWidget);
    expect(find.text('kiran@example.com'), findsOneWidget);
    expect(find.text('AP-DRV-00000100'), findsOneWidget);
    expect(find.text('2029-06-30'), findsOneWidget);
    expect(find.text('6 years'), findsOneWidget);
    expect(find.text('AP16AB1234'), findsOneWidget);
    expect(find.text('Assigned'), findsWidgets);

    await _tapVisible(tester, find.text('Edit Driver'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Driver Details'), findsOneWidget);
  });

  testWidgets('admin can edit a driver and list refreshes after saving',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService(drivers: const [_availableDriver]);

    await tester.pumpWidget(_app(DriverListScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Driver Details'), findsOneWidget);
    final nameField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    final phoneField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(1));
    final emailField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(2));
    expect(nameField.controller?.text, 'Ramesh Kumar');
    expect(phoneField.controller?.text, '9876543210');
    expect(emailField.controller?.text, 'ramesh@example.com');
    // Password is not editable on the edit screen.
    expect(find.text('Password - Optional'), findsNothing);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Ramesh Kumar Updated',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '9000000009');
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'ramesh.updated@example.com',
    );
    await _tapVisible(tester, find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(service.lastUpdateId, '1');
    expect(service.lastUpdate?['name'], 'Ramesh Kumar Updated');
    expect(service.lastUpdate?['phone'], '9000000009');
    expect(service.lastUpdate?['email'], 'ramesh.updated@example.com');
    expect(service.lastUpdate?['status'], DriverStatus.available);
    expect(service.fetchCount, 2);
    expect(find.text('Ramesh Kumar Updated'), findsOneWidget);
    expect(find.text('9000000009'), findsOneWidget);
    expect(find.text('ramesh.updated@example.com'), findsOneWidget);
  });

  testWidgets('edit driver displays API conflict/validation error',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeDriverService(drivers: const [_availableDriver])
      ..updateError = const ApiException(
        'Validation failed.',
        statusCode: 422,
        fieldErrors: {
          'license_number': ['The license number has already been taken.'],
        },
      );

    await tester.pumpWidget(
      _app(EditDriverScreen(driver: _availableDriver, service: service)),
    );

    await _tapVisible(tester, find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(
      find.text('The license number has already been taken.'),
      findsOneWidget,
    );
  });
}
