/// A stop as attached to a route (`route_stops` + `stops`).
class RouteStop {
  const RouteStop({
    required this.id,
    required this.routeStopId,
    required this.routeId,
    required this.stopId,
    required this.stopName,
    required this.stopOrder,
    required this.pickupAvailable,
    required this.dropAvailable,
    this.address,
    this.latitude,
    this.longitude,
    this.arrivalTime,
    this.status,
  });

  /// Stop id (same as [stopId]); also matches the `{stopId}` API path value.
  final String id;
  final String routeStopId;
  final String routeId;
  final String stopId;
  final String stopName;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int stopOrder;
  final bool pickupAvailable;
  final bool dropAvailable;
  final String? arrivalTime;
  final String? status;

  factory RouteStop.fromJson(Map<String, dynamic> json) {
    final rawId = json['stop_id'] ?? json['id'];
    if (rawId == null) {
      throw const FormatException('Stop id is missing.');
    }

    final stopId = rawId.toString();

    return RouteStop(
      id: stopId,
      routeStopId: (json['route_stop_id'] ?? rawId).toString(),
      routeId: (json['route_id'] ?? '').toString(),
      stopId: stopId,
      stopName: (json['stop_name'] ?? '').toString().trim(),
      address: _nullableString(json['address'] ?? json['location']),
      latitude: _nullableDouble(json['latitude']),
      longitude: _nullableDouble(json['longitude']),
      stopOrder: int.tryParse(json['stop_order']?.toString() ?? '') ??
          int.tryParse(json['sequence']?.toString() ?? '') ??
          0,
      pickupAvailable: _parseBool(json['pickup_available'], fallback: true),
      dropAvailable: _parseBool(json['drop_available'], fallback: true),
      arrivalTime: _nullableString(json['arrival_time']),
      status: _nullableString(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'route_stop_id': routeStopId,
      'route_id': routeId,
      'stop_id': stopId,
      'stop_name': stopName,
      'address': address,
      'location': address,
      'latitude': latitude,
      'longitude': longitude,
      'stop_order': stopOrder,
      'sequence': stopOrder,
      'pickup_available': pickupAvailable,
      'drop_available': dropAvailable,
      'arrival_time': arrivalTime,
      'status': status,
    };
  }

  RouteStop copyWith({
    String? id,
    String? routeStopId,
    String? routeId,
    String? stopId,
    String? stopName,
    String? address,
    bool clearAddress = false,
    double? latitude,
    double? longitude,
    int? stopOrder,
    bool? pickupAvailable,
    bool? dropAvailable,
    String? arrivalTime,
    String? status,
  }) {
    return RouteStop(
      id: id ?? this.id,
      routeStopId: routeStopId ?? this.routeStopId,
      routeId: routeId ?? this.routeId,
      stopId: stopId ?? this.stopId,
      stopName: stopName ?? this.stopName,
      address: clearAddress ? null : (address ?? this.address),
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      stopOrder: stopOrder ?? this.stopOrder,
      pickupAvailable: pickupAvailable ?? this.pickupAvailable,
      dropAvailable: dropAvailable ?? this.dropAvailable,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      status: status ?? this.status,
    );
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double? _nullableDouble(dynamic value) {
    if (value == null) return null;
    return double.tryParse(value.toString());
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
