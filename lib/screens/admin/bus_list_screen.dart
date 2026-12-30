import 'package:material_ui/material_ui.dart';

import '../../models/bus.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../widgets/bus_card.dart';
import 'add_bus_screen.dart';
import 'edit_bus_screen.dart';

/// Admin bus management screen: lists buses and supports adding, editing,
/// deactivating and deleting them through the Laravel API.
class BusListScreen extends StatefulWidget {
  const BusListScreen({super.key, this.service});

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends State<BusListScreen> {
  late final AdminManagementService _service;
  late final bool _ownsService;

  List<Bus>? _buses;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AdminManagementService();
    _loadBuses();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _loadBuses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final buses = await _service.fetchBuses();
      if (!mounted) return;
      setState(() {
        _buses = buses;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to load buses. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load buses. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddBus() async {
    final created = await Navigator.push<Bus>(
      context,
      MaterialPageRoute(
        builder: (_) => AddBusScreen(service: _service),
      ),
    );

    if (created != null && mounted) {
      await _loadBuses();
    }
  }

  Future<void> _openEditBus(Bus bus) async {
    final updated = await Navigator.push<Bus>(
      context,
      MaterialPageRoute(
        builder: (_) => EditBusScreen(bus: bus, service: _service),
      ),
    );

    if (updated != null && mounted) {
      await _loadBuses();
    }
  }

  Future<void> _deactivateBus(Bus bus) async {
    try {
      await _service.updateBus(bus.id, status: BusStatus.inactive);
      if (!mounted) return;
      _showSnackBar('Bus deactivated successfully.', isError: false);
      await _loadBuses();
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(
        adminApiErrorMessage(
          error,
          fallback: 'Unable to deactivate bus. Please try again.',
        ),
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Unable to deactivate bus. Please try again.',
        isError: true,
      );
    }
  }

  Future<void> _deleteBus(Bus bus) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Bus?'),
        content: Text(
          'Are you sure you want to delete ${bus.registrationNumber}? '
          'Buses with existing trips or an assigned driver cannot be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _service.deleteBus(bus.id);
      if (!mounted) return;
      _showSnackBar('Bus deleted successfully.', isError: false);
      await _loadBuses();
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(
        adminApiErrorMessage(
          error,
          fallback: 'Unable to delete bus. Please try again.',
        ),
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Unable to delete bus. Please try again.',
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
        title: const Text('Bus Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadBuses,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddBus,
        icon: const Icon(Icons.add),
        label: const Text('Add Bus'),
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading && _buses == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading buses...'),
          ],
        ),
      );
    }

    final buses = _buses;
    if (buses == null) {
      return _buildErrorState(context);
    }

    if (buses.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadBuses,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 80),
            Icon(
              Icons.directions_bus_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'No buses registered yet.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap "Add Bus" to register the first bus.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBuses,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color:
                            Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          ...buses.map(
            (bus) => BusCard(
              bus: bus,
              onEdit: () => _openEditBus(bus),
              onDelete: () => _deleteBus(bus),
              onDeactivate: () => _deactivateBus(bus),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 16),
            const Text(
              'Unable to load buses.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loadBuses,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
