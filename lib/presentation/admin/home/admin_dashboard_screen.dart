import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/appointment_model.dart';
import '../providers/admin_providers.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final studentsAsync = ref.watch(adminStudentsProvider);
    final instructorsAsync = ref.watch(adminAllInstructorsRawProvider);
    final appointmentsAsync = ref.watch(adminAllAppointmentsRawProvider);
    final usersAsync = ref.watch(adminAllUsersRawProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.statistics,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Top row: Students + Instructors
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: l10n.totalStudents,
                  icon: Icons.people,
                  color: Colors.blue,
                  valueAsync: studentsAsync.when(
                    data: (l) => l.length.toString(),
                    loading: () => '...',
                    error: (_, _) => l10n.error,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: l10n.totalInstructors,
                  icon: Icons.school,
                  color: Colors.green,
                  valueAsync: instructorsAsync.when(
                    data: (l) => l.length.toString(),
                    loading: () => '...',
                    error: (_, _) => l10n.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // This month vs last month comparison
          appointmentsAsync.when(
            data: (list) {
              final now = DateTime.now();
              final thisMonth = list.where((a) {
                final created = a.createdAt;
                return created != null &&
                    created.year == now.year &&
                    created.month == now.month;
              }).length;

              final lastMonthDate =
                  DateTime(now.year, now.month - 1);
              final lastMonth = list.where((a) {
                final created = a.createdAt;
                return created != null &&
                    created.year == lastMonthDate.year &&
                    created.month == lastMonthDate.month;
              }).length;

              final activeCount = list
                  .where((a) =>
                      a.status == AppointmentStatus.pending ||
                      a.status == AppointmentStatus.approved)
                  .where((a) => !a.isPast)
                  .length;

              final todayCount = list.where((a) {
                final created = a.createdAt;
                return created != null &&
                    created.year == now.year &&
                    created.month == now.month &&
                    created.day == now.day;
              }).length;

              final change = lastMonth > 0
                  ? ((thisMonth - lastMonth) / lastMonth * 100)
                      .toStringAsFixed(1)
                  : null;

              return Column(
                children: [
                  // Monthly comparison card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_month,
                                  color: Colors.orange, size: 28),
                              const SizedBox(width: 8),
                              Text(
                                l10n.monthlyChange,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _MiniStat(
                                  label: l10n.thisMonth,
                                  value: thisMonth.toString(),
                                  color: Colors.orange,
                                ),
                              ),
                              Expanded(
                                child: _MiniStat(
                                  label: l10n.lastMonth,
                                  value: lastMonth.toString(),
                                  color: Colors.grey,
                                ),
                              ),
                              if (change != null)
                                Expanded(
                                  child: _MiniStat(
                                    label: l10n.monthlyChange,
                                    value: '${thisMonth >= lastMonth ? '+' : ''}$change%',
                                    color: thisMonth >= lastMonth
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Active + Today row
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: l10n.totalActive,
                          icon: Icons.event_available,
                          color: colorScheme.primary,
                          valueAsync: activeCount.toString(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: l10n.createdToday,
                          icon: Icons.today,
                          color: Colors.teal,
                          valueAsync: todayCount.toString(),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('${l10n.error}: $e'),
          ),

          const SizedBox(height: 12),

          // New students this month
          usersAsync.when(
            data: (users) {
              final now = DateTime.now();
              final newThisMonth = users.where((u) {
                final created = u.createdAt;
                return created != null &&
                    created.year == now.year &&
                    created.month == now.month;
              }).length;
              return _StatCard(
                label: l10n.newStudentsThisMonth,
                icon: Icons.person_add,
                color: Colors.purple,
                valueAsync: newThisMonth.toString(),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),

          const SizedBox(height: 24),

          // Status breakdown
          Text(
            l10n.statusBreakdown,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          appointmentsAsync.when(
            data: (list) {
              final pending = list
                  .where((a) => a.status == AppointmentStatus.pending)
                  .length;
              final approved = list
                  .where((a) => a.status == AppointmentStatus.approved)
                  .length;
              final rejected = list
                  .where((a) => a.status == AppointmentStatus.rejected)
                  .length;
              final cancelled = list
                  .where((a) => a.status == AppointmentStatus.cancelled)
                  .length;
              final expired = list
                  .where((a) => a.status == AppointmentStatus.expired)
                  .length;
              final total = list.length;
              return Column(
                children: [
                  _StatusRow(l10n.pending, pending, Colors.orange, total),
                  _StatusRow(l10n.approved, approved, Colors.green, total),
                  _StatusRow(l10n.rejected, rejected, Colors.red, total),
                  _StatusRow(l10n.cancelled, cancelled, AppColors.primary, total),
                  if (expired > 0)
                    _StatusRow(l10n.expired, expired, Colors.brown, total),
                ],
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (e, _) => Text('${l10n.error}: $e'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.valueAsync,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String valueAsync;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              valueAsync,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow(this.label, this.count, this.color, this.total);

  final String label;
  final int count;
  final Color color;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (count / total * 100).toStringAsFixed(0) : '0';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(label),
          const Spacer(),
          Text(
            '$count ($pct%)',
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
