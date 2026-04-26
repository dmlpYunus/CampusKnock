import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../data/models/appointment_model.dart';
import '../../../shared/providers/auth_providers.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../shared/screens/appointment_detail_screen.dart';
import '../../../shared/widgets/appointment_status_badge.dart';

final StreamProvider<List<AppointmentModel>>
    _instructorUpcomingProvider =
    StreamProvider.autoDispose<List<AppointmentModel>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return const Stream.empty();
  return ref
      .watch(appointmentRepositoryProvider)
      .watchInstructorAppointments(user.uid)
      .map(
        (list) => list
            .where(
              (a) => !a.isPast && a.status == AppointmentStatus.approved,
            )
            .toList(),
      );
});

class InstructorUpcomingScreen extends ConsumerWidget {
  const InstructorUpcomingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointmentsAsync = ref.watch(_instructorUpcomingProvider);
    final l10n = AppLocalizations.of(context)!;

    return appointmentsAsync.when(
      data: (list) {
        if (list.isEmpty) {
          return Center(child: Text(l10n.noUpcomingAppointments));
        }
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) => _UpcomingTile(appointment: list[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _UpcomingTile extends ConsumerWidget {
  const _UpcomingTile({required this.appointment});

  final AppointmentModel appointment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final studentNameAsync =
        ref.watch(userNameProvider(appointment.studentId));
    final colorScheme = Theme.of(context).colorScheme;

    final studentName = studentNameAsync.when(
      data: (n) => n,
      loading: () => '...',
      error: (_, _) => appointment.studentId,
    );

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
      title: Text(
        studentName,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today_outlined,
                    size: 13, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  _dateWithDay(appointment.slotDate, isTr),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.access_time_outlined,
                    size: 13, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  appointment.startTime,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _dateWithDay(String slotDate, bool isTr) {
    try {
      final parts = slotDate.split('.');
      if (parts.length != 3) return slotDate;
      final dt = DateTime(
          int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      final names = isTr
          ? ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']
          : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return '${names[dt.weekday - 1]}, $slotDate';
    } on Exception catch (_) {
      return slotDate;
    }
  }
}
