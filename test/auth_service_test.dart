import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trekso_employee_app/models/user_model.dart';
import 'package:trekso_employee_app/services/api_service.dart';
import 'package:trekso_employee_app/services/auth_service.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';

/// In-memory stand-in for flutter_secure_storage so tests stay platform-free.
class _FakeAuthStorage extends AuthStorageService {
  String? savedToken;
  int saveCount = 0;
  int clearCount = 0;

  @override
  Future<void> saveToken(String token) async {
    savedToken = token;
    saveCount++;
  }

  @override
  Future<String?> getToken() async => savedToken;

  @override
  Future<void> clearToken() async {
    savedToken = null;
    clearCount++;
  }
}

Map<String, dynamic> _envelope(dynamic data) => {
      'success': true,
      'message': 'Login successful.',
      'errors': null,
      'data': data,
    };

Map<String, dynamic> _loginData({
  String role = 'Employee',
  String token = '1|plain-text-token',
  String tokenKey = 'access_token',
}) {
  return {
    'user': {
      'id': 1,
      'name': 'Ravi Kumar',
      'email': 'employee1@example.test',
      'role': role,
      'roles': [role],
    },
    tokenKey: token,
    'token_type': 'Bearer',
  };
}

String? _header(http.Request request, String name) {
  for (final entry in request.headers.entries) {
    if (entry.key.toLowerCase() == name.toLowerCase()) {
      return entry.value;
    }
  }
  return null;
}

