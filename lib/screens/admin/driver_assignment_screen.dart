import 'package:material_ui/material_ui.dart';

import '../../models/bus.dart';
import '../../models/driver.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../widgets/form_error_banner.dart';

/// Admin screen for assigning an available driver to an active bus.
class DriverAssignmentScreen extends StatefulWidget {
  const DriverAssignmentScreen({super.key, this.service});

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<DriverAssignmentScreen> createState() => _DriverAssignmentScreenState();
}

class _DriverAssignmentScreenState extends State<DriverAssignmentScreen> {
  late final AdminManagementService _service;
  late final bool _ownsService;

  List<Bus>? _buses;
  List<Driver>? _drivers;
  String? _selectedBusId;
  String? _selectedDriverId;

  bool _isLoading = true;
  bool _isAssigning = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AdminManagementService();
    _loadData(resetDriverSelection: true);
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Bus? get _selectedBus {
    final id = _selectedBusId;
    if (id == null) return null;
    for (final bus in _buses ?? const <Bus>[]) {
      if (bus.id == id) return bus;
    }
    return null;
  }

  Driver? get _selectedDriver {
    final id = _selectedDriverId;
    if (id == null) return null;
    for (final driver in _drivers ?? const <Driver>[]) {
      if (driver.id == id) return driver;
    }
    return null;
  }

  bool get _canAssign =>
      !_isLoading &&
      !_isAssigning &&
      _selectedBus != null &&
      _selectedDriver != null;

  Future<void> _loadData({bool resetDriverSelection = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        _service.fetchBuses(status: 'active'),
        _service.fetchDrivers(status: 'available'),
      ]);

      final buses = results[0] as List<Bus>;
      final drivers = results[1] as List<Driver>;

