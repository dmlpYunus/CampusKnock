import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../data/models/appointment_model.dart';
import '../../../shared/providers/auth_providers.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../shared/screens/appointment_detail_screen.dart';
import '../../../shared/widgets/appointment_status_badge.dart';

enum _InstPastFilter { all, completed, missed, rejected, cancelled }

final StateProvider<_InstPastFilter> _instPastFilterProvider =
    StateProvider.autoDispose<_InstPastFilter>((_) => _InstPastFilter.all);

final StreamProvider<List<AppointmentModel>>
    _instructorPastProvider =
    StreamProvider.autoDispose<List<AppointmentModel>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return const Stream.empty();
  final cutoff =
      DateTime.now().subtract(const Duration(days: 30 * 6));
  return ref
      .watch(appointmentRepositoryProvider)
      .watchInstructorAppointments(user.uid)
      .map(
        (list) => list.where((a) {
          final created = a.createdAt;
          if (created != null && created.isBefore(cutoff)) return false;
          return a.isPast ||
              a.status == AppointmentStatus.cancelled ||
              a.status == AppointmentStatus.rejected ||
              a.status == AppointmentStatus.expired;
        }).toList(),
      );
});

class InstructorPastScreen extends ConsumerWidget {
  const InstructorPastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_instPastFilterProvider);
    final appointmentsAsync = ref.watch(_instructorPastProvider);
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: _InstPastFilter.values.map((f) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_filterLabel(f, l10n)),
                  selected: filter == f,
                  onSelected: (_) =>
                      ref.read(_instPastFilterProvider.notifier).state = f,
                  selectedColor: colorScheme.primary,
                  labelStyle: TextStyle(
                    color: filter == f
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                    fontSize: 13,
                  ),
                  side: BorderSide(
                    color: filter == f
                        ? colorScheme.primary
                        : colorScheme.outline,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: appointmentsAsync.when(
            data: (list) {
              final filtered = _applyFilter(list, filter);
              if (filtered.isEmpty) {
                return Center(child: Text(l10n.noPastAppointments));
              }
              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final appt = filtered[i];
                  return _InstructorPastTile(appointment: appt);
                },
              );
            },
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  String _filterLabel(_InstPastFilter f, AppLocalizations l10n) => switch (f) {
        _InstPastFilter.all => l10n.filterAll,
        _InstPastFilter.completed => l10n.filterCompleted,
        _InstPastFilter.missed => l10n.filterMissed,
        _InstPastFilter.rejected => l10n.filterRejected,
        _InstPastFilter.cancelled => l10n.filterCancelled,
      };

  List<AppointmentModel> _applyFilter(
    List<AppointmentModel> list,
    _InstPastFilter filter,
  ) =>
      switch (filter) {
        _InstPastFilter.all => list,
        _InstPastFilter.completed =>
          list.where((a) => a.isCompleted).toList(),
        _InstPastFilter.missed =>
          list.where((a) => a.isMissed).toList(),
        _InstPastFilter.rejected =>
          list
              .where((a) => a.status == AppointmentStatus.rejected)
              .toList(),
        _InstPastFilter.cancelled =>
          list
              .where((a) => a.status == AppointmentStatus.cancelled)
              .toList(),
      };
}

class _InstructorPastTile extends ConsumerWidget {
  const _InstructorPastTile({required this.appointment});

  final AppointmentModel appointment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentNameAsync =
        ref.watch(userNameProvider(appointment.studentId));

    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AppointmentDetailScreen(
            appointment: appointment,
            viewerRole: AppointmentViewerRole.instructor,
          ),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15),
      leading: Image.asset('assets/images/calendar.png', scale: 10),
      trailing: AppointmentStatusBadge(appointment: appointment),
      subtitle: Text('${appointment.slotDate} ${appointment.startTime}'),
      title: Text(
        studentNameAsync.asData?.value ?? '...',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 18,
          decoration: (appointment.status == AppointmentStatus.cancelled ||
                  appointment.status == AppointmentStatus.rejected ||
                  appointment.status == AppointmentStatus.expired)
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),
    );
  }
}
