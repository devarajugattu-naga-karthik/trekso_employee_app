/// A stop attached to an active employee route (`GET /employee/routes`).
class EmployeeRouteStop {
  const EmployeeRouteStop({
    required this.id,
    required this.stopName,
    required this.stopOrder,
    required this.isPickupPoint,
    required this.isDropPoint,
    this.address,
    this.arrivalTime,
  });

  final String id;
  final String stopName;
  final String? address;
  final int stopOrder;
  final bool isPickupPoint;
  final bool isDropPoint;
  final String? arrivalTime;

  factory EmployeeRouteStop.fromJson(Map<String, dynamic> json) {
    return EmployeeRouteStop(
      id: (json['id'] ?? json['stop_id'] ?? '').toString(),
      stopName: (json['stop_name'] ?? '').toString().trim(),
      address: _nullableString(json['address']),
      stopOrder: int.tryParse(json['stop_order']?.toString() ?? '') ??
          int.tryParse(json['sequence']?.toString() ?? '') ??
          0,
      isPickupPoint: _parseBool(
        json['is_pickup_point'] ?? json['pickup_available'],
        fallback: true,
      ),
      isDropPoint: _parseBool(
        json['is_drop_point'] ?? json['drop_available'],
        fallback: true,
      ),
      arrivalTime: _nullableString(json['arrival_time']),
    );
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static bool _parseBool(dynamic value, {required bool fallback}) {
    if (value == null) return fallback;
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value.toString().trim().toLowerCase();
    if (['true', '1', 'yes', 'y', 'on'].contains(text)) return true;
    if (['false', '0', 'no', 'n', 'off'].contains(text)) return false;
    return fallback;
  }
}

/// An active route with its ordered stops returned by `GET /employee/routes`.
class EmployeeRoute {
  const EmployeeRoute({
    required this.id,
    required this.routeName,
    required this.routeCode,
    required this.startLocation,
    required this.endLocation,
    required this.status,
    required this.stops,
    this.description,
    this.estimatedDuration,
  });

  final String id;
  final String routeName;
  final String routeCode;
  final String startLocation;
  final String endLocation;
  final String status;
  final String? description;
  final int? estimatedDuration;
  final List<EmployeeRouteStop> stops;

  factory EmployeeRoute.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId == null) {
      throw const FormatException('Route id is missing.');
    }

    final rawStops = json['stops'];
    final stops = <EmployeeRouteStop>[];
    if (rawStops is List) {
      for (final item in rawStops) {
        if (item is Map) {
          stops.add(
            EmployeeRouteStop.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return EmployeeRoute(
      id: rawId.toString(),
      routeName: (json['route_name'] ?? '').toString().trim(),
      routeCode: (json['route_code'] ?? '').toString().trim(),
      startLocation: _stringOrEmpty(
        json['start_location'] ?? json['starting_point'],
      ),
      endLocation: _stringOrEmpty(
        json['end_location'] ?? json['destination'],
      ),
      description: _nullableString(json['description']),
      estimatedDuration: int.tryParse(
        json['estimated_duration']?.toString() ?? '',
      ),
      status: _normalizeStatus(json['status']),
      stops: stops,
    );
  }

  bool get isActive => status.toLowerCase() == 'active';

  /// Stops sorted by their sequence order (stop ID as a stable tie-breaker).
  List<EmployeeRouteStop> get orderedStops {
    final sorted = List<EmployeeRouteStop>.from(stops);
    sorted.sort((a, b) {
      final byOrder = a.stopOrder.compareTo(b.stopOrder);
      if (byOrder != 0) return byOrder;
      final aId = int.tryParse(a.id);
      final bId = int.tryParse(b.id);
      if (aId != null && bId != null) return aId.compareTo(bId);
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  static String _stringOrEmpty(dynamic value) => value?.toString().trim() ?? '';

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static String _normalizeStatus(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return 'active';
    final lower = raw.toLowerCase();
    if (lower == 'inactive') return 'Inactive';
    if (lower == 'active') return 'Active';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}
