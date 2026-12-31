import 'package:material_ui/material_ui.dart';

import '../../models/bus_route.dart';
import '../../models/route_stop.dart';
import '../../services/admin_management_service.dart';
import '../../services/api_service.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_text_field.dart';

/// Manage the ordered stops attached to a route.
class RouteStopsScreen extends StatefulWidget {
  const RouteStopsScreen({
    super.key,
    required this.route,
    this.service,
  });

  final BusRoute route;

  /// Injectable service for tests; production uses the default instance.
  final AdminManagementService? service;

  @override
  State<RouteStopsScreen> createState() => _RouteStopsScreenState();
}

class _RouteStopsScreenState extends State<RouteStopsScreen> {
  late final AdminManagementService _service;
  late final bool _ownsService;

  List<RouteStop>? _stops;
  bool _isLoading = true;
  String? _errorMessage;
  String? _movingStopId;

  static int _compareStops(RouteStop a, RouteStop b) {
    final byOrder = a.stopOrder.compareTo(b.stopOrder);
    if (byOrder != 0) return byOrder;

    final aId = int.tryParse(a.stopId);
    final bId = int.tryParse(b.stopId);
    if (aId != null && bId != null) return aId.compareTo(bId);
    return a.stopId.compareTo(b.stopId);
  }

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AdminManagementService();
    _loadStops();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _loadStops() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final stops = List<RouteStop>.from(
        await _service.fetchRouteStops(widget.route.id),
      )..sort(_compareStops);
      if (!mounted) return;
      setState(() {
        _stops = stops;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = adminApiErrorMessage(
          error,
          fallback: 'Unable to load route stops. Please try again.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load route stops. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  int get _nextOrder {
    final stops = _stops ?? const [];
    if (stops.isEmpty) return 1;
    var maxOrder = 0;
    for (final stop in stops) {
      if (stop.stopOrder > maxOrder) {
        maxOrder = stop.stopOrder;
      }
    }
    return maxOrder + 1;
  }

  Future<void> _openStopDialog({RouteStop? stop}) async {
    final result = await showDialog<_RouteStopFormData>(
      context: context,
      builder: (_) => _RouteStopDialog(
        stop: stop,
        initialOrder: stop?.stopOrder ?? _nextOrder,
      ),
    );

    if (result == null || !mounted) return;

    try {
      if (stop == null) {
        await _service.addRouteStop(
          widget.route.id,
          stopName: result.stopName,
          address: result.address,
          stopOrder: result.stopOrder,
          pickupAvailable: result.pickupAvailable,
          dropAvailable: result.dropAvailable,
        );
        if (!mounted) return;
        _showSnackBar('Stop added successfully.', isError: false);
      } else {
        await _service.updateRouteStop(
          widget.route.id,
          stop.stopId,
          stopName: result.stopName,
          address: result.address,
          clearAddress: result.address == null || result.address!.isEmpty,
          stopOrder: result.stopOrder,
          pickupAvailable: result.pickupAvailable,
          dropAvailable: result.dropAvailable,
        );
        if (!mounted) return;
        _showSnackBar('Route stop updated successfully.', isError: false);
      }
      await _loadStops();
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(
        adminApiErrorMessage(
          error,
          fallback: 'Unable to save stop. Please try again.',
        ),
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Unable to save stop. Please try again.',
        isError: true,
      );
    }
  }

  Future<void> _moveStop(RouteStop stop, int direction) async {
    if (_movingStopId != null) return;

    final stops = _stops;
    if (stops == null) return;

    final index = stops.indexWhere((item) => item.stopId == stop.stopId);
    final targetIndex = index + direction;
    if (index < 0 || targetIndex < 0 || targetIndex >= stops.length) return;

    final targetOrder = stops[targetIndex].stopOrder;

    setState(() {
      _movingStopId = stop.stopId;
    });

    try {
      await _service.updateRouteStop(
        widget.route.id,
        stop.stopId,
        stopOrder: targetOrder,
      );
      if (!mounted) return;
      _showSnackBar(
        direction < 0
            ? '${stop.stopName} moved up.'
            : '${stop.stopName} moved down.',
        isError: false,
      );
      await _loadStops();
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(
        adminApiErrorMessage(
          error,
          fallback: 'Unable to reorder stops. Please try again.',
        ),
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Unable to reorder stops. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _movingStopId = null;
        });
      }
    }
  }

