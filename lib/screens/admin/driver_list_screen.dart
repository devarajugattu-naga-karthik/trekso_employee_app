import 'package:material_ui/material_ui.dart';

import '../../models/driver.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../widgets/driver_card.dart';
import '../../widgets/form_error_banner.dart';
import 'add_driver_screen.dart';
import 'driver_details_screen.dart';
import 'edit_driver_screen.dart';

/// Admin driver management screen: lists drivers and supports viewing,
/// adding, editing and deactivating them through the Laravel API.
class DriverListScreen extends StatefulWidget {
  const DriverListScreen({super.key, this.service});

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<DriverListScreen> createState() => _DriverListScreenState();
}

class _DriverListScreenState extends State<DriverListScreen> {
  late final AdminManagementService _service;
  late final bool _ownsService;

  List<Driver>? _drivers;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AdminManagementService();
    _loadDrivers();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDrivers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final drivers = await _service.fetchDrivers();
      if (!mounted) return;
      setState(() {
        _drivers = drivers;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to load drivers. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load drivers. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddDriver() async {
    final created = await Navigator.push<Driver>(
      context,
      MaterialPageRoute(
        builder: (_) => AddDriverScreen(service: _service),
      ),
    );

    if (created != null && mounted) {
      await _loadDrivers();
    }
  }

  Future<void> _openDriverDetails(Driver driver) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => DriverDetailsScreen(
          driver: driver,
          service: _service,
        ),
      ),
    );

    if (mounted) {
      await _loadDrivers();
    }
  }

  Future<void> _openEditDriver(Driver driver) async {
    final updated = await Navigator.push<Driver>(
      context,
      MaterialPageRoute(
        builder: (_) => EditDriverScreen(
          driver: driver,
          service: _service,
        ),
      ),
    );

    if (updated != null && mounted) {
      await _loadDrivers();
    }
  }

  Future<void> _deactivateDriver(Driver driver) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Deactivate Driver?'),
        content: Text(
          'Are you sure you want to deactivate ${driver.name}? '
          'The driver will no longer be available for new assignments.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _service.updateDriver(driver.id, status: DriverStatus.inactive);
      if (!mounted) return;
      _showSnackBar('Driver deactivated successfully.', isError: false);
      await _loadDrivers();
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(
        adminApiErrorMessage(
          error,
          fallback: 'Unable to deactivate driver. Please try again.',
        ),
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Unable to deactivate driver. Please try again.',
        isError: true,
      );
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadDrivers,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDriver,
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Add Driver'),
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading && _drivers == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading drivers...'),
          ],
        ),
      );
    }

    final drivers = _drivers;
    if (drivers == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56),
              const SizedBox(height: 16),
              const Text(
                'Unable to load drivers.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage ?? 'Please try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _loadDrivers,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (drivers.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadDrivers,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 80),
            Icon(
              Icons.person_search_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'No drivers registered yet.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap "Add Driver" to register the first driver.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDrivers,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          if (_errorMessage != null) ...[
            FormErrorBanner(message: _errorMessage!),
            const SizedBox(height: 8),
          ],
          ...drivers.map(
            (driver) => DriverCard(
              driver: driver,
              onView: () => _openDriverDetails(driver),
              onEdit: () => _openEditDriver(driver),
              onDeactivate: () => _deactivateDriver(driver),
            ),
          ),
        ],
      ),
    );
  }
}
