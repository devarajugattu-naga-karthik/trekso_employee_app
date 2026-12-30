import 'bus.dart';
import 'driver.dart';

/// Result returned by the bus-driver assignment API.
class DriverAssignmentResult {
  const DriverAssignmentResult({
    required this.message,
    required this.busId,
    required this.assigned,
    this.driverId,
    this.bus,
    this.driver,
  });

  final String message;
  final String busId;
  final String? driverId;
  final bool assigned;
  final Bus? bus;
  final Driver? driver;

  factory DriverAssignmentResult.fromEnvelope(Map<String, dynamic> envelope) {
    final data = envelope['data'];
    if (data is! Map) {
      throw const FormatException('Assignment response data is missing.');
    }

    final dataMap = Map<String, dynamic>.from(data);
    final rawBusId = dataMap['bus_id'];
    if (rawBusId == null) {
      throw const FormatException('Assignment bus id is missing.');
    }

    Bus? bus;
    final rawBus = dataMap['bus'];
    if (rawBus is Map) {
      bus = Bus.fromJson(Map<String, dynamic>.from(rawBus));
    }

    Driver? driver;
    final rawDriver = dataMap['driver'];
    if (rawDriver is Map) {
      driver = Driver.fromJson(Map<String, dynamic>.from(rawDriver));
    }

    return DriverAssignmentResult(
      message: envelope['message']?.toString() ??
          'Driver assignment updated successfully.',
      busId: rawBusId.toString(),
      driverId: dataMap['driver_id']?.toString(),
      assigned: dataMap['assigned'] == true,
      bus: bus,
      driver: driver,
    );
  }
}
