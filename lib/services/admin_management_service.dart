import '../config/api_config.dart';
import '../models/bus.dart';
import '../models/bus_route.dart';
import '../models/driver.dart';
import '../models/driver_assignment.dart';
import '../models/route_stop.dart';
import 'api_service.dart';
import 'auth_storage_service.dart';

/// Maps admin API failures to concise, user-safe messages for the UI.
String adminApiErrorMessage(ApiException error, {required String fallback}) {
  if (error.statusCode == 401) {
    return 'Your session has expired. Please login again.';
  }
  if (error.statusCode == 403) {
    return 'You do not have permission to perform this action.';
  }
  if (error.statusCode == 404) {
    return error.message;
  }
  if (error.statusCode == 409 || error.statusCode == 422) {
    return error.detailedMessage;
  }
  return error.message.trim().isEmpty ? fallback : error.message;
}

/// Admin-only API calls for managing buses and drivers.
///
/// Follows the [EmployeeService] pattern: the bearer token is read from
/// [AuthStorageService] and attached through [ApiService]. A 401 clears the
/// stored token so the user must login again.
class AdminManagementService {
  AdminManagementService({
    ApiService? apiService,
    AuthStorageService? authStorage,
  })  : _api = apiService ?? ApiService(),
        _storage = authStorage ?? AuthStorageService();

  final ApiService _api;
  final AuthStorageService _storage;

  /// GET /admin/buses (optional status filter, e.g. `active`)
  Future<List<Bus>> fetchBuses({String? status}) async {
    return _withAuth(() async {
      final path = _withQuery(
        ApiConfig.adminBuses,
        status == null || status.trim().isEmpty
            ? null
            : {'status': status.trim().toLowerCase()},
      );
      final response = await _api.get(path);
      return _parseBusList(response);
    });
  }

  /// GET /admin/buses/{id}
  Future<Bus> fetchBus(String id) async {
    return _withAuth(() async {
      final response = await _api.get(ApiConfig.adminBusById(id));
      return _parseBus(response);
    });
  }

  /// POST /admin/buses
  Future<Bus> createBus({
    required String registrationNumber,
    required int capacity,
    required String status,
    String? busName,
    String? busType,
  }) async {
    return _withAuth(() async {
      final body = <String, dynamic>{
        'registration_number': registrationNumber.trim(),
        'capacity': capacity,
        'status': status.trim().toLowerCase(),
      };

      if (busName != null && busName.trim().isNotEmpty) {
        body['bus_name'] = busName.trim();
      }
      if (busType != null && busType.trim().isNotEmpty) {
        body['bus_type'] = busType.trim();
      }

      final response = await _api.post(ApiConfig.adminBuses, body: body);
      return _parseBus(response);
    });
  }

  /// PUT /admin/buses/{id}
  Future<Bus> updateBus(
    String id, {
    String? registrationNumber,
    int? capacity,
    String? status,
    String? busName,
    String? busType,
  }) async {
    return _withAuth(() async {
      final body = <String, dynamic>{};

      if (registrationNumber != null) {
        body['registration_number'] = registrationNumber.trim();
      }
      if (capacity != null) {
        body['capacity'] = capacity;
      }
      if (status != null) {
        body['status'] = status.trim().toLowerCase();
      }
      if (busName != null) {
        body['bus_name'] = busName.trim();
      }
      if (busType != null) {
        body['bus_type'] = busType.trim();
      }

      final response =
          await _api.put(ApiConfig.adminBusById(id), body: body);
      return _parseBus(response);
    });
  }

  /// DELETE /admin/buses/{id}
  Future<void> deleteBus(String id) async {
    await _withAuth(() async {
      await _api.delete(ApiConfig.adminBusById(id));
    });
  }

  /// GET /admin/drivers (optional status filter, e.g. `available`)
  Future<List<Driver>> fetchDrivers({String? status}) async {
    return _withAuth(() async {
      final path = _withQuery(
        ApiConfig.adminDrivers,
        status == null || status.trim().isEmpty
            ? null
            : {'status': status.trim().toLowerCase()},
      );
      final response = await _api.get(path);
      return _parseDriverList(response);
    });
  }

