import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../../core/config/zoom_config.dart';
import '../../../../data/models/appointment_model.dart';
import '../../../../data/models/department_model.dart';
import '../../../../data/models/notification_model.dart';
import '../../../shared/providers/auth_providers.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../shared/screens/appointment_detail_screen.dart';

// ─── helpers ────────────────────────────────────────────────────────────────

String _dateWithDay(String slotDate, bool isTr) {
  final parts = slotDate.split('.');
  final dt = DateTime(
    int.parse(parts[2]),
    int.parse(parts[1]),
    int.parse(parts[0]),
  );
  final dayNames = isTr
      ? ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']
      : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${dayNames[dt.weekday - 1]}, $slotDate';
}

// ─── providers ───────────────────────────────────────────────────────────────

final StreamProvider<List<AppointmentModel>>
    _pendingAppointmentsProvider =
    StreamProvider.autoDispose<List<AppointmentModel>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return const Stream.empty();
  return ref
      .watch(appointmentRepositoryProvider)
      .watchInstructorAppointments(user.uid)
      .map(
        (list) => list
            .where(
              (a) =>
                  a.status == AppointmentStatus.pending &&
                  !a.isPast &&
                  a.topic != '__RESCHEDULE_PROPOSAL__',
            )
            .toList(),
      );
});

// ignore: specify_nonobvious_property_types // Reason: Riverpod type
final pendingApprovalCountProvider = StreamProvider.autoDispose<int>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return const Stream.empty();
  return ref
      .watch(appointmentRepositoryProvider)
      .watchInstructorAppointments(user.uid)
      .map((list) => list
          .where((a) =>
              a.status == AppointmentStatus.pending &&
              !a.isPast &&
              a.topic != '__RESCHEDULE_PROPOSAL__')
          .length);
});

// ─── screen ──────────────────────────────────────────────────────────────────

class InstructorApprovalScreen extends ConsumerWidget {
  const InstructorApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointmentsAsync = ref.watch(_pendingAppointmentsProvider);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';

    return Column(
      children: [
        Expanded(
          child: appointmentsAsync.when(
            data: (list) {
              if (list.isEmpty) {
                return Center(
                  child: Text(isTr
                      ? 'Randevu talebi bulunmuyor'
                      : 'No appointment requests available'),
                );
              }
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) =>
                    _ApprovalTile(appointment: list[i]),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    );
  }
}

// ─── tile ────────────────────────────────────────────────────────────────────

class _ApprovalTile extends ConsumerWidget {
  const _ApprovalTile({required this.appointment});

  final AppointmentModel appointment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final studentNameAsync = ref.watch(userNameProvider(appointment.studentId));
    final colorScheme = Theme.of(context).colorScheme;

    final studentName = studentNameAsync.when(
      data: (n) => n,
      loading: () => '...',
      error: (_, _) => appointment.studentId,
    );

    return Slidable(
      key: Key(appointment.id),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => _approve(context, ref, isTr),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            icon: Icons.check,
            label: isTr ? 'Onayla' : 'Approve',
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => unawaited(_showRejectDialog(context, ref, isTr)),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.close,
            label: isTr ? 'Reddet' : 'Deny',
          ),
        ],
      ),
      child: ListTile(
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
        leading: Image.asset('assets/images/appointment.png', scale: 10),
        trailing: Text(
          isTr ? 'Bekliyor' : 'Pending',
          style: TextStyle(color: colorScheme.tertiary),
        ),
        title: Text(studentName),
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
      ),
    );
  }

  Future<void> _approve(BuildContext context, WidgetRef ref, bool isTr) async {
    try {
      String? zoomLink;
      String? zoomMeetingId;

      try {
        if (ZoomConfig.isConfigured) {
          final dateParts = appointment.slotDate.split('.');
          final timeParts = appointment.startTime.split(':');
          final startDt = DateTime(
            int.parse(dateParts[2]),
            int.parse(dateParts[1]),
            int.parse(dateParts[0]),
            int.parse(timeParts[0]),
            int.parse(timeParts[1]),
          );
          final result = await ref.read(zoomRepositoryProvider).createMeeting(
                accountId: ZoomConfig.accountId!,
                clientId: ZoomConfig.clientId!,
                clientSecret: ZoomConfig.clientSecret!,
                topic: appointment.topic ?? 'Office Hours',
                startTime: startDt,
              );
          zoomLink = result.joinUrl;
          zoomMeetingId = result.meetingId;
        }
      } on Object catch (_) {}

      await ref.read(appointmentRepositoryProvider).approve(
            appointment.id,
            zoomLink: zoomLink,
            zoomMeetingId: zoomMeetingId,
          );

      // Notify student (include instructor name)
      final instructorName = await ref
          .read(userNameProvider(appointment.instructorId).future);
      await ref.read(notificationRepositoryProvider).createNotification(
            NotificationModel(
              id: '',
              userId: appointment.studentId,
              type: 'appointment_approved',
              title: const LocalizedString(
                tr: 'Randevunuz Onaylandı',
                en: 'Appointment Approved',
              ),
              body: LocalizedString(
                tr: '$instructorName ile ${appointment.slotDate} tarihinde saat ${appointment.startTime} randevunuz onaylandı.',
                en: 'Your appointment with $instructorName on ${appointment.slotDate} at ${appointment.startTime} has been approved.',
              ),
              appointmentId: appointment.id,
              createdAt: DateTime.now(),
            ),
          );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isTr ? 'Randevu onaylandı' : 'Appointment approved'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on Object catch (e, s) {
      debugPrint('InstructorApprovalScreen._approve error: $e\n$s');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isTr
                ? 'Onaylama sırasında bir hata oluştu.'
                : 'An error occurred while approving.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showRejectDialog(
      BuildContext context, WidgetRef ref, bool isTr) async {
    final rejected = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => UncontrolledProviderScope(
        container: ProviderScope.containerOf(context),
        child: RejectSheet(
          appointment: appointment,
          isTr: isTr,
        ),
      ),
    );
    if ((rejected ?? false) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isTr ? 'Randevu reddedildi' : 'Appointment rejected'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
