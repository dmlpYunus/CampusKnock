import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../data/models/appointment_model.dart';
import '../../../shared/providers/auth_providers.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../shared/screens/appointment_detail_screen.dart';
import '../../../shared/widgets/appointment_status_badge.dart';

enum _PastFilter { all, completed, missed, rejected, cancelled }

final StateProvider<_PastFilter> _pastFilterProvider =
    StateProvider.autoDispose<_PastFilter>((_) => _PastFilter.all);

final StreamProvider<List<AppointmentModel>> _studentPastProvider =
    StreamProvider.autoDispose<List<AppointmentModel>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return const Stream.empty();

  final cutoff = DateTime.now()
      .subtract(const Duration(days: 30 * 6)); // last 6 months

  return ref
      .watch(appointmentRepositoryProvider)
      .watchStudentAppointments(user.uid)
      .map(
        (list) => list.where((a) {
          final created = a.createdAt;
          if (created != null && created.isBefore(cutoff)) return false;
          // Include past + cancelled + rejected + expired
          return a.isPast || a.status == AppointmentStatus.cancelled || a.status == AppointmentStatus.rejected || a.status == AppointmentStatus.expired;
        }).toList(),
      );
});

class StudentPastScreen extends ConsumerWidget {
  const StudentPastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_pastFilterProvider);
    final appointmentsAsync = ref.watch(_studentPastProvider);
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: _PastFilter.values.map((f) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_filterLabel(f, l10n)),
                  selected: filter == f,
                  onSelected: (_) =>
                      ref.read(_pastFilterProvider.notifier).state = f,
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
                itemBuilder: (_, i) =>
                    _PastTile(appointment: filtered[i]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  String _filterLabel(_PastFilter f, AppLocalizations l10n) => switch (f) {
        _PastFilter.all => l10n.filterAll,
        _PastFilter.completed => l10n.filterCompleted,
        _PastFilter.missed => l10n.filterMissed,
        _PastFilter.rejected => l10n.filterRejected,
        _PastFilter.cancelled => l10n.filterCancelled,
      };

  List<AppointmentModel> _applyFilter(
    List<AppointmentModel> list,
    _PastFilter filter,
  ) =>
      switch (filter) {
        _PastFilter.all => list,
        _PastFilter.completed =>
          list.where((a) => a.isCompleted).toList(),
        _PastFilter.missed => list.where((a) => a.isMissed).toList(),
        _PastFilter.rejected =>
          list
              .where((a) => a.status == AppointmentStatus.rejected)
              .toList(),
        _PastFilter.cancelled =>
          list
              .where((a) => a.status == AppointmentStatus.cancelled)
              .toList(),
      };
}

class _PastTile extends ConsumerWidget {
  const _PastTile({required this.appointment});

  final AppointmentModel appointment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nameAsync = ref.watch(userNameProvider(appointment.instructorId));

    return ListTile(
      onTap: () => unawaited(Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AppointmentDetailScreen(
            appointment: appointment,
            viewerRole: AppointmentViewerRole.student,
          ),
        ),
      )),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15),
      leading: Image.asset('assets/images/calendar.png', scale: 10),
      trailing: AppointmentStatusBadge(appointment: appointment),
      subtitle: Text('${appointment.slotDate} ${appointment.startTime}'),
      title: Text(
        nameAsync.asData?.value ?? '...',
      style: const TextStyle(
            fontWeight: FontWeight.w600,
            overflow: TextOverflow.ellipsis,
            fontSize: 17,
          ),
      ),
    );
  }
}
