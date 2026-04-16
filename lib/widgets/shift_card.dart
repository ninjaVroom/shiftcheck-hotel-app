import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/shift.dart';

enum ShiftCardVariant { compact, expanded }

const _shiftTypeColors = {
  ShiftType.morning: Color(0xFFF59E0B),
  ShiftType.afternoon: Color(0xFF3B82F6),
  ShiftType.evening: Color(0xFF8B5CF6),
  ShiftType.night: Color(0xFF1E3A5F),
};

const _shiftTypeLabels = {
  ShiftType.morning: 'Morning',
  ShiftType.afternoon: 'Afternoon',
  ShiftType.evening: 'Evening',
  ShiftType.night: 'Night',
};

class ShiftCard extends StatelessWidget {
  const ShiftCard({
    super.key,
    required this.shift,
    this.variant = ShiftCardVariant.expanded,
    this.onTap,
  });

  final Shift shift;
  final ShiftCardVariant variant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return variant == ShiftCardVariant.compact
        ? _CompactCard(shift: shift, onTap: onTap)
        : _ExpandedCard(shift: shift, onTap: onTap);
  }
}

class _CompactCard extends StatelessWidget {
  const _CompactCard({required this.shift, this.onTap});
  final Shift shift;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeColor = _shiftTypeColors[shift.type] ?? theme.colorScheme.primary;
    final dateStr = DateFormat('EEE, MMM d').format(shift.date);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: typeColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shift.timeRange,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$dateStr · ${shift.department}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _TypeChip(type: shift.type, color: typeColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpandedCard extends StatelessWidget {
  const _ExpandedCard({required this.shift, this.onTap});
  final Shift shift;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeColor = _shiftTypeColors[shift.type] ?? theme.colorScheme.primary;
    final dateStr = DateFormat('EEEE, MMMM d').format(shift.date);
    final isCancelled = shift.status == ShiftStatus.cancelled;
    final isPast = shift.status == ShiftStatus.completed || isCancelled;

    return Opacity(
      opacity: isCancelled ? 0.55 : 1.0,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shift.timeRange,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            dateStr,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _StatusChip(status: shift.status),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      shift.department,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _TypeChip(type: shift.type, color: typeColor),
                    if (isPast && shift.hoursWorked != null) ...[
                      const Spacer(),
                      Icon(
                        Icons.schedule,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${shift.hoursWorked!.toStringAsFixed(1)}h worked',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
                if (shift.status == ShiftStatus.active) ...[
                  const SizedBox(height: 12),
                  _ActiveProgressBar(shift: shift),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveProgressBar extends StatelessWidget {
  const _ActiveProgressBar({required this.shift});
  final Shift shift;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = TimeOfDay.now();
    final startMins = shift.startTime.hour * 60 + shift.startTime.minute;
    final endMins = shift.endTime.hour * 60 + shift.endTime.minute;
    final nowMins = now.hour * 60 + now.minute;
    final total = endMins > startMins ? endMins - startMins : (24 * 60 - startMins) + endMins;
    final elapsed = (nowMins - startMins).clamp(0, total);
    final progress = total > 0 ? elapsed / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress.toDouble(),
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
            color: theme.colorScheme.primary,
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${(progress * 100).round()}% complete',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type, required this.color});
  final ShiftType type;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _shiftTypeLabels[type] ?? '',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final ShiftStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, color) = switch (status) {
      ShiftStatus.active => ('ON SHIFT', theme.colorScheme.primary),
      ShiftStatus.upcoming => ('UPCOMING', theme.colorScheme.tertiary),
      ShiftStatus.completed => ('DONE', theme.colorScheme.outline),
      ShiftStatus.cancelled => ('CANCELLED', theme.colorScheme.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
