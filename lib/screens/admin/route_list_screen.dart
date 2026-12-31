import 'package:material_ui/material_ui.dart';

import '../../models/bus_route.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../widgets/route_card.dart';
import 'add_route_screen.dart';
import 'edit_route_screen.dart';
import 'route_stops_screen.dart';

/// Admin route management screen: lists routes and supports adding, editing,
/// activating/deactivating and managing route stops through the Laravel API.
class RouteListScreen extends StatefulWidget {
  const RouteListScreen({super.key, this.service});

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<RouteListScreen> createState() => _RouteListScreenState();
}

class _RouteListScreenState extends State<RouteListScreen> {
  late final AdminManagementService _service;
  late final bool _ownsService;

  List<BusRoute>? _routes;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AdminManagementService();
    _loadRoutes();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _loadRoutes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final routes = await _service.fetchRoutes();
      if (!mounted) return;
      setState(() {
        _routes = routes;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to load routes. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load routes. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openAddRoute() async {
    final created = await Navigator.push<BusRoute>(
      context,
      MaterialPageRoute(
        builder: (_) => AddRouteScreen(service: _service),
      ),
    );

    if (created != null && mounted) {
      await _loadRoutes();
    }
  }

  Future<void> _openEditRoute(BusRoute route) async {
    final updated = await Navigator.push<BusRoute>(
      context,
      MaterialPageRoute(
        builder: (_) => EditRouteScreen(route: route, service: _service),
      ),
    );

    if (updated != null && mounted) {
      await _loadRoutes();
    }
  }

  Future<void> _openManageStops(BusRoute route) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => RouteStopsScreen(route: route, service: _service),
      ),
    );
  }

  Future<void> _toggleStatus(BusRoute route) async {
    final nextStatus =
        route.isActive ? RouteStatus.inactive : RouteStatus.active;

    try {
      await _service.updateRouteStatus(route.id, nextStatus);
      if (!mounted) return;
      _showSnackBar(
        nextStatus == RouteStatus.active
            ? 'Route activated successfully.'
            : 'Route deactivated successfully.',
        isError: false,
      );
      await _loadRoutes();
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(
        adminApiErrorMessage(
          error,
          fallback: 'Unable to update route status. Please try again.',
        ),
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Unable to update route status. Please try again.',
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
        title: const Text('Route Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadRoutes,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRoute,
        icon: const Icon(Icons.add),
        label: const Text('Add Route'),
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading && _routes == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading routes...'),
          ],
        ),
      );
    }

    final routes = _routes;
    if (routes == null) {
      return _buildErrorState(context);
    }

    if (routes.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadRoutes,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 80),
            Icon(
              Icons.route_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'No routes created yet.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap "Add Route" to create the first route.',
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
      onRefresh: _loadRoutes,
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
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          ...routes.map(
            (route) => RouteCard(
              route: route,
              onEdit: () => _openEditRoute(route),
              onManageStops: () => _openManageStops(route),
              onToggleStatus: () => _toggleStatus(route),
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
              'Unable to load routes.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loadRoutes,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