http.Response _jsonResponse(dynamic body, [int statusCode = 200]) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: {'content-type': 'application/json'},
  );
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

  test('login posts credentials to POST /api/v1/login as JSON', () async {
    late http.Request captured;
    final auth = buildAuthService(MockClient((request) async {
      captured = request;
      return _jsonResponse(_envelope(_loginData()));
    }));

    await auth.login(
      email: '  employee1@example.test  ',
      password: 'TreksoDev@2026!',
    );

    expect(captured.method, 'POST');
    expect(captured.url.toString(), 'http://10.0.2.2:8000/api/v1/login');
    expect(_header(captured, 'Accept'), 'application/json');
    expect(_header(captured, 'Content-Type'), contains('application/json'));
    expect(jsonDecode(captured.body), {
      'email': 'employee1@example.test',
      'password': 'TreksoDev@2026!',
    });
  });

  test('login parses the Laravel envelope, saves the token and starts session',
      () async {
    final auth = buildAuthService(MockClient((request) async {
      return _jsonResponse(_envelope(_loginData(token: '1|secret-token')));
    }));

    final result = await auth.login(
      email: 'employee1@example.test',
      password: 'TreksoDev@2026!',
    );

    expect(result.user.id, '1');
    expect(result.user.name, 'Ravi Kumar');
    expect(result.user.email, 'employee1@example.test');
    expect(result.user.role, UserRole.employee);
    expect(result.token, '1|secret-token');

    // Token is persisted securely and kept in the service session.
    expect(tokenStorage.savedToken, '1|secret-token');
    expect(tokenStorage.saveCount, 1);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.currentUser?.name, 'Ravi Kumar');
  });

  test('login maps Laravel role names to UserRole values', () async {
    for (final entry in {
      'Employee': UserRole.employee,
      'Driver': UserRole.driver,
      'Admin': UserRole.admin,
    }.entries) {
      final auth = buildAuthService(MockClient((request) async {
        return _jsonResponse(_envelope(_loginData(role: entry.key)));
      }));

      final result = await auth.login(
        email: 'user@example.test',
        password: 'TreksoDev@2026!',
      );

      expect(result.user.role, entry.value, reason: 'role ${entry.key}');
    }
  });

  test('login rejects missing or unknown roles without saving a token',
      () async {
    final responses = [
      _envelope({
        'user': {'id': 1, 'name': 'No Role', 'email': 'x@example.test'},
        'access_token': 'token-for-missing-role',
        'token_type': 'Bearer',
      }),
      _envelope(_loginData(role: 'SuperAdmin', token: 'token-for-bad-role')),
    ];

    for (final body in responses) {
      final auth = buildAuthService(
        MockClient((request) async => _jsonResponse(body)),
      );

      await expectLater(
        () => auth.login(
          email: 'employee1@example.test',
          password: 'TreksoDev@2026!',
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Invalid or missing user role from the server.',
          ),
        ),
      );
      expect(tokenStorage.savedToken, isNull);
      expect(tokenStorage.saveCount, 0);
      expect(auth.isAuthenticated, isFalse);
    }
  });

  test('login accepts the token field as a fallback for access_token',
      () async {
    final auth = buildAuthService(MockClient((request) async {
      return _jsonResponse(
        _envelope(_loginData(token: 'legacy-token', tokenKey: 'token')),
      );
    }));

    final result = await auth.login(
      email: 'employee1@example.test',
      password: 'TreksoDev@2026!',
    );

    expect(result.token, 'legacy-token');
    expect(tokenStorage.savedToken, 'legacy-token');
  });

  test('login surfaces Laravel 401 message and saves no token', () async {
    final auth = buildAuthService(MockClient((request) async {
      return _jsonResponse({
        'success': false,
        'message': 'Invalid email or password.',
        'errors': null,
        'data': null,
      }, 401);
    }));

    await expectLater(
      () => auth.login(
        email: 'employee1@example.test',
        password: 'wrong-password',
      ),
      throwsA(
        isA<ApiException>()
            .having((e) => e.message, 'message', 'Invalid email or password.')
            .having((e) => e.statusCode, 'statusCode', 401),
      ),
    );
    expect(tokenStorage.savedToken, isNull);
    expect(tokenStorage.saveCount, 0);
    expect(auth.isAuthenticated, isFalse);
  });

  test('login surfaces Laravel 422 validation message', () async {
    final auth = buildAuthService(MockClient((request) async {
      return _jsonResponse({
        'success': false,
        'message': 'Validation failed.',
        'errors': {
          'email': ['The email field is required.'],
        },
        'data': null,
      }, 422);
    }));

    await expectLater(
      () => auth.login(email: '', password: ''),
      throwsA(
        isA<ApiException>()
            .having((e) => e.message, 'message', 'Validation failed.')
            .having((e) => e.statusCode, 'statusCode', 422),
      ),
    );
    expect(tokenStorage.savedToken, isNull);
  });

  test('login rejects malformed responses without saving a token', () async {
    final malformedBodies = <dynamic>[
      null,
      'not a map',
      {'success': true, 'data': null},
      {
        'success': true,
        'data': {
          'user': {'id': 1, 'name': 'No Token'},
        },
      },
      {
        'success': true,
        'data': {
          'access_token': 'token-without-user',
        },
      },
    ];

    for (final body in malformedBodies) {
      final auth = buildAuthService(MockClient((request) async {
        return _jsonResponse(body);
      }));

      await expectLater(
        () => auth.login(email: 'a@b.com', password: 'password123'),
        throwsA(isA<ApiException>()),
        reason: 'body: $body',
      );
      expect(tokenStorage.savedToken, isNull);
    }
  });

  test('protected requests after login carry the bearer token', () async {
    http.Request? profileRequest;
    final auth = buildAuthService(MockClient((request) async {
      if (request.url.path.endsWith('/profile')) {
        profileRequest = request;
        return _jsonResponse({
          'success': true,
          'message': 'Profile retrieved successfully.',
          'errors': null,
          'data': {
            'id': 1,
            'name': 'Ravi Kumar',
            'email': 'employee1@example.test',
            'phone': null,
            'status': 'active',
            'role': 'Employee',
            'roles': ['Employee'],
          },
        });
      }
      return _jsonResponse(_envelope(_loginData(token: '1|session-token')));
    }));

    await auth.login(
      email: 'employee1@example.test',
      password: 'TreksoDev@2026!',
    );
    final profile = await auth.fetchProfile();

    expect(profileRequest, isNotNull);
    expect(_header(profileRequest!, 'Authorization'), 'Bearer 1|session-token');
    expect(_header(profileRequest!, 'Accept'), 'application/json');
    expect(profile.name, 'Ravi Kumar');
    expect(profile.role, UserRole.employee);
  });

  test('restoreSession loads stored token and attaches it to requests',
      () async {
    tokenStorage.savedToken = 'restored-token';
    http.Request? captured;
    final auth = buildAuthService(MockClient((request) async {
      captured = request;
      return _jsonResponse({
        'success': true,
        'message': 'Profile retrieved successfully.',
        'errors': null,
        'data': {
          'id': 1,
          'name': 'Ravi Kumar',
          'email': 'employee1@example.test',
          'phone': null,
          'status': 'active',
          'role': 'Employee',
          'roles': ['Employee'],
        },
      });
    }));

    final restored = await auth.restoreSession();

    expect(restored, isTrue);
    expect(auth.isAuthenticated, isTrue);

    await auth.fetchProfile();
    expect(_header(captured!, 'Authorization'), 'Bearer restored-token');
  });

  test('restoreSession returns false when no token is stored', () async {
    final auth = buildAuthService(MockClient((request) async {
      fail('No request expected without a stored token');
    }));

    expect(await auth.restoreSession(), isFalse);
    expect(auth.isAuthenticated, isFalse);
  });

  test('logout calls POST /logout and always clears the local session',
      () async {
    http.Request? logoutRequest;
    final auth = buildAuthService(MockClient((request) async {
      if (request.url.path.endsWith('/logout')) {
        logoutRequest = request;
        return _jsonResponse(
          {'success': false, 'message': 'Server error', 'data': null},
          500,
        );
      }
      return _jsonResponse(_envelope(_loginData(token: '1|logout-token')));
    }));

    await auth.login(
      email: 'employee1@example.test',
      password: 'TreksoDev@2026!',
    );
    await auth.logout();

    expect(logoutRequest, isNotNull);
    expect(logoutRequest!.method, 'POST');
    expect(
      logoutRequest!.url.toString(),
      'http://10.0.2.2:8000/api/v1/logout',
    );
    expect(_header(logoutRequest!, 'Authorization'), 'Bearer 1|logout-token');
    expect(tokenStorage.savedToken, isNull);
    expect(tokenStorage.clearCount, 1);
    expect(auth.isAuthenticated, isFalse);
    expect(auth.currentUser, isNull);
  });

  test('restoreSession treats a malformed stored token as unauthenticated',
      () async {
    tokenStorage.savedToken = 'malformed token with spaces';
    final auth = buildAuthService(MockClient((request) async {
      fail('No request expected with a malformed token');
    }));

    final restored = await auth.restoreSession();

    expect(restored, isFalse);
    expect(auth.isAuthenticated, isFalse);
    expect(tokenStorage.savedToken, isNull);
    expect(tokenStorage.clearCount, 1);
  });

  test('fetchProfile clears the stored token and session on HTTP 401',
      () async {
    tokenStorage.savedToken = 'expired-token';
    final auth = buildAuthService(MockClient((request) async {
      return _jsonResponse({
        'success': false,
        'message': 'Unauthenticated.',
        'errors': null,
        'data': null,
      }, 401);
    }));
    await auth.restoreSession();
    expect(auth.isAuthenticated, isTrue);

    await expectLater(
      auth.fetchProfile,
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.message, 'message', 'Unauthenticated.'),
      ),
    );

    expect(tokenStorage.savedToken, isNull);
    expect(tokenStorage.clearCount, 1);
    expect(auth.isAuthenticated, isFalse);
    expect(auth.currentUser, isNull);
  });
}