      if (!mounted) return;
      setState(() {
        _buses = buses;
        _drivers = drivers;

        if (_selectedBusId != null &&
            !buses.any((bus) => bus.id == _selectedBusId)) {
          _selectedBusId = null;
        }

        if (resetDriverSelection ||
            (_selectedDriverId != null &&
                !drivers.any((driver) => driver.id == _selectedDriverId))) {
          _selectedDriverId = null;
        }
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to load buses and drivers. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load buses and drivers. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _assignDriver() async {
    final bus = _selectedBus;
    final driver = _selectedDriver;

    if (bus == null || driver == null || _isAssigning) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isAssigning = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final result = await _service.assignDriver(
        busId: bus.id,
        driverId: driver.id,
      );

      if (!mounted) return;

      setState(() {
        _successMessage = result.message;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.green,
        ),
      );

      // Reload active buses and available drivers so the screen reflects
      // the new assignment immediately.
      await _loadData(resetDriverSelection: true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to assign driver. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to assign driver. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAssigning = false;
        });
      }
    }
  }

  void _clearFeedback() {
    if (_errorMessage != null || _successMessage != null) {
      setState(() {
        _errorMessage = null;
        _successMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Assignment'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _isLoading || _isAssigning
                ? null
                : () => _loadData(resetDriverSelection: true),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading && _buses == null && _drivers == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading buses and drivers...'),
          ],
        ),
      );
    }

    if (_buses == null || _drivers == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56),
              const SizedBox(height: 16),
              const Text(
                'Unable to load buses and drivers.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage ?? 'Please try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => _loadData(resetDriverSelection: true),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final buses = _buses!;
    final drivers = _drivers!;
    final selectedBus = _selectedBus;
    final selectedDriver = _selectedDriver;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => _loadData(resetDriverSelection: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'BUS AND DRIVER ASSIGNMENT',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Assign an available driver to an active bus.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (_successMessage != null) ...[
            Container(
              key: const Key('assignment-success-banner'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Assignment Response',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(_successMessage!),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_errorMessage != null) ...[
            FormErrorBanner(message: _errorMessage!),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey('assignment-bus-${_selectedBusId ?? 'none'}'),
                    initialValue: _selectedBusId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Bus',
                      prefixIcon: Icon(Icons.directions_bus_outlined),
                    ),
                    hint: const Text('Choose an active bus'),
                    items: buses
                        .map(
                          (bus) => DropdownMenuItem<String>(
                            value: bus.id,
                            child: Text(
                              _busLabel(bus),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _isAssigning
                        ? null
                        : (value) {
                            _clearFeedback();
                            setState(() {
                              _selectedBusId = value;
                            });
                          },
                  ),
                  if (buses.isEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'No active buses available.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Bus Capacity',
                      prefixIcon: Icon(Icons.event_seat_outlined),
                    ),
                    child: Text(
                      selectedBus == null
                          ? 'Select a bus'
                          : _capacityLabel(selectedBus.capacity),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    key: ValueKey(
                      'assignment-driver-${_selectedDriverId ?? 'none'}',
                    ),
                    initialValue: _selectedDriverId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Driver',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    hint: const Text('Choose an available driver'),
                    items: drivers
                        .map(
                          (driver) => DropdownMenuItem<String>(
                            value: driver.id,
                            child: Text(
                              _driverLabel(driver),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _isAssigning
                        ? null
                        : (value) {
                            _clearFeedback();
                            setState(() {
                              _selectedDriverId = value;
                            });
                          },
                  ),
                  if (drivers.isEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'No available drivers found.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Current Status',
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                    child: Text(
                      selectedDriver == null
                          ? 'Select a driver'
                          : selectedDriver.status,
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    key: const Key('assign-driver-button'),
                    onPressed: _canAssign ? _assignDriver : null,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: _isAssigning
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('Assigning...'),
                            ],
                          )
                        : const Text('Assign Driver'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildCurrentAssignment(context, selectedBus, selectedDriver),
        ],
      ),
    );
  }

  Widget _buildCurrentAssignment(
    BuildContext context,
    Bus? selectedBus,
    Driver? selectedDriver,
  ) {
    final theme = Theme.of(context);
    final currentDriver = selectedBus?.driver;
    final willReplace = currentDriver != null && selectedDriver != null;

    return Card(
      key: const Key('current-assignment-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.assignment_ind_outlined,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Current Assignment',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (selectedBus == null)
              const Text('Select a bus to view its current assignment.')
            else if (currentDriver == null)
              Text(
                'No driver is currently assigned to '
                '${selectedBus.registrationNumber}.',
              )
            else ...[
              Text(
                '${selectedBus.registrationNumber} is assigned to '
                '${currentDriver.name}.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              _AssignmentDetailRow(
                label: 'Driver Name',
                value: currentDriver.name,
              ),
              _AssignmentDetailRow(
                label: 'Driver Code',
                value: currentDriver.driverCode,
              ),
              _AssignmentDetailRow(
                label: 'Phone Number',
                value: currentDriver.phone,
              ),
              _AssignmentDetailRow(
                label: 'Status',
                value: currentDriver.status,
              ),
            ],
            if (willReplace) ...[
              const SizedBox(height: 10),
              Text(
                'Assigning ${selectedDriver.name} will replace the current '
                'driver assignment.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _busLabel(Bus bus) {
    final name = bus.busName;
    if (name != null && name.trim().isNotEmpty) {
      return '${bus.registrationNumber} - ${name.trim()}';
    }
    return bus.registrationNumber;
  }

  static String _driverLabel(Driver driver) {
    if (driver.driverCode.trim().isEmpty) {
      return driver.name;
    }
    return '${driver.name} - ${driver.driverCode}';
  }

  static String _capacityLabel(int capacity) {
    return capacity == 1 ? '1 Seat' : '$capacity Seats';
  }
}

class _AssignmentDetailRow extends StatelessWidget {
  const _AssignmentDetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayValue = value.trim().isEmpty ? 'Not provided' : value;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              displayValue,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
