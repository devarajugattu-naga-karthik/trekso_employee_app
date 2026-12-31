import '../config/api_config.dart';
import '../models/employee_profile.dart';
import '../models/employee_route.dart';
import 'api_service.dart';
import 'auth_storage_service.dart';

/// Handles the authenticated employee's profile API calls.
///
/// The employee identity comes from the bearer token (secure storage); the app
/// never sends an employee id to select a profile.
class EmployeeService {
  EmployeeService({ApiService? apiService, AuthStorageService? authStorage})
      : _api = apiService ?? ApiService(),
        _storage = authStorage ?? AuthStorageService();

  final ApiService _api;
  final AuthStorageService _storage;

  /// GET /employee/profile -> [EmployeeProfile]
  Future<EmployeeProfile> fetchProfile() async {
    await _attachToken();

    try {
      final response = await _api.get(ApiConfig.employeeProfile);
      return _parseProfile(response);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _storage.clearToken();
      }
      rethrow;
    }
  }

  /// PUT /employee/profile with only permitted fields.
  ///
  /// Passing `null` omits a field from the request; nullable fields
  /// (`address`, `department`, `officeLocation`) can be cleared by passing an
  /// empty string (sent as JSON `null`).
  Future<EmployeeProfile> updateProfile({
    String? phone,
    String? address,
    String? department,
    String? officeLocation,
  }) async {
    await _attachToken();

    final body = <String, dynamic>{};

    if (phone != null) {
      body['phone'] = phone.trim();
    }
    if (address != null) {
      final trimmed = address.trim();
      body['address'] = trimmed.isEmpty ? null : trimmed;
    }
    if (department != null) {
      final trimmed = department.trim();
      body['department'] = trimmed.isEmpty ? null : trimmed;
    }
    if (officeLocation != null) {
      final trimmed = officeLocation.trim();
      body['office_location'] = trimmed.isEmpty ? null : trimmed;
    }

    try {
      final response = await _api.put(ApiConfig.employeeProfile, body: body);
      return _parseProfile(response);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _storage.clearToken();
      }
      rethrow;
    }
  }

  /// GET /employee/routes -> active routes with stops in sequence.
  Future<List<EmployeeRoute>> fetchRoutes() async {
    await _attachToken();

    try {
      final response = await _api.get(ApiConfig.employeeRoutes);
      return _parseRoutes(response);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _storage.clearToken();
      }
      rethrow;
    }
  }

  Future<void> _attachToken() async {
    final token = await _storage.getToken();
    if (!AuthStorageService.isValidToken(token)) {
      _api.setAuthToken(null);
      throw const ApiException(
        'Authentication session not found. Please login again.',
        statusCode: 401,
      );
    }
    _api.setAuthToken(token);
  }

  EmployeeProfile _parseProfile(dynamic response) {
    if (response is! Map<String, dynamic>) {
      throw const ApiException('Unexpected response from the server.');
    }

    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return EmployeeProfile.fromJson(data);
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  List<EmployeeRoute> _parseRoutes(dynamic response) {
    if (response is! Map<String, dynamic>) {
      throw const ApiException('Unexpected response from the server.');
    }

    final data = response['data'];
    if (data is! List) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return data
          .map(
            (item) => EmployeeRoute.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    } catch (_) {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  void dispose() {
    _api.dispose();
  }
}
