import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/screens/login_screen.dart';
import 'package:trekso_employee_app/screens/employee_dashboard.dart';
import 'package:trekso_employee_app/screens/driver_dashboard.dart';
import 'package:trekso_employee_app/screens/admin_dashboard.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';
import 'package:trekso_employee_app/utils/app_routes.dart';

/// In-memory stand-in for flutter_secure_storage so tests stay platform-free.
class _FakeAuthStorage extends AuthStorageService {
  String? savedToken;

  @override
  Future<void> saveToken(String token) async {
    savedToken = token;
  }

  @override
  Future<String?> getToken() async => savedToken;

  @override
  Future<void> clearToken() async {
    savedToken = null;
  }
}

String _loginSuccessBody({
  String? role = 'employee',
  String name = 'Test Employee',
}) {
  return jsonEncode({
    'success': true,
    'message': 'Login successful.',
    'errors': null,
    'data': {
      'user': {
        'id': 1,
        'name': name,
        'email': 'employee@trekso.test',
        ...?(role == null ? null : {'role': role}),
      },
      'access_token': 'test-token-123',
      'token_type': 'Bearer',
    },
  });
}

String _loginErrorBody() {
  return jsonEncode({
    'success': false,
    'message': 'Invalid email or password.',
    'errors': null,
    'data': null,
  });
}

