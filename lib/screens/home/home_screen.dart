import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/sample_data.dart';
import '../../models/shift.dart';
import '../../widgets/status_banner.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/quick_action_button.dart';
import '../../widgets/shift_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final user = kCurrentUser;
    final active = kActiveShift;
    final upcoming = kUpcomingShifts.where((s) => s.id != active?.id).toList();
    final nextShift = upcoming.isNotEmpty ? upcoming.first : null;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          snap: true,
          title: Text('${_greeting}, ${user.firstName}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {},
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              StatusBanner(
                activeShift: active,
                nextShift: nextShift,
                onCheckIn: () {},
                onCheckOut: () {},
              ),
              const SizedBox(height: 28),
              SectionHeader('Today'),
              _StatsRow(active: active),
              const SizedBox(height: 28),
              SectionHeader('Quick Actions'),
              _QuickActionsGrid(),
              const SizedBox(height: 28),
              SectionHeader(
                'This Week',
                actionLabel: 'See all',
                onAction: () => context.go('/shifts'),
              ),
              _ThisWeekList(shifts: upcoming.take(3).toList()),
            ]),
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.active});
  final Shift? active;

  @override
  Widget build(BuildContext context) {
    final hoursToday = active?.scheduledHours ?? 0.0;
    final startLabel = active != null ? active!.timeRange.split('–').first.trim() : '--';

    return Row(
      children: [
        Expanded(
          child: StatsCard(
            value: '${hoursToday.toStringAsFixed(0)}h',
            label: 'Today\'s hours',
            icon: Icons.schedule_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatsCard(
            value: startLabel,
            label: 'Shift start',
            icon: Icons.login_rounded,
          ),
        ),
      ],
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const actions = [
      (Icons.calendar_month_outlined, 'View\nSchedule'),
      (Icons.swap_horiz_rounded, 'Request\nSwap'),
      (Icons.beach_access_outlined, 'Time\nOff'),
      (Icons.support_agent_rounded, 'Contact\nHR'),
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 0.85,
      children: [
        for (final (icon, label) in actions)
          QuickActionButton(icon: icon, label: label),
      ],
    );
  }
}

class _ThisWeekList extends StatelessWidget {
  const _ThisWeekList({required this.shifts});
  final List<Shift> shifts;

  @override
  Widget build(BuildContext context) {
    if (shifts.isEmpty) {
      return const _EmptyState(message: 'No upcoming shifts this week');
    }
    return Column(
      children: [
        for (int i = 0; i < shifts.length; i++) ...[
          ShiftCard(shift: shifts[i], variant: ShiftCardVariant.compact),
          if (i < shifts.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
