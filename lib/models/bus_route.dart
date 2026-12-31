/// Route status values supported by the backend (`routes.status`).
class RouteStatus {
  RouteStatus._();

  static const String active = 'Active';
  static const String inactive = 'Inactive';

  static const List<String> values = [active, inactive];
}

/// Route record returned by the admin route management API.
class BusRoute {
  const BusRoute({
    required this.id,
    required this.routeName,
    required this.routeCode,
    required this.startLocation,
    required this.endLocation,
    required this.status,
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

  factory BusRoute.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId == null) {
      throw const FormatException('Route id is missing.');
    }

    return BusRoute(
      id: rawId.toString(),
      routeName: _stringOrEmpty(json['route_name']),
      routeCode: _stringOrEmpty(json['route_code']),
      startLocation: _stringOrEmpty(
        json['start_location'] ?? json['starting_point'],
      ),
      endLocation: _stringOrEmpty(
        json['end_location'] ?? json['destination'],
      ),
      status: _normalizeStatus(json['status']),
      description: _nullableString(json['description']),
      estimatedDuration: _nullableInt(json['estimated_duration']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'route_name': routeName,
      'route_code': routeCode,
      'start_location': startLocation,
      'end_location': endLocation,
      'description': description,
      'estimated_duration': estimatedDuration,
      'status': status,
    };
  }

  bool get isActive => status.toLowerCase() == RouteStatus.active.toLowerCase();

  BusRoute copyWith({
    String? id,
    String? routeName,
    String? routeCode,
    String? startLocation,
    String? endLocation,
    String? status,
    String? description,
    bool clearDescription = false,
    int? estimatedDuration,
    bool clearEstimatedDuration = false,
  }) {
    return BusRoute(
      id: id ?? this.id,
      routeName: routeName ?? this.routeName,
      routeCode: routeCode ?? this.routeCode,
      startLocation: startLocation ?? this.startLocation,
      endLocation: endLocation ?? this.endLocation,
      status: status ?? this.status,
      description: clearDescription ? null : (description ?? this.description),
      estimatedDuration: clearEstimatedDuration
          ? null
          : (estimatedDuration ?? this.estimatedDuration),
    );
  }

  static String _stringOrEmpty(dynamic value) => value?.toString().trim() ?? '';

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? _nullableInt(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  static String _normalizeStatus(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return RouteStatus.active;
    final lower = raw.toLowerCase();
    if (lower == 'inactive') return RouteStatus.inactive;
    if (lower == 'active') return RouteStatus.active;
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}