void main() {
  late _FakeAuthStorage tokenStorage;

  setUp(() {
    tokenStorage = _FakeAuthStorage();
  });

  AuthService buildAuthService(MockClient client) {
    return AuthService(
      apiService: ApiService(client: client),
      authStorage: tokenStorage,
    );
  }

  MockClient successClient({void Function(http.Request)? onRequest}) {
    return MockClient((request) async {
      onRequest?.call(request);
      return http.Response(
        _loginSuccessBody(),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
  }

  Future<void> pumpLogin(WidgetTester tester, AuthService authService) async {
    // Login tests isolate login and role navigation. Protected-route
    // verification is tested separately with an injected AuthService.
    final routes = Map<String, WidgetBuilder>.from(AppRoutes.routes);

    routes[AppRoutes.employeeDashboard] = (context) =>
        EmployeeDashboard(user: AppRoutes.userFrom(context));

    routes[AppRoutes.driverDashboard] = (context) =>
        DriverDashboard(user: AppRoutes.userFrom(context));

    routes[AppRoutes.adminDashboard] = (context) =>
        AdminDashboard(user: AppRoutes.userFrom(context));

    await tester.pumpWidget(
      MaterialApp(
        routes: routes,
        home: LoginScreen(authService: authService),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fillCredentials(
    WidgetTester tester, {
    String email = 'employee@trekso.test',
    String password = 'secret123',
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
  }

  testWidgets('renders all required login UI components', (tester) async {
    await pumpLogin(tester, buildAuthService(successClient()));

    expect(find.text('Login'), findsOneWidget); // AppBar title
    expect(find.byIcon(Icons.directions_bus), findsOneWidget); // logo
    expect(find.text('TREKSO'), findsOneWidget);
    expect(find.text('EMPLOYEE BUS APP'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Enter your login credentials'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.text("Don't have an account?"), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows validation errors when fields are empty', (tester) async {
    var requestCount = 0;
    final authService = buildAuthService(
      MockClient((request) async {
        requestCount++;
        return http.Response(
          _loginSuccessBody(),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    await pumpLogin(tester, authService);

    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(requestCount, 0);
    expect(tokenStorage.savedToken, isNull);
  });

  testWidgets('shows validation errors for invalid email and short password',
      (tester) async {
    var requestCount = 0;
    final authService = buildAuthService(
      MockClient((request) async {
        requestCount++;
        return http.Response(
          _loginSuccessBody(),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    await pumpLogin(tester, authService);

    await fillCredentials(
      tester,
      email: 'not-an-email',
      password: '1234567', // 7 characters: one short of the minimum.
    );
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('Password must contain at least 8 characters'),
      findsOneWidget,
    );
    expect(requestCount, 0);
    expect(tokenStorage.savedToken, isNull);
  });

  testWidgets('does not call the login API when validation fails',
      (tester) async {
    var requestCount = 0;
    final authService = buildAuthService(
      MockClient((request) async {
        requestCount++;
        return http.Response(
          _loginSuccessBody(),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    await pumpLogin(tester, authService);

    // Invalid email, valid-length password.
    await fillCredentials(tester, email: 'invalid-email');
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(requestCount, 0);

    // Valid email, invalid (short) password.
    await fillCredentials(
      tester,
      email: 'employee@trekso.test',
      password: 'short',
    );
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(
      find.text('Password must contain at least 8 characters'),
      findsOneWidget,
    );
    expect(requestCount, 0);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('toggles password visibility', (tester) async {
    await pumpLogin(tester, buildAuthService(successClient()));

    EditableText passwordField() =>
        tester.widgetList<EditableText>(find.byType(EditableText)).last;

    expect(passwordField().obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    expect(passwordField().obscureText, isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();

    expect(passwordField().obscureText, isTrue);
  });

  testWidgets('logs in, saves token and navigates to the role dashboard',
      (tester) async {
    http.Request? captured;
    final authService = buildAuthService(
      successClient(onRequest: (request) => captured = request),
    );
    await pumpLogin(tester, authService);

    await fillCredentials(tester);
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(captured, isNotNull);
    expect(captured!.method, 'POST');
    expect(
      captured!.url.toString(),
      'http://10.0.2.2:8000/api/v1/login',
    );
    expect(
      jsonDecode(captured!.body),
      {'email': 'employee@trekso.test', 'password': 'secret123'},
    );
    expect(tokenStorage.savedToken, 'test-token-123');
    expect(find.text('Employee Dashboard'), findsOneWidget);
    expect(find.text('Welcome, Employee!'), findsOneWidget);
  });

  testWidgets('navigates to the driver dashboard when role is Driver',
      (tester) async {
    final authService = buildAuthService(
      MockClient((request) async => http.Response(
            _loginSuccessBody(role: 'Driver', name: 'Kiran Reddy'),
            200,
            headers: {'content-type': 'application/json'},
          )),
    );
    await pumpLogin(tester, authService);

    await fillCredentials(tester);
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(find.text('Driver Dashboard'), findsOneWidget);
    expect(find.text('Welcome, Driver!'), findsOneWidget);
  });

  testWidgets('navigates to the admin dashboard when role is Admin',
      (tester) async {
    final authService = buildAuthService(
      MockClient((request) async => http.Response(
            _loginSuccessBody(role: 'Admin', name: 'Admin User'),
            200,
            headers: {'content-type': 'application/json'},
          )),
    );
    await pumpLogin(tester, authService);

    await fillCredentials(tester);
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('Welcome, Admin!'), findsOneWidget);
  });

  testWidgets('does not navigate when the backend returns an unknown role',
      (tester) async {
    final authService = buildAuthService(
      MockClient((request) async => http.Response(
            _loginSuccessBody(role: 'SuperAdmin'),
            200,
            headers: {'content-type': 'application/json'},
          )),
    );
    await pumpLogin(tester, authService);

    await fillCredentials(tester);
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(
      find.text('Invalid or missing user role from the server.'),
      findsOneWidget,
    );
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Employee Dashboard'), findsNothing);
    expect(find.text('Driver Dashboard'), findsNothing);
    expect(find.text('Admin Dashboard'), findsNothing);
    expect(tokenStorage.savedToken, isNull);
  });

  testWidgets('does not navigate when the backend omits the role',
      (tester) async {
    final authService = buildAuthService(
      MockClient((request) async => http.Response(
            _loginSuccessBody(role: null),
            200,
            headers: {'content-type': 'application/json'},
          )),
    );
    await pumpLogin(tester, authService);

    await fillCredentials(tester);
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(
      find.text('Invalid or missing user role from the server.'),
      findsOneWidget,
    );
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Employee Dashboard'), findsNothing);
    expect(find.text('Driver Dashboard'), findsNothing);
    expect(find.text('Admin Dashboard'), findsNothing);
    expect(tokenStorage.savedToken, isNull);
  });

  testWidgets('shows error banner when API rejects credentials',
      (tester) async {
    final client = MockClient((request) async {
      return http.Response(
        _loginErrorBody(),
        401,
        headers: {'content-type': 'application/json'},
      );
    });
    await pumpLogin(tester, buildAuthService(client));

    await fillCredentials(tester, password: 'wrongpass');
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid email or password.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);
    expect(tokenStorage.savedToken, isNull);
  });

  testWidgets('shows loading indicator while login request is in flight',
      (tester) async {
    final completer = Completer<http.Response>();
    final client = MockClient((request) => completer.future);
    await pumpLogin(tester, buildAuthService(client));

    await fillCredentials(tester);
    await tester.tap(find.text('LOGIN'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('LOGIN'), findsNothing);

    completer.complete(
      http.Response(
        _loginSuccessBody(),
        200,
        headers: {'content-type': 'application/json'},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Employee Dashboard'), findsOneWidget);
  });

  testWidgets('registration link opens the register screen', (tester) async {
    await pumpLogin(tester, buildAuthService(successClient()));

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsOneWidget);
    expect(
      find.text('Create your Trekso employee account'),
      findsOneWidget,
    );
  });
}


