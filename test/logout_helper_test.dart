import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';
import 'package:trekso_employee_app/utils/app_routes.dart';
import 'package:trekso_employee_app/utils/logout_helper.dart';

class _FakeAuthStorage extends AuthStorageService {
  String? savedToken = '1|logout-token';
  int clearCount = 0;

  @override
  Future<void> saveToken(String token) async {
    savedToken = token;
  }

  @override
  Future<String?> getToken() async => savedToken;

  @override
  Future<void> clearToken() async {
    savedToken = null;
    clearCount++;
  }
}

void main() {
  testWidgets('logout clears the secure token and returns to the login screen',
      (tester) async {
    final storage = _FakeAuthStorage();
    final requests = <http.Request>[];
    final auth = AuthService(
      apiService: ApiService(client: MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Logout successful.',
            'errors': null,
            'data': null,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      })),
      authStorage: storage,
    );
    await auth.restoreSession();
    expect(auth.isAuthenticated, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () =>
                      logoutAndReturnToLogin(context, authService: auth),
                  child: const Text('Logout'),
                ),
              ),
          AppRoutes.login: (_) => const Scaffold(body: Text('Login Screen')),
        },
      ),
    );

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Login Screen'), findsOneWidget);
    expect(storage.savedToken, isNull);
    expect(storage.clearCount, 1);
    expect(auth.isAuthenticated, isFalse);
    expect(requests, hasLength(1));
    expect(
      requests.single.url.toString(),
      'http://10.0.2.2:8000/api/v1/logout',
    );
    expect(
      requests.single.headers['Authorization'] ??
          requests.single.headers['authorization'],
      'Bearer 1|logout-token',
    );

    auth.dispose();
  });
}
