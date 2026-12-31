import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'auth_storage_service.dart';

/// Result of a successful login call.
class AuthResult {
  const AuthResult({required this.user, required this.token});

  final User user;
  final String token;
}

/// Handles authentication requests and keeps the signed-in session state.
/// UI screens depend on this service, never on HTTP details.
///
/// The bearer token is stored with [AuthStorageService] (flutter_secure_storage)
/// and attached to protected requests by [ApiService].
///
/// Matches the Laravel Day 08/09 API envelope:
///   { "success": true, "message": "...", "errors": null, "data": { ... } }
class AuthService {
  AuthService({ApiService? apiService, AuthStorageService? authStorage})
      : _api = apiService ?? ApiService(),
        _storage = authStorage ?? AuthStorageService();

  final ApiService _api;
  final AuthStorageService _storage;

  User? _currentUser;
  String? _token;

  User? get currentUser => _currentUser;

  /// A session is authenticated only when a valid access token is held.
  bool get isAuthenticated => AuthStorageService.isValidToken(_token);

  /// Loads a previously saved token from secure storage (e.g. on app start).
  /// Returns `true` when a valid session token was restored.
  ///
  /// A missing or malformed stored token leaves the app unauthenticated.
  Future<bool> restoreSession() async {
    final token = await _storage.getToken();
    if (token == null || !AuthStorageService.isValidToken(token)) {
      if (token != null) {
        await _storage.clearToken();
      }
      _token = null;
      _api.setAuthToken(null);
      return false;
    }

    _token = token;
    _api.setAuthToken(token);
    return true;
  }

  /// Restores a session only after the backend verifies the saved token.
  /// Returns null when no valid session exists.
  /// Other API failures are rethrown so the startup screen can offer retry.
  Future<User?> restoreVerifiedSession() async {
    final restored = await restoreSession();

    if (!restored) {
      return null;
    }

    try {
      return await fetchProfile();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        return null;
      }
      rethrow;
    }
  }

  /// POST /login -> data: { user: {...}, access_token: "...", token_type }
  ///
  /// On success the access token is saved to secure storage. Passwords are
  /// only sent to the API and are never stored on the device.
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.post(
        ApiConfig.login,
        body: {
          'email': email.trim(),
          'password': password,
        },
      );
      return await _parseAuthResponse(response);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _clearLocalSession();
      }
      rethrow;
    }
  }

  /// GET /profile (protected) -> data: { id, name, email, phone, role, ... }
  ///
  /// An HTTP 401 means the stored token is invalid or expired: the local
  /// session and token are cleared and the error is rethrown so callers can
  /// return to the login screen.
  Future<User> fetchProfile() async {
    try {
      final response = await _api.get(ApiConfig.profile);
      final userJson = _unwrapData(response);

      final user = _parseUser(userJson);
      _currentUser = user;
      return user;
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _clearLocalSession();
      }
      rethrow;
    }
  }

  /// Requests server-side token revocation and always clears the local session.
  ///
  /// Returns true only when the backend confirms a successful logout response.
  /// Returns false when no token exists or the server request fails.
  Future<bool> logout() async {
    try {
      if (!AuthStorageService.isValidToken(_token)) {
        return false;
      }

      await _api.post(ApiConfig.logout);
      return true;
    } on ApiException {
      return false;
    } finally {
      await _clearLocalSession();
    }
  }

  /// Extracts the `data` object from the Laravel ApiResponse envelope.
  Map<String, dynamic> _unwrapData(dynamic response) {
    if (response is! Map<String, dynamic>) {
      throw const ApiException('Unexpected response from the server.');
    }
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Unexpected response from the server.');
    }
    return data;
  }

  Future<AuthResult> _parseAuthResponse(dynamic response) async {
    final data = _unwrapData(response);

    final rawToken = (data['access_token'] ?? data['token']) as String?;
    final token = rawToken?.trim();
    final userJson = data['user'];

    if (token == null ||
        !AuthStorageService.isValidToken(token) ||
        userJson is! Map<String, dynamic>) {
      throw const ApiException('Invalid authentication response from server.');
    }

    final user = _parseUser(userJson);

    // Persist securely before exposing an authenticated session.
    await _storage.saveToken(token);
    _token = token;
    _currentUser = user;
    _api.setAuthToken(token);

    return AuthResult(user: user, token: token);
  }

  /// Parses the backend user payload and requires a known role.
  User _parseUser(Map<String, dynamic> userJson) {
    try {
      return User.fromJson(userJson);
    } on FormatException {
      throw const ApiException(
        'Invalid or missing user role from the server.',
      );
    }
  }

  Future<void> _clearLocalSession() async {
    _currentUser = null;
    _token = null;
    _api.setAuthToken(null);
    await _storage.clearToken();
  }

  void dispose() {
    _api.dispose();
  }
}


