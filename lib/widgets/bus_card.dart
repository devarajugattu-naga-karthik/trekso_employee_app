import 'package:material_ui/material_ui.dart';

import '../models/bus.dart';

/// Card displaying a bus record with its status, assigned driver and actions.
class BusCard extends StatelessWidget {
  const BusCard({
    super.key,
    required this.bus,
    required this.onEdit,
    required this.onDelete,
    this.onDeactivate,
  });

  final Bus bus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onDeactivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canDeactivate = onDeactivate != null &&
        bus.status.toLowerCase() != BusStatus.inactive.toLowerCase();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bus.registrationNumber,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (bus.busName != null && bus.busName!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          bus.busName!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _BusStatusChip(status: bus.status),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _BusInfo(
                    icon: Icons.event_seat_outlined,
                    label: 'Capacity',
                    value: '${bus.capacity} seats',
                  ),
                ),
                Expanded(
                  child: _BusInfo(
                    icon: Icons.person_outline,
                    label: 'Assigned Driver',
                    value: bus.assignedDriverName,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
                if (canDeactivate)
                  TextButton.icon(
                    onPressed: onDeactivate,
                    icon: const Icon(Icons.pause_circle_outline, size: 18),
                    label: const Text('Deactivate'),
                  ),
                TextButton.icon(
                  onPressed: onDelete,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BusInfo extends StatelessWidget {
  const _BusInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BusStatusChip extends StatelessWidget {
  const _BusStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsFor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.$1.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.$1.withValues(alpha: 0.45)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: colors.$2,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  (Color, Color) _colorsFor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return (Colors.green, const Color(0xFF1B5E20));
      case 'maintenance':
        return (Colors.orange, const Color(0xFFE65100));
      case 'inactive':
      default:
        return (Colors.grey, const Color(0xFF424242));
    }
  }
}
