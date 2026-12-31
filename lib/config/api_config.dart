/// Central configuration for all backend/API communication.
///
/// Default points to the Laravel backend (Day 08/09) running on the
/// development machine:
///   10.0.2.2  -> the host machine's localhost as seen from the Android emulator.
///
/// Change the target without editing any screen, using --dart-define:
///   Android emulator (default):
///     flutter run
///   Physical Android device (use the machine's LAN IP, same Wi-Fi):
///     flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
///   Deployed test API:
///     flutter run --dart-define=API_BASE_URL=https://test-api.example.com/api/v1
///
/// Never put production secrets, passwords or tokens in this file.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  /// Maximum time to wait for a single API request.
  static const Duration requestTimeout = Duration(seconds: 20);

  // Laravel API v1 endpoints (full URLs built from [baseUrl]).
  // Public: POST /login. Protected (auth:sanctum): /logout, /profile and
  // the role dashboards. The backend has no public /register route; admins
  // create employees through POST /admin/employees.
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';
  static const String profile = '$baseUrl/profile';
  static const String employeeProfile = '$baseUrl/employee/profile';
  static const String employeeRoutes = '$baseUrl/employee/routes';
  static const String employeeDashboard = '$baseUrl/employee/dashboard';
  static const String driverDashboard = '$baseUrl/driver/dashboard';
  static const String adminDashboard = '$baseUrl/admin/dashboard';

  // Admin management endpoints (auth:sanctum + role:admin)
  static const String adminBuses = '$baseUrl/admin/buses';
  static const String adminDrivers = '$baseUrl/admin/drivers';
  static const String adminRoutes = '$baseUrl/admin/routes';

  static String adminBusById(String id) => '$adminBuses/$id';
  static String adminDriverById(String id) => '$adminDrivers/$id';
  static String adminBusAssignDriver(String id) =>
      '$adminBuses/$id/assign-driver';
  static String adminRouteById(String id) => '$adminRoutes/$id';
  static String adminRouteStatus(String id) => '$adminRoutes/$id/status';
  static String adminRouteStops(String id) => '$adminRoutes/$id/stops';
  static String adminRouteStop(String routeId, String stopId) =>
      '$adminRoutes/$routeId/stops/$stopId';

  // Headers sent with every request
  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  /// Headers for protected endpoints:
  ///   Authorization: Bearer ACCESS_TOKEN
  ///   Accept: application/json
  static Map<String, String> authHeaders(String token) => {
        ...defaultHeaders,
        'Authorization': 'Bearer $token',
      };
}
