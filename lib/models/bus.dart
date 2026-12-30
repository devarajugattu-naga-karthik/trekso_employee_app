import 'driver.dart';

/// Bus status values supported by the backend (`buses.status`).
class BusStatus {
  BusStatus._();

  static const String active = 'Active';
  static const String inactive = 'Inactive';
  static const String maintenance = 'Maintenance';

  static const List<String> values = [active, inactive, maintenance];
}

/// Bus record returned by the admin bus management API.
class Bus {
  const Bus({
    required this.id,
    required this.registrationNumber,
    required this.capacity,
    required this.status,
    this.busName,
    this.busType,
    this.driverId,
    this.driver,
  });

  final String id;
  final String registrationNumber;
  final int capacity;
  final String status;
  final String? busName;
  final String? busType;
  final String? driverId;
  final Driver? driver;

  factory Bus.fromJson(Map<String, dynamic> json) {
    final vendorDriver = json['driver'];

    Driver? driver;
    if (vendorDriver is Map) {
      driver = Driver.fromJson(Map<String, dynamic>.from(vendorDriver));
    }

    final rawId = json['id'];
    if (rawId == null) {
      throw const FormatException('Bus id is missing.');
    }

    final rawRegistration =
        json['registration_number'] ?? json['bus_number'];

    return Bus(
      id: rawId.toString(),
      registrationNumber: rawRegistration?.toString() ?? '',
      capacity: int.tryParse(json['capacity']?.toString() ?? '') ?? 0,
      status: _normalizeStatus(json['status']),
      busName: _nullableString(json['bus_name']),
      busType: _nullableString(json['bus_type']),
      driverId: json['driver_id']?.toString(),
      driver: driver,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'registration_number': registrationNumber,
      'bus_number': registrationNumber,
      'bus_name': busName,
      'capacity': capacity,
      'bus_type': busType,
      'status': status,
      'driver_id': driverId,
      'driver': driver?.toJson(),
    };
  }

  static String _normalizeStatus(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return BusStatus.active;
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  String get displayTitle =>
      (busName != null && busName!.isNotEmpty)
          ? '$registrationNumber - $busName'
          : registrationNumber;

  String get assignedDriverName =>
      driver?.name.trim().isNotEmpty == true ? driver!.name : 'Not assigned';

  Bus copyWith({
    String? id,
    String? registrationNumber,
    int? capacity,
    String? status,
    String? busName,
    String? busType,
    String? driverId,
    Driver? driver,
    bool clearDriver = false,
  }) {
    return Bus(
      id: id ?? this.id,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      capacity: capacity ?? this.capacity,
      status: status ?? this.status,
      busName: busName ?? this.busName,
      busType: busType ?? this.busType,
      driverId: driverId ?? this.driverId,
      driver: clearDriver ? null : (driver ?? this.driver),
    );
  }
}