  Future<void> _removeStop(RouteStop stop) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Stop?'),
        content: Text(
          'Remove "${stop.stopName}" from ${widget.route.routeCode}? '
          'Remaining stops will be renumbered automatically.',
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
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _service.removeRouteStop(widget.route.id, stop.stopId);
      if (!mounted) return;
      _showSnackBar('Stop removed successfully.', isError: false);
      await _loadStops();
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(
        adminApiErrorMessage(
          error,
          fallback: 'Unable to remove stop. Please try again.',
        ),
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Unable to remove stop. Please try again.',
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
        title: const Text('Manage Stops'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadStops,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openStopDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Stop'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.route.routeName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${widget.route.routeCode}  •  '
                    '${widget.route.startLocation} → ${widget.route.endLocation}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading && _stops == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading stops...'),
          ],
        ),
      );
    }

    final stops = _stops;
    if (stops == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56),
              const SizedBox(height: 16),
              const Text('Unable to load route stops.', textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                _errorMessage ?? 'Please try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _loadStops,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (stops.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadStops,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 60),
            Icon(
              Icons.signpost_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'No stops added to this route yet.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap "Add Stop" to add the first stop.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadStops,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: stops.length,
        itemBuilder: (context, index) {
          final stop = stops[index];
          final isMoving = _movingStopId == stop.stopId;
          final canReorder = _movingStopId == null;
          return _RouteStopCard(
            stop: stop,
            isMoving: isMoving,
            onMoveUp: canReorder && index > 0
                ? () => _moveStop(stop, -1)
                : null,
            onMoveDown: canReorder && index < stops.length - 1
                ? () => _moveStop(stop, 1)
                : null,
            onEdit: _movingStopId == null
                ? () => _openStopDialog(stop: stop)
                : null,
            onRemove: _movingStopId == null
                ? () => _removeStop(stop)
                : null,
          );
        },
      ),
    );
  }
}

class _RouteStopCard extends StatelessWidget {
  const _RouteStopCard({
    required this.stop,
    required this.isMoving,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onEdit,
    required this.onRemove,
  });

  final RouteStop stop;
  final bool isMoving;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  child: isMoving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          '${stop.stopOrder}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stop.stopName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (stop.address == null || stop.address!.isEmpty)
                            ? 'No address provided'
                            : stop.address!,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _AvailabilityChip(
                  label: 'Pickup',
                  available: stop.pickupAvailable,
                ),
                _AvailabilityChip(
                  label: 'Drop',
                  available: stop.dropAvailable,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  onPressed: onMoveUp,
                  icon: const Icon(Icons.arrow_upward),
                  tooltip: 'Move Up',
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: onMoveDown,
                  icon: const Icon(Icons.arrow_downward),
                  tooltip: 'Move Down',
                  visualDensity: VisualDensity.compact,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: onRemove,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Remove'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailabilityChip extends StatelessWidget {
  const _AvailabilityChip({
    required this.label,
    required this.available,
  });

  final String label;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final color = available ? Colors.green : Colors.grey;
    final textColor =
        available ? const Color(0xFF1B5E20) : const Color(0xFF424242);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        '$label: ${available ? 'Yes' : 'No'}',
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _RouteStopFormData {
  const _RouteStopFormData({
    required this.stopName,
    required this.address,
    required this.stopOrder,
    required this.pickupAvailable,
    required this.dropAvailable,
  });

  final String stopName;
  final String? address;
  final int stopOrder;
  final bool pickupAvailable;
  final bool dropAvailable;
}

class _RouteStopDialog extends StatefulWidget {
  const _RouteStopDialog({
    this.stop,
    required this.initialOrder,
  });

  final RouteStop? stop;
  final int initialOrder;

  @override
  State<_RouteStopDialog> createState() => _RouteStopDialogState();
}

class _RouteStopDialogState extends State<_RouteStopDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _orderController;

  late bool _pickupAvailable;
  late bool _dropAvailable;

  @override
  void initState() {
    super.initState();
    final stop = widget.stop;
    _nameController = TextEditingController(text: stop?.stopName ?? '');
    _addressController = TextEditingController(text: stop?.address ?? '');
    _orderController =
        TextEditingController(text: '${stop?.stopOrder ?? widget.initialOrder}');
    _pickupAvailable = stop?.pickupAvailable ?? true;
    _dropAvailable = stop?.dropAvailable ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final address = _addressController.text.trim();

    Navigator.pop(
      context,
      _RouteStopFormData(
        stopName: _nameController.text.trim(),
        address: address.isEmpty ? null : address,
        stopOrder: int.parse(_orderController.text.trim()),
        pickupAvailable: _pickupAvailable,
        dropAvailable: _dropAvailable,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.stop != null;

    return AlertDialog(
      title: Text(isEdit ? 'Edit Stop' : 'Add Stop'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                label: 'Stop Name',
                hint: 'e.g. Benz Circle',
                prefixIcon: Icons.signpost_outlined,
                controller: _nameController,
                textInputAction: TextInputAction.next,
                validator: Validators.validateStopName,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Address / Location',
                hint: 'Optional address',
                prefixIcon: Icons.location_on_outlined,
                controller: _addressController,
                textInputAction: TextInputAction.next,
                validator: Validators.validateStopAddress,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Stop Order',
                hint: 'Positive number',
                prefixIcon: Icons.format_list_numbered,
                controller: _orderController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: Validators.validateStopOrder,
              ),
              const SizedBox(height: 16),
              Text(
                'Pickup & Drop Points',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Select whether this stop is used for boarding, alighting, or both.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.person_pin_circle_outlined),
                title: const Text('Pickup Point'),
                subtitle: const Text('Passengers can board here'),
                value: _pickupAvailable,
                onChanged: (value) {
                  setState(() {
                    _pickupAvailable = value;
                  });
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.pin_drop_outlined),
                title: const Text('Drop Point'),
                subtitle: const Text('Passengers can alight here'),
                value: _dropAvailable,
                onChanged: (value) {
                  setState(() {
                    _dropAvailable = value;
                  });
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEdit ? 'Save Changes' : 'Add Stop'),
        ),
      ],
    );
  }
}
