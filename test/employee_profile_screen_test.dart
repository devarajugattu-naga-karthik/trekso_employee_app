import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/models/employee_profile.dart';
import 'package:trekso_employee_app/screens/employee/employee_profile_screen.dart';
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
  _FakeEmployeeService(this.profile, {this.updateError, this.fetchError})
      : super(
          apiService: ApiService(
            client: MockClient(
              (_) async => http.Response('{}', 200),
            ),
          ),
          authStorage: _FakeStorage(),
        );

  EmployeeProfile profile;
  ApiException? updateError;
  ApiException? fetchError;
  Map<String, String?>? lastUpdate;

  @override
  Future<EmployeeProfile> fetchProfile() async {
    if (fetchError != null) {
      throw fetchError!;
    }
    return profile;
  }

  @override
  Future<EmployeeProfile> updateProfile({
    String? phone,
    String? address,
    String? department,
    String? officeLocation,
  }) async {
    lastUpdate = {
      'phone': phone,
      'address': address,
      'department': department,
    };
    if (updateError != null) {
      throw updateError!;
    }
    profile = profile.copyWith(
      phone: phone,
      address: address,
      department: department,
    );
    return profile;
  }

  @override
  void dispose() {}
}

const _profile = EmployeeProfile(
  id: '1',
  employeeCode: 'EMP001',
  fullName: 'Ravi Kumar',
  email: 'employee1@example.test',
  phone: '9000000002',
  department: 'Technology',
  designation: 'Developer',
  address: '42 MG Road, Kochi',
  officeLocation: 'Kochi',
  joiningDate: '2026-01-15',
);

Widget _app(Widget home) {
  return MaterialApp(home: home);
}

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
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets('profile screen displays all employee profile information',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService(_profile);

    await tester.pumpWidget(_app(EmployeeProfileScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsWidgets);
    expect(find.text('EMP001'), findsWidgets);
    expect(find.text('employee1@example.test'), findsWidgets);
    expect(find.text('9000000002'), findsOneWidget);
    expect(find.text('Technology'), findsOneWidget);
    expect(find.text('Developer'), findsOneWidget);
    expect(find.text('42 MG Road, Kochi'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
  });

  testWidgets('edit screen updates permitted fields and returns result',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService(_profile);

    await tester.pumpWidget(_app(EmployeeProfileScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Edit Profile'));

    expect(find.text('Read-only Information'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '9111111111',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address'),
      '10 Residency Road, Bangalore',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Department'),
      'Operations',
    );

    await _tapVisible(tester, find.text('Save Changes'));

    expect(service.lastUpdate, {
      'phone': '9111111111',
      'address': '10 Residency Road, Bangalore',
      'department': 'Operations',
    });
    expect(find.text('Employee profile updated successfully.'), findsOneWidget);
    expect(find.text('9111111111'), findsOneWidget);
    expect(find.text('10 Residency Road, Bangalore'), findsOneWidget);
    expect(find.text('Operations'), findsOneWidget);
  });

  testWidgets('edit screen validates phone length and shows API errors',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService(
      _profile,
      updateError: const ApiException(
        'Validation failed.',
        statusCode: 422,
        fieldErrors: {
          'phone': ['The phone field must not be greater than 15 characters.'],
        },
      ),
    );

    await tester.pumpWidget(_app(EmployeeProfileScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Edit Profile'));

    // The phone field enforces the 15 character limit while typing.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '1234567890123456',
    );
    await tester.pump();
    final phoneField = tester.widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'Phone Number'),
        matching: find.byType(EditableText),
      ),
    );
    expect(phoneField.controller.text.length, 15);
    expect(service.lastUpdate, isNull);

    // Phone validation rejects empty/invalid input before any API call.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '',
    );
    await _tapVisible(tester, find.text('Save Changes'));
    expect(find.text('Phone number is required'), findsOneWidget);
    expect(service.lastUpdate, isNull);

    // Server-side 422 rejection shows a clear error message.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '9111111111',
    );
    await _tapVisible(tester, find.text('Save Changes'));

    expect(
      find.text('The phone field must not be greater than 15 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('profile screen shows network error and retry recovers',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService(
      _profile,
      fetchError: const ApiException(
        'Unable to reach the server. Please check your internet connection.',
      ),
    );

    await tester.pumpWidget(_app(EmployeeProfileScreen(service: service)));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Unable to reach the server. Please check your internet connection.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);

    service.fetchError = null;
    await _tapVisible(tester, find.text('Retry'));

    expect(find.text('Ravi Kumar'), findsWidgets);
    expect(find.text('EMP001'), findsWidgets);
  });

  testWidgets('profile screen handles 401 expired session message',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService(
      _profile,
      fetchError: const ApiException('Unauthenticated.', statusCode: 401),
    );

    await tester.pumpWidget(_app(EmployeeProfileScreen(service: service)));
    await tester.pumpAndSettle();

    expect(
      find.text('Your session has expired. Please login again.'),
      findsOneWidget,
    );
  });

  testWidgets('edit screen handles 401 expired session on save',
      (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService(
      _profile,
      updateError: const ApiException('Unauthenticated.', statusCode: 401),
    );

    await tester.pumpWidget(_app(EmployeeProfileScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Edit Profile'));

    await _tapVisible(tester, find.text('Save Changes'));

    expect(
      find.text('Your session has expired. Please login again.'),
      findsOneWidget,
    );
  });

  testWidgets('cancel closes edit screen without saving', (tester) async {
    _useTallSurface(tester);
    final service = _FakeEmployeeService(_profile);

    await tester.pumpWidget(_app(EmployeeProfileScreen(service: service)));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Edit Profile'));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '9111111111',
    );
    await _tapVisible(tester, find.text('Cancel'));

    expect(service.lastUpdate, isNull);
    expect(find.text('Employee Profile'), findsOneWidget);
    expect(find.text('9000000002'), findsOneWidget);
  });
}
