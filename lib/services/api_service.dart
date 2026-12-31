import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Error thrown by [ApiService] for network, timeout and HTTP failures.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.fieldErrors});

  final String message;
  final int? statusCode;

  /// Field-level validation errors returned by Laravel for HTTP 422.
  final Map<String, dynamic>? fieldErrors;

  /// A user-friendly message that prefers the first validation error, if any.
  String get detailedMessage {
    final errors = fieldErrors;
    if (errors != null) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }
    }
    return message;
  }

  @override
  String toString() => message;
}

/// Low-level HTTP client. Contains no UI code; screens never call it directly,
/// they go through feature services such as `AuthService`.
class ApiService {
  ApiService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  String? _authToken;

  /// Sets (or clears, with `null`) the bearer token sent with each request.
  void setAuthToken(String? token) {
    _authToken = token;
  }

  Map<String, String> get _headers {
    final token = _authToken;
    if (token != null && token.isNotEmpty) {
      return ApiConfig.authHeaders(token);
    }
    return ApiConfig.defaultHeaders;
  }

  /// Accepts a full URL (as defined in [ApiConfig]) or a path relative to
  /// the configured base URL.
  Uri _buildUri(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Uri.parse(path);
    }
    return Uri.parse('$_baseUrl$path');
  }

  Future<dynamic> get(String path) {
    return _send(
      () => _client.get(_buildUri(path), headers: _headers),
    );
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) {
    return _send(
      () => _client.post(
        _buildUri(path),
        headers: _headers,
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> put(String path, {Map<String, dynamic>? body}) {
    return _send(
      () => _client.put(
        _buildUri(path),
        headers: _headers,
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> patch(String path, {Map<String, dynamic>? body}) {
    return _send(
      () => _client.patch(
        _buildUri(path),
        headers: _headers,
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> delete(String path) {
    return _send(
      () => _client.delete(_buildUri(path), headers: _headers),
    );
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(ApiConfig.requestTimeout);
      return _handleResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Request timed out. Please check your connection and try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Unable to reach the server. Please check your internet connection.',
      );
    }
  }

  dynamic _handleResponse(http.Response response) {
    final dynamic decoded =
        response.body.isEmpty ? null : _tryDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final String message;
    Map<String, dynamic>? fieldErrors;
    if (decoded is Map<String, dynamic>) {
      message = (decoded['message'] ?? decoded['error'] ?? 'Request failed')
          .toString();
      final rawErrors = decoded['errors'];
      if (rawErrors is Map<String, dynamic>) {
        fieldErrors = rawErrors;
      }
    } else {
      message = 'Request failed (HTTP ${response.statusCode})';
    }

    throw ApiException(
      message,
      statusCode: response.statusCode,
      fieldErrors: fieldErrors,
    );
  }

  dynamic _tryDecode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  void dispose() {
    _client.close();
  }
}
