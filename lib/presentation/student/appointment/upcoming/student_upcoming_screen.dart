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

enum _UpcomingFilter { all, pending, approved }

final StateProvider<_UpcomingFilter> _upcomingFilterProvider =
    StateProvider.autoDispose<_UpcomingFilter>((_) => _UpcomingFilter.all);

final StreamProvider<List<AppointmentModel>> _studentUpcomingProvider =
    StreamProvider.autoDispose<List<AppointmentModel>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return const Stream.empty();
  return ref
      .watch(appointmentRepositoryProvider)
      .watchStudentAppointments(user.uid)
      .map(
        (list) => list
            .where((a) =>
                !a.isPast &&
                (a.status == AppointmentStatus.pending ||
                    a.status == AppointmentStatus.approved))
            .toList(),
      );
});

class StudentUpcomingScreen extends ConsumerWidget {
  const StudentUpcomingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_upcomingFilterProvider);
    final appointmentsAsync = ref.watch(_studentUpcomingProvider);
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: _UpcomingFilter.values.map((f) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_filterLabel(f, l10n)),
                  selected: filter == f,
                  onSelected: (_) =>
                      ref.read(_upcomingFilterProvider.notifier).state = f,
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
        // List
        Expanded(
          child: appointmentsAsync.when(
            data: (list) {
              final filtered = _applyFilter(list, filter);
              if (filtered.isEmpty) {
                return Center(child: Text(l10n.noUpcomingAppointments));
              }
              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, i) =>
                    _AppointmentTile(appointment: filtered[i]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }

  String _filterLabel(_UpcomingFilter f, AppLocalizations l10n) => switch (f) {
        _UpcomingFilter.all => l10n.filterAll,
        _UpcomingFilter.pending => l10n.pending,
        _UpcomingFilter.approved => l10n.approved,
      };

  List<AppointmentModel> _applyFilter(
    List<AppointmentModel> list,
    _UpcomingFilter filter,
  ) {
    return switch (filter) {
      _UpcomingFilter.all => list,
      _UpcomingFilter.pending =>
        list.where((a) => a.status == AppointmentStatus.pending).toList(),
      _UpcomingFilter.approved =>
        list.where((a) => a.status == AppointmentStatus.approved).toList(),
    };
  }
}

class _AppointmentTile extends ConsumerWidget {
  const _AppointmentTile({required this.appointment});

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
