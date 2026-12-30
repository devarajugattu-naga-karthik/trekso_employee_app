import 'package:material_ui/material_ui.dart';

import '../models/driver.dart';

/// Card displaying a driver record with status, assigned bus and actions.
class DriverCard extends StatelessWidget {
  const DriverCard({
    super.key,
    required this.driver,
    this.onView,
    this.onEdit,
    this.onDeactivate,
  });

  final Driver driver;
  final VoidCallback? onView;
  final VoidCallback? onEdit;
  final VoidCallback? onDeactivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isInactive =
        driver.status.toLowerCase() == DriverStatus.inactive.toLowerCase();
    final canDeactivate = onDeactivate != null && !isInactive;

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
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driver.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        driver.driverCode,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _DriverStatusChip(status: driver.status),
              ],
            ),
            const SizedBox(height: 12),
            _DriverInfoRow(
              icon: Icons.phone_outlined,
              text: driver.phone.isEmpty ? 'Not provided' : driver.phone,
            ),
            const SizedBox(height: 6),
            _DriverInfoRow(
              icon: Icons.email_outlined,
              text: driver.email.isEmpty ? 'Not provided' : driver.email,
            ),
            const SizedBox(height: 6),
            _DriverInfoRow(
              icon: Icons.directions_bus_outlined,
              text: 'Assigned Bus: ${driver.assignedBusLabel}',
            ),
            if (onView != null || onEdit != null || canDeactivate) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                alignment: WrapAlignment.end,
                children: [
                  if (onView != null)
                    TextButton.icon(
                      onPressed: onView,
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text('View'),
                    ),
                  if (onEdit != null)
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                    ),
                  if (canDeactivate)
                    TextButton.icon(
                      onPressed: onDeactivate,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.orange.shade800,
                      ),
                      icon: const Icon(
                        Icons.pause_circle_outline,
                        size: 18,
                      ),
                      label: const Text('Deactivate'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DriverInfoRow extends StatelessWidget {
  const _DriverInfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _DriverStatusChip extends StatelessWidget {
  const _DriverStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final color = normalized == 'available'
        ? Colors.green
        : normalized == 'assigned'
            ? Colors.blue
            : Colors.grey;
    final textColor = normalized == 'available'
        ? const Color(0xFF1B5E20)
        : normalized == 'assigned'
            ? const Color(0xFF0D47A1)
            : const Color(0xFF424242);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