  /// GET /admin/drivers/{id}
  Future<Driver> fetchDriver(String id) async {
    return _withAuth(() async {
      final response = await _api.get(ApiConfig.adminDriverById(id));
      return _parseDriver(response);
    });
  }

  /// POST /admin/buses/{id}/assign-driver
  Future<DriverAssignmentResult> assignDriver({
    required String busId,
    required String driverId,
  }) async {
    return _withAuth(() async {
      final driverValue = int.tryParse(driverId) ?? driverId;
      final response = await _api.post(
        ApiConfig.adminBusAssignDriver(busId),
        body: {'driver_id': driverValue},
      );
      return _parseAssignment(response);
    });
  }

  /// POST /admin/drivers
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
    return _withAuth(() async {
      final body = <String, dynamic>{
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'status': status.trim().toLowerCase(),
        'license_number': licenseNumber.trim(),
        'license_expiry': licenseExpiry.trim(),
      };

      if (driverCode != null && driverCode.trim().isNotEmpty) {
        body['driver_code'] = driverCode.trim();
      }
      if (experienceYears != null) {
        body['experience_years'] = experienceYears;
      }
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      }

      final response = await _api.post(ApiConfig.adminDrivers, body: body);
      return _parseDriver(response);
    });
  }

  /// PUT /admin/drivers/{id}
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
    return _withAuth(() async {
      final body = <String, dynamic>{};

      if (name != null) {
        body['name'] = name.trim();
      }
      if (phone != null) {
        body['phone'] = phone.trim();
      }
      if (email != null) {
        body['email'] = email.trim();
      }
      if (status != null) {
        body['status'] = status.trim().toLowerCase();
      }
      if (driverCode != null && driverCode.trim().isNotEmpty) {
        body['driver_code'] = driverCode.trim();
      }
      if (licenseNumber != null) {
        body['license_number'] = licenseNumber.trim();
      }
      if (licenseExpiry != null) {
        body['license_expiry'] = licenseExpiry.trim();
      }
      if (experienceYears != null) {
        body['experience_years'] = experienceYears;
      }

      final response =
          await _api.put(ApiConfig.adminDriverById(id), body: body);
      return _parseDriver(response);
    });
  }

  // ---------------------------------------------------------------------------
  // Routes
  // ---------------------------------------------------------------------------

  /// GET /admin/routes (optional status filter, e.g. `active`)
  Future<List<BusRoute>> fetchRoutes({String? status}) async {
    return _withAuth(() async {
      final path = _withQuery(
        ApiConfig.adminRoutes,
        status == null || status.trim().isEmpty
            ? null
            : {'status': status.trim().toLowerCase()},
      );
      final response = await _api.get(path);
      return _parseRouteList(response);
    });
  }

  /// GET /admin/routes/{id}
  Future<BusRoute> fetchRoute(String id) async {
    return _withAuth(() async {
      final response = await _api.get(ApiConfig.adminRouteById(id));
      return _parseRoute(response);
    });
  }

  /// POST /admin/routes
  Future<BusRoute> createRoute({
    required String routeName,
    required String routeCode,
    required String startLocation,
    required String endLocation,
    required String status,
    String? description,
    int? estimatedDuration,
  }) async {
    return _withAuth(() async {
      final body = <String, dynamic>{
        'route_name': routeName.trim(),
        'route_code': routeCode.trim(),
        'start_location': startLocation.trim(),
        'end_location': endLocation.trim(),
        'status': status.trim().toLowerCase(),
      };

      if (description != null && description.trim().isNotEmpty) {
        body['description'] = description.trim();
      }
      if (estimatedDuration != null) {
        body['estimated_duration'] = estimatedDuration;
      }

      final response = await _api.post(ApiConfig.adminRoutes, body: body);
      return _parseRoute(response);
    });
  }

  /// PUT /admin/routes/{id}
  Future<BusRoute> updateRoute(
    String id, {
    String? routeName,
    String? routeCode,
    String? startLocation,
    String? endLocation,
    String? status,
    String? description,
    int? estimatedDuration,
    bool clearDescription = false,
    bool clearEstimatedDuration = false,
  }) async {
    return _withAuth(() async {
      final body = <String, dynamic>{};

      if (routeName != null) {
        body['route_name'] = routeName.trim();
      }
      if (routeCode != null) {
        body['route_code'] = routeCode.trim();
      }
      if (startLocation != null) {
        body['start_location'] = startLocation.trim();
      }
      if (endLocation != null) {
        body['end_location'] = endLocation.trim();
      }
      if (status != null) {
        body['status'] = status.trim().toLowerCase();
      }
      if (clearDescription) {
        body['description'] = null;
      } else if (description != null) {
        body['description'] = description.trim();
      }
      if (clearEstimatedDuration) {
        body['estimated_duration'] = null;
      } else if (estimatedDuration != null) {
        body['estimated_duration'] = estimatedDuration;
      }

      final response =
          await _api.put(ApiConfig.adminRouteById(id), body: body);
      return _parseRoute(response);
    });
  }

  /// PATCH /admin/routes/{id}/status
  Future<BusRoute> updateRouteStatus(String id, String status) async {
    return _withAuth(() async {
      final response = await _api.patch(
        ApiConfig.adminRouteStatus(id),
        body: {'status': status.trim().toLowerCase()},
      );
      return _parseRoute(response);
    });
  }

  // ---------------------------------------------------------------------------
  // Route stops
  // ---------------------------------------------------------------------------

  /// GET /admin/routes/{id}/stops
  Future<List<RouteStop>> fetchRouteStops(String routeId) async {
    return _withAuth(() async {
      final response = await _api.get(ApiConfig.adminRouteStops(routeId));
      return _parseRouteStopList(response);
    });
  }

  /// POST /admin/routes/{id}/stops
  Future<RouteStop> addRouteStop(
    String routeId, {
    String? stopId,
    String? stopName,
    String? address,
    required int stopOrder,
    bool pickupAvailable = true,
    bool dropAvailable = true,
    double? latitude,
    double? longitude,
    String? arrivalTime,
    String? status,
  }) async {
    return _withAuth(() async {
      final body = <String, dynamic>{
        'stop_order': stopOrder,
        'pickup_available': pickupAvailable,
        'drop_available': dropAvailable,
      };

      if (stopId != null && stopId.trim().isNotEmpty) {
        body['stop_id'] = int.tryParse(stopId.trim()) ?? stopId.trim();
      } else if (stopName != null) {
        body['stop_name'] = stopName.trim();
      }

      if (address != null && address.trim().isNotEmpty) {
        body['address'] = address.trim();
      }
      if (latitude != null) {
        body['latitude'] = latitude;
      }
      if (longitude != null) {
        body['longitude'] = longitude;
      }
      if (arrivalTime != null && arrivalTime.trim().isNotEmpty) {
        body['arrival_time'] = arrivalTime.trim();
      }
      if (status != null && status.trim().isNotEmpty) {
        body['status'] = status.trim().toLowerCase();
      }

      final response = await _api.post(
        ApiConfig.adminRouteStops(routeId),
        body: body,
      );
      return _parseRouteStop(response);
    });
  }

  /// PUT /admin/routes/{id}/stops/{stopId}
  Future<RouteStop> updateRouteStop(
    String routeId,
    String stopId, {
    String? stopName,
    String? address,
    int? stopOrder,
    bool? pickupAvailable,
    bool? dropAvailable,
    double? latitude,
    double? longitude,
    String? arrivalTime,
    String? status,
    bool clearAddress = false,
  }) async {
    return _withAuth(() async {
      final body = <String, dynamic>{};

      if (stopName != null) {
        body['stop_name'] = stopName.trim();
      }
      if (clearAddress) {
        body['address'] = null;
      } else if (address != null) {
        body['address'] = address.trim();
      }
      if (stopOrder != null) {
        body['stop_order'] = stopOrder;
      }
      if (pickupAvailable != null) {
        body['pickup_available'] = pickupAvailable;
      }
      if (dropAvailable != null) {
        body['drop_available'] = dropAvailable;
      }
      if (latitude != null) {
        body['latitude'] = latitude;
      }
      if (longitude != null) {
        body['longitude'] = longitude;
      }
      if (arrivalTime != null) {
        body['arrival_time'] = arrivalTime.trim();
      }
      if (status != null) {
        body['status'] = status.trim().toLowerCase();
      }

      final response = await _api.put(
        ApiConfig.adminRouteStop(routeId, stopId),
        body: body,
      );
      return _parseRouteStop(response);
    });
  }

  /// DELETE /admin/routes/{id}/stops/{stopId}
  Future<void> removeRouteStop(String routeId, String stopId) async {
    await _withAuth(() async {
      await _api.delete(ApiConfig.adminRouteStop(routeId, stopId));
    });
  }

  Future<T> _withAuth<T>(Future<T> Function() action) async {
    await _attachToken();

    try {
      return await action();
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

  String _withQuery(String url, Map<String, String>? queryParameters) {
    if (queryParameters == null || queryParameters.isEmpty) {
      return url;
    }
    return Uri.parse(url).replace(queryParameters: queryParameters).toString();
  }

  Map<String, dynamic> _unwrapEnvelope(dynamic response) {
    if (response is! Map<String, dynamic>) {
      throw const ApiException('Unexpected response from the server.');
    }
    return response;
  }

  dynamic _unwrapData(dynamic response) {
    final envelope = _unwrapEnvelope(response);
    if (envelope['data'] == null) {
      throw const ApiException('Unexpected response from the server.');
    }
    return envelope['data'];
  }

  Bus _parseBus(dynamic response) {
    final data = _unwrapData(response);
    if (data is! Map) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return Bus.fromJson(Map<String, dynamic>.from(data));
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  List<Bus> _parseBusList(dynamic response) {
    final data = _unwrapEnvelope(response)['data'];
    if (data is! List) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return data
          .map((item) => Bus.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    } catch (_) {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  Driver _parseDriver(dynamic response) {
    final data = _unwrapData(response);
    if (data is! Map) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return Driver.fromJson(Map<String, dynamic>.from(data));
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  DriverAssignmentResult _parseAssignment(dynamic response) {
    final envelope = _unwrapEnvelope(response);

    try {
      return DriverAssignmentResult.fromEnvelope(envelope);
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    } catch (_) {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  List<Driver> _parseDriverList(dynamic response) {
    final data = _unwrapEnvelope(response)['data'];
    if (data is! List) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return data
          .map(
            (item) => Driver.fromJson(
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

  BusRoute _parseRoute(dynamic response) {
    final data = _unwrapData(response);
    if (data is! Map) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return BusRoute.fromJson(Map<String, dynamic>.from(data));
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  List<BusRoute> _parseRouteList(dynamic response) {
    final data = _unwrapEnvelope(response)['data'];
    if (data is! List) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return data
          .map((item) => BusRoute.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    } catch (_) {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  RouteStop _parseRouteStop(dynamic response) {
    final data = _unwrapData(response);
    if (data is! Map) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return RouteStop.fromJson(Map<String, dynamic>.from(data));
    } on FormatException {
      throw const ApiException('Unexpected response from the server.');
    }
  }

  List<RouteStop> _parseRouteStopList(dynamic response) {
    final data = _unwrapEnvelope(response)['data'];
    if (data is! List) {
      throw const ApiException('Unexpected response from the server.');
    }

    try {
      return data
          .map((item) => RouteStop.fromJson(Map<String, dynamic>.from(item as Map)))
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
