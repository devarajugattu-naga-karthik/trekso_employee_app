import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Securely persists the authentication access token using
/// [FlutterSecureStorage] (Android Keystore-backed encryption, iOS Keychain).
///
/// Security rules enforced here and by callers:
/// - Tokens are never written to plain-text files or shared preferences.
/// - Tokens are never printed or logged.
/// - Only the access token is stored; passwords are never persisted.
/// - A missing or malformed token is treated as an unauthenticated state.
class AuthStorageService {
  AuthStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// Key under which the access token is stored.
  static const String tokenKey = 'access_token';

  final FlutterSecureStorage _storage;

  /// Saves [token] securely.
  ///
  /// Throws [ArgumentError] when [token] is empty or contains whitespace.
  Future<void> saveToken(String token) async {
    final normalized = token.trim();
    if (!isValidToken(normalized)) {
      throw ArgumentError.value(
        token,
        'token',
        'Access token must not be empty or contain whitespace',
      );
    }
    await _storage.write(key: tokenKey, value: normalized);
  }

  /// Returns the stored token, or `null` when it is missing or malformed.
  ///
  /// A stored malformed token is deleted so the app falls back to an
  /// unauthenticated state instead of sending an invalid bearer token.
  Future<String?> getToken() async {
    final rawToken = await _storage.read(key: tokenKey);
    if (rawToken == null) {
      return null;
    }

    final token = rawToken.trim();
    if (!isValidToken(token)) {
      await _storage.delete(key: tokenKey);
      return null;
    }
    return token;
  }

  /// Removes the stored token (called on logout and authentication failures).
  Future<void> clearToken() {
    return _storage.delete(key: tokenKey);
  }

  /// A usable bearer token is non-empty and contains no whitespace.
  static bool isValidToken(String? token) {
    if (token == null) {
      return false;
    }
    final normalized = token.trim();
    if (normalized.isEmpty) {
      return false;
    }
    return !RegExp(r'\s').hasMatch(normalized);
  }
}
