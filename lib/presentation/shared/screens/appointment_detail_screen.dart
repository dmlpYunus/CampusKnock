import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/config/zoom_config.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/appointment_model.dart';
import '../../../data/models/department_model.dart';
import '../../../data/models/instructor_model.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/models/rejection_reason_model.dart';
import '../../../data/models/student_model.dart';
import '../../../data/models/user_model.dart';
import '../providers/repository_providers.dart';

const _kRescheduleProposalTopic = '__RESCHEDULE_PROPOSAL__';

enum AppointmentViewerRole { student, instructor }

const _kCustomReasonId = '__custom__';

// ─── providers ───────────────────────────────────────────────────────────────

// ignore: specify_nonobvious_property_types // Reason: Riverpod type
final userNameProvider =
    FutureProvider.autoDispose.family<String, String>((ref, uid) async {
  final user = await ref.read(userRepositoryProvider).getUser(uid);
  return user?.fullName ?? uid;
});

// ignore: specify_nonobvious_property_types // Reason: Riverpod type
final _userModelProvider =
    FutureProvider.autoDispose.family<UserModel?, String>((ref, uid) async {
  return ref.read(userRepositoryProvider).getUser(uid);
});

// ignore: specify_nonobvious_property_types // Reason: Riverpod type
final _studentModelProvider =
    FutureProvider.autoDispose.family<StudentModel?, String>((ref, uid) async {
  return ref.read(studentRepositoryProvider).getStudent(uid);
});

final StreamProvider<List<RejectionReasonModel>>
    _rejectionReasonsProvider =
    StreamProvider.autoDispose<List<RejectionReasonModel>>((ref) =>
        ref.watch(settingsRepositoryProvider).watchRejectionReasons());

// ignore: specify_nonobvious_property_types // Reason: Riverpod type
final _instructorDataProvider =
    FutureProvider.autoDispose.family<InstructorModel?, String>((ref, uid) =>
        ref.read(instructorRepositoryProvider).getInstructor(uid));

// ignore: specify_nonobvious_property_types // Reason: Riverpod type
final _departmentNameProvider =
    FutureProvider.autoDispose.family<LocalizedString?, String>(
        (ref, departmentId) async {
  if (departmentId.isEmpty) return null;
  final dept =
      await ref.read(departmentRepositoryProvider).getDepartment(departmentId);
  return dept?.name;
});

// ─── screen ──────────────────────────────────────────────────────────────────

class AppointmentDetailScreen extends ConsumerWidget {
  const AppointmentDetailScreen({
    required this.appointment,
    required this.viewerRole,
    super.key,
  });

  final AppointmentModel appointment;
  final AppointmentViewerRole viewerRole;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final colorScheme = Theme.of(context).colorScheme;

    final isInstructor = viewerRole == AppointmentViewerRole.instructor;
    final otherPartyId =
        isInstructor ? appointment.studentId : appointment.instructorId;
    final otherPartyLabel = isInstructor
        ? (isTr ? 'Öğrenci' : 'Student')
        : (isTr ? 'Öğretim Görevlisi' : 'Instructor');

    final otherPartyAsync = ref.watch(userNameProvider(otherPartyId));

    // For instructor: fetch user model (email) + student model (studentNumber)
    final studentUserAsync = isInstructor
        ? ref.watch(_userModelProvider(appointment.studentId))
        : null;
    final studentDataAsync = isInstructor
        ? ref.watch(_studentModelProvider(appointment.studentId))
        : null;

    final isInstructorPending = isInstructor &&
        appointment.status == AppointmentStatus.pending;

    // For student: fetch instructor's department name
    final deptNameAsync = !isInstructor
        ? ref.watch(_departmentNameProvider(appointment.departmentId))
        : null;

    final canPop = context.canPop();
    final homeRoute = isInstructor
        ? AppRoutes.instructorHome
        : AppRoutes.studentHome;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        leading: canPop
            ? null
            : IconButton(
                icon: const Icon(Icons.home_outlined),
                tooltip: isTr ? 'Ana Sayfa' : 'Home',
                onPressed: () => context.go(homeRoute),
              ),
        title: Text(isTr ? 'Randevu Detayı' : 'Appointment Details'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _StatusChip(appointment: appointment, isTr: isTr),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Other party name
          _InfoCard(
            icon: isInstructor
                ? Icons.school_outlined
                : Icons.person_outline,
            label: otherPartyLabel,
            value: otherPartyAsync.when(
              data: (n) => n,
              loading: () => '...',
              error: (_, _) => otherPartyId,
            ),
            colorScheme: colorScheme,
          ),

          // Student-only: instructor's department
          if (!isInstructor && deptNameAsync != null) ...[
            const SizedBox(height: 10),
            deptNameAsync.when(
              data: (name) => name == null
                  ? const SizedBox.shrink()
                  : _InfoCard(
                      icon: Icons.school_outlined,
                      label: isTr ? 'Bölüm' : 'Department',
                      value: name.localized(isTr ? 'tr' : 'en'),
                      colorScheme: colorScheme,
                    ),
              loading: () => _InfoCard(
                icon: Icons.school_outlined,
                label: isTr ? 'Bölüm' : 'Department',
                value: '...',
                colorScheme: colorScheme,
              ),
              error: (_, _) => const SizedBox.shrink(),
            ),
          ],

          // Instructor-only: student number + email
          if (isInstructor) ...[
            const SizedBox(height: 10),
            studentDataAsync!.when(
              data: (student) => _InfoCard(
                icon: Icons.badge_outlined,
                label: isTr ? 'Öğrenci No' : 'Student Number',
                value: student?.studentNumber ?? '—',
                colorScheme: colorScheme,
              ),
              loading: () => _InfoCard(
                icon: Icons.badge_outlined,
                label: isTr ? 'Öğrenci No' : 'Student Number',
                value: '...',
                colorScheme: colorScheme,
              ),
              error: (_, _) => _InfoCard(
                icon: Icons.badge_outlined,
                label: isTr ? 'Öğrenci No' : 'Student Number',
                value: '—',
                colorScheme: colorScheme,
              ),
            ),
            const SizedBox(height: 10),
            studentUserAsync!.when(
              data: (student) => _InfoCard(
                icon: Icons.email_outlined,
                label: isTr ? 'E-posta' : 'Email',
                value: student?.email ?? '—',
                colorScheme: colorScheme,
                onCopy: student?.email == null
                    ? null
                    : () {
                        unawaited(Clipboard.setData(
                            ClipboardData(text: student!.email)));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isTr
                                ? 'E-posta kopyalandı'
                                : 'Email copied'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
              ),
              loading: () => _InfoCard(
                icon: Icons.email_outlined,
                label: isTr ? 'E-posta' : 'Email',
                value: '...',
                colorScheme: colorScheme,
              ),
              error: (_, _) => _InfoCard(
                icon: Icons.email_outlined,
                label: isTr ? 'E-posta' : 'Email',
                value: '—',
                colorScheme: colorScheme,
              ),
            ),
          ],

          const SizedBox(height: 10),
          _InfoCard(
            icon: Icons.calendar_today_outlined,
            label: isTr ? 'Tarih' : 'Date',
            value: _dateWithDay(appointment.slotDate, isTr),
            colorScheme: colorScheme,
          ),
          const SizedBox(height: 10),
          _InfoCard(
            icon: Icons.access_time_outlined,
            label: isTr ? 'Saat' : 'Time',
            value: '${appointment.startTime} – ${appointment.endTime}',
            colorScheme: colorScheme,
          ),
          if (appointment.topic != null &&
              appointment.topic != _kRescheduleProposalTopic) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.subject_outlined,
              label: isTr ? 'Öğrenci - Konu' : 'Student - Topic',
              value: appointment.topic!,
              colorScheme: colorScheme,
            ),
          ],
          if (appointment.topic == _kRescheduleProposalTopic) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.event_repeat_outlined,
              label: isTr ? 'Tür' : 'Type',
              value: isTr ? 'Erteleme Teklifi' : 'Reschedule Proposal',
              colorScheme: colorScheme,
            ),
            if (appointment.originalTopic != null) ...[
              const SizedBox(height: 10),
              _InfoCard(
                icon: Icons.subject_outlined,
                label: isTr ? 'Öğrenci - Konu' : 'Student - Topic',
                value: appointment.originalTopic!,
                colorScheme: colorScheme,
              ),
            ],
          ],
          if (appointment.zoomLink != null) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.videocam_outlined,
              label: 'Zoom',
              value: appointment.zoomLink!,
              colorScheme: colorScheme,
              strikeThrough: appointment.isHistory,
              onCopy: appointment.isHistory
                  ? null
                  : () {
                      unawaited(Clipboard.setData(
                          ClipboardData(text: appointment.zoomLink!)));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isTr
                              ? 'Zoom linki kopyalandı'
                              : 'Zoom link copied'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
            ),
          ],
          if (appointment.rejectionNote != null) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.info_outline,
              label: appointment.topic == _kRescheduleProposalTopic
                  ? (isTr ? 'Eğitmen - Erteleme Notu' : 'Instructor - Reschedule Note')
                  : (isTr ? 'Red Notu' : 'Rejection Note'),
              value: appointment.rejectionNote!,
              colorScheme: colorScheme,
              valueColor: appointment.topic == _kRescheduleProposalTopic
                  ? null
                  : colorScheme.error,
            ),
          ],
          if (appointment.cancellationNote != null) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.info_outline,
              label: isTr ? 'İptal Notu' : 'Cancellation Note',
              value: appointment.cancellationNote!,
              colorScheme: colorScheme,
              valueColor: colorScheme.error,
            ),
          ],

          // Timestamps
          if (appointment.createdAt != null) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.schedule_outlined,
              label: isTr ? 'Talep Tarihi' : 'Requested At',
              value: _formatTimestamp(appointment.createdAt!),
              colorScheme: colorScheme,
            ),
          ],
          if (appointment.approvedAt != null) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.check_circle_outline,
              label: isTr ? 'Onaylanma Tarihi' : 'Approved At',
              value: _formatTimestamp(appointment.approvedAt!),
              colorScheme: colorScheme,
            ),
          ],
          if (appointment.rejectedAt != null) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.cancel_outlined,
              label: isTr ? 'Reddedilme Tarihi' : 'Rejected At',
              value: _formatTimestamp(appointment.rejectedAt!),
              colorScheme: colorScheme,
            ),
          ],
          if (appointment.approvedAt == null &&
              appointment.rejectedAt == null &&
              appointment.updatedAt != null &&
              appointment.updatedAt != appointment.createdAt) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.update_outlined,
              label: _updatedAtLabel(isTr),
              value: _formatTimestamp(appointment.updatedAt!),
              colorScheme: colorScheme,
            ),
          ],
          const SizedBox(height: 28),

          // Zoom join — hidden if appointment is in history
          if (appointment.zoomLink != null &&
              appointment.status == AppointmentStatus.approved &&
              !appointment.isHistory)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  final uri = Uri.parse(appointment.zoomLink!);
                  if (!await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  )) {
                    await launchUrl(
                      uri,
                      mode: LaunchMode.platformDefault,
                    );
                  }
                },
                icon: const Icon(Icons.videocam_outlined),
                label: Text(isTr ? 'Toplantıya Katıl' : 'Join Meeting'),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

          // Student: reschedule proposal – Accept / Decline
          if (viewerRole == AppointmentViewerRole.student &&
              appointment.status == AppointmentStatus.pending &&
              appointment.topic == _kRescheduleProposalTopic &&
              !appointment.isPast) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    _acceptReschedule(context, ref, isTr),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(isTr ? 'Kabul Et' : 'Accept Reschedule'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    _declineReschedule(context, ref, isTr),
                icon: const Icon(Icons.cancel_outlined),
                label:
                    Text(isTr ? 'Reddet' : 'Decline Reschedule'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB3261E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],

          // Student: cancel pending or approved.
          // For pending reschedule proposals, use Accept/Decline instead of Cancel.
          // For approved reschedule proposals (already accepted), allow cancel.
          if (viewerRole == AppointmentViewerRole.student &&
              (appointment.status == AppointmentStatus.pending ||
               appointment.status == AppointmentStatus.approved) &&
              !appointment.isPast &&
              !(appointment.status == AppointmentStatus.pending &&
                appointment.topic == _kRescheduleProposalTopic)) ...[
            if (appointment.zoomLink != null) const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _cancelAppointment(context, ref, isTr),
                icon: const Icon(Icons.cancel_outlined),
                label:
                    Text(isTr ? 'Randevuyu İptal Et' : 'Cancel Appointment'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB3261E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],

          // Instructor: approve / reject pending
          if (isInstructorPending) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _approve(context, ref, isTr),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(isTr ? 'Onayla' : 'Approve'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _showRejectSheet(context, ref, isTr),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(isTr ? 'Reddet' : 'Reject'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB3261E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],

          // Instructor: cancel approved
          if (isInstructor &&
              appointment.status == AppointmentStatus.approved &&
              !appointment.isPast) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _cancelAppointment(context, ref, isTr),
                icon: const Icon(Icons.cancel_outlined),
                label:
                    Text(isTr ? 'Randevuyu İptal Et' : 'Cancel Appointment'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB3261E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final mo = dt.month.toString().padLeft(2, '0');
    final y = dt.year;
    final h = dt.hour.toString().padLeft(2, '0');
    final mi = dt.minute.toString().padLeft(2, '0');
    return '$d.$mo.$y $h:$mi';
  }

  String _updatedAtLabel(bool isTr) {
    return switch (appointment.status) {
      AppointmentStatus.approved => isTr ? 'Onaylanma Tarihi' : 'Approved At',
      AppointmentStatus.rejected => isTr ? 'Reddedilme Tarihi' : 'Rejected At',
      AppointmentStatus.cancelled => isTr ? 'İptal Tarihi' : 'Cancelled At',
      AppointmentStatus.expired => isTr ? 'Süre Dolma Tarihi' : 'Expired At',
      _ => isTr ? 'Son Güncelleme' : 'Last Updated',
    };
  }

  String _dateWithDay(String slotDate, bool isTr) {
    try {
      final parts = slotDate.split('.');
      if (parts.length != 3) return slotDate;
      final dt = DateTime(
          int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      final dayNames = isTr
          ? ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']
          : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return '${dayNames[dt.weekday - 1]}, $slotDate';
    } on Exception catch (_) {
      return slotDate;
    }
  }

  void _popOrGoHome(BuildContext context) {
    final homeRoute = viewerRole == AppointmentViewerRole.instructor
        ? AppRoutes.instructorHome
        : AppRoutes.studentHome;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(homeRoute);
    }
  }

  Future<void> _approve(
      BuildContext context, WidgetRef ref, bool isTr) async {
    try {
      // Guard: reject if another approved appointment already occupies this slot
      final slotTaken = await ref
          .read(appointmentRepositoryProvider)
          .isSlotTaken(
            appointment.instructorId,
            appointment.slotDate,
            appointment.startTime,
            excludeId: appointment.id,
          );
      if (slotTaken) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(isTr
                ? 'Bu saat diliminde zaten onaylanmış bir randevu var.'
                : 'This slot already has an approved appointment.'),
            backgroundColor: Colors.red,
          ));
        }
        return;
      }

      String? zoomLink;
      String? zoomMeetingId;
      try {
        if (ZoomConfig.isConfigured) {
          final dateParts = appointment.slotDate.split('.');
          final timeParts = appointment.startTime.split(':');
          final startDt = DateTime(
            int.parse(dateParts[2]), int.parse(dateParts[1]),
            int.parse(dateParts[0]), int.parse(timeParts[0]),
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
      } on Exception catch (_) {}

      await ref.read(appointmentRepositoryProvider).approve(
            appointment.id,
            zoomLink: zoomLink,
            zoomMeetingId: zoomMeetingId,
          );
      unawaited(ref.read(logRepositoryProvider).logAppointmentApprove(
            appointment.instructorId,
            appointment.id,
          ));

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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isTr ? 'Randevu onaylandı' : 'Appointment approved'),
          backgroundColor: Colors.green,
        ));
        _popOrGoHome(context);
      }
    } on Object catch (e, s) {
      debugPrint('AppointmentDetailScreen._approve error: $e\n$s');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isTr
              ? 'Onaylama sırasında bir hata oluştu.'
              : 'An error occurred while approving.'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  Future<void> _acceptReschedule(
      BuildContext context, WidgetRef ref, bool isTr) async {
    try {
      // Guard: another approved appointment may have been booked since the proposal was created
      final slotTaken = await ref
          .read(appointmentRepositoryProvider)
          .isSlotTaken(
            appointment.instructorId,
            appointment.slotDate,
            appointment.startTime,
            excludeId: appointment.id,
          );
      if (slotTaken) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(isTr
                ? 'Bu saat dilimi artık dolu. Lütfen öğretmeninizle iletişime geçin.'
                : 'This slot is no longer available. Please contact your instructor.'),
            backgroundColor: Colors.red,
          ));
        }
        return;
      }

      String? zoomLink;
      String? zoomMeetingId;
      try {
        if (ZoomConfig.isConfigured) {
          final dateParts = appointment.slotDate.split('.');
          final timeParts = appointment.startTime.split(':');
          final startDt = DateTime(
            int.parse(dateParts[2]), int.parse(dateParts[1]),
            int.parse(dateParts[0]), int.parse(timeParts[0]),
            int.parse(timeParts[1]),
          );
          final result = await ref.read(zoomRepositoryProvider).createMeeting(
                accountId: ZoomConfig.accountId!,
                clientId: ZoomConfig.clientId!,
                clientSecret: ZoomConfig.clientSecret!,
                topic: 'Office Hours',
                startTime: startDt,
              );
          zoomLink = result.joinUrl;
          zoomMeetingId = result.meetingId;
        }
      } on Exception catch (_) {}

      await ref.read(appointmentRepositoryProvider).approve(
            appointment.id,
            zoomLink: zoomLink,
            zoomMeetingId: zoomMeetingId,
          );
      unawaited(ref.read(logRepositoryProvider).logAppointmentApprove(
            appointment.studentId,
            appointment.id,
          ));

      // Notify instructor
      await ref.read(notificationRepositoryProvider).createNotification(
            NotificationModel(
              id: '',
              userId: appointment.instructorId,
              type: 'reschedule_accepted',
              title: const LocalizedString(
                tr: 'Erteleme Kabul Edildi',
                en: 'Reschedule Accepted',
              ),
              body: LocalizedString(
                tr: 'Öğrenci ${appointment.slotDate} tarihine saat ${appointment.startTime} için erteleme teklifini kabul etti.',
                en: 'The student accepted the reschedule to ${appointment.slotDate} at ${appointment.startTime}.',
              ),
              appointmentId: appointment.id,
              createdAt: DateTime.now(),
            ),
          );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isTr
              ? 'Randevu kabul edildi'
              : 'Reschedule accepted'),
          backgroundColor: Colors.green,
        ));
        _popOrGoHome(context);
      }
    } on Object catch (e, s) {
      debugPrint('AppointmentDetailScreen._acceptReschedule error: $e\n$s');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isTr
              ? 'Kabul sırasında bir hata oluştu.'
              : 'An error occurred while accepting.'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  Future<void> _declineReschedule(
      BuildContext context, WidgetRef ref, bool isTr) async {
    try {
      await ref.read(appointmentRepositoryProvider).cancel(
            appointment.id,
            cancelledBy: CancelledBy.student,
          );

      // Notify instructor
      await ref.read(notificationRepositoryProvider).createNotification(
            NotificationModel(
              id: '',
              userId: appointment.instructorId,
              type: 'reschedule_declined',
              title: const LocalizedString(
                tr: 'Erteleme Reddedildi',
                en: 'Reschedule Declined',
              ),
              body: LocalizedString(
                tr: 'Öğrenci ${appointment.slotDate} tarihine saat ${appointment.startTime} için erteleme teklifini reddetti.',
                en: 'The student declined the reschedule to ${appointment.slotDate} at ${appointment.startTime}.',
              ),
              appointmentId: appointment.id,
              createdAt: DateTime.now(),
            ),
          );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isTr
              ? 'Erteleme reddedildi'
              : 'Reschedule declined'),
        ));
        _popOrGoHome(context);
      }
    } on Object catch (e, s) {
      debugPrint('AppointmentDetailScreen._declineReschedule error: $e\n$s');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isTr
              ? 'İşlem sırasında bir hata oluştu.'
              : 'An error occurred.'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  Future<void> _showRejectSheet(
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
      _popOrGoHome(context);
    }
  }

  Future<void> _cancelAppointment(
      BuildContext context, WidgetRef ref, bool isTr) async {
    final noteCtrl = TextEditingController();
    final isInstructor = viewerRole == AppointmentViewerRole.instructor;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isTr ? 'Randevuyu İptal Et' : 'Cancel Appointment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isTr
                ? 'Bu randevuyu iptal etmek istediğinizden emin misiniz?'
                : 'Are you sure you want to cancel this appointment?'),
            const SizedBox(height: 16),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: isTr
                    ? 'İptal notu (isteğe bağlı)'
                    : 'Cancellation note (optional)',
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(isTr ? 'Hayır' : 'No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB3261E)),
            child: Text(isTr ? 'İptal Et' : 'Cancel',
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (!(confirmed ?? false) || !context.mounted) return;

    final note = noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim();
    final cancelledBy =
        isInstructor ? CancelledBy.instructor : CancelledBy.student;
    final actorId = isInstructor
        ? appointment.instructorId
        : appointment.studentId;

    await ref.read(appointmentRepositoryProvider).cancel(
          appointment.id,
          cancelledBy: cancelledBy,
          note: note,
        );
    unawaited(ref.read(logRepositoryProvider).logAppointmentCancel(
          actorId,
          appointment.id,
          cancelledBy: cancelledBy.name,
        ));

    // Notify student only when instructor cancels an approved appointment.
    if (isInstructor &&
        appointment.status == AppointmentStatus.approved &&
        context.mounted) {
      final instructorName = await ref
          .read(userNameProvider(appointment.instructorId).future);
      await ref.read(notificationRepositoryProvider).createNotification(
            NotificationModel(
              id: '',
              userId: appointment.studentId,
              type: 'appointment_cancelled',
              title: const LocalizedString(
                tr: 'Randevunuz İptal Edildi',
                en: 'Appointment Cancelled',
              ),
              body: LocalizedString(
                tr:
                    '$instructorName ile ${appointment.slotDate} tarihinde saat ${appointment.startTime} randevunuz iptal edildi.${note != null ? ' Not: $note' : ''}',
                en:
                    'Your appointment with $instructorName on ${appointment.slotDate} at ${appointment.startTime} has been cancelled.${note != null ? ' Note: $note' : ''}',
              ),
              appointmentId: appointment.id,
              createdAt: DateTime.now(),
            ),
          );
    }

    // Delete Zoom meeting if one was created
    if (appointment.zoomMeetingId != null && ZoomConfig.isConfigured) {
      try {
        await ref.read(zoomRepositoryProvider).deleteMeeting(
              accountId: ZoomConfig.accountId!,
              clientId: ZoomConfig.clientId!,
              clientSecret: ZoomConfig.clientSecret!,
              meetingId: appointment.zoomMeetingId!,
            );
      } on Exception catch (_) {}
    }

    if (context.mounted) _popOrGoHome(context);
  }
}

// ─── reject bottom sheet ─────────────────────────────────────────────────────

class RejectSheet extends ConsumerStatefulWidget {
  const RejectSheet({
    required this.appointment,
    required this.isTr,
    super.key,
  });

  final AppointmentModel appointment;
  final bool isTr;

  @override
  ConsumerState<RejectSheet> createState() => RejectSheetState();
}

class RejectSheetState extends ConsumerState<RejectSheet> {
  String? _selectedReasonId;
  final _noteController = TextEditingController();
  bool _submitting = false;
  String? _noteError;
  String? _reasonError;

  // Reschedule proposal fields
  bool _proposeReschedule = false;
  DateTime? _rescheduleDate;
  String? _rescheduleSlot;
  String? _rescheduleError;
  Set<String> _takenSlots = {};

  bool get _isCustom => _selectedReasonId == _kCustomReasonId;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reasonsAsync = ref.watch(_rejectionReasonsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isTr = widget.isTr;
    final bottomPad = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isTr ? 'Reddetme Nedeni' : 'Rejection Reason',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Scrollable content area
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

          // Reasons
          reasonsAsync.when(
            data: (reasons) {
              final list = reasons
                  .where((r) => r.type == RejectionReasonType.rejection)
                  .toList();

              if (list.isEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        isTr
                            ? 'Henüz neden eklenmemiş. Not ile reddedebilirsiniz.'
                            : 'No reasons added yet. You can reject with a note.',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                    if (_reasonError != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 4),
                        child: Text(
                          _reasonError!,
                          style: TextStyle(
                              color: colorScheme.error, fontSize: 12),
                        ),
                      ),
                  ],
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RadioGroup<String>(
                    groupValue: _selectedReasonId,
                    onChanged: (v) => setState(() {
                      _selectedReasonId = v;
                      _reasonError = null;
                    }),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...list.map((r) => RadioListTile<String>(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: r.id,
                              title: Text(isTr ? r.label.tr : r.label.en),
                            )),
                        // Custom option
                        RadioListTile<String>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: _kCustomReasonId,
                          title: Text(
                            isTr ? 'Diğer (özel neden)' : 'Other (custom reason)',
                            style: TextStyle(color: colorScheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_reasonError != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 4),
                      child: Text(
                        _reasonError!,
                        style: TextStyle(
                            color: colorScheme.error, fontSize: 12),
                      ),
                    ),
                ],
              );
            },
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isTr ? 'Nedenler yükleniyor...' : 'Loading reasons...',
                    style:
                        TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                isTr ? 'Nedenler yüklenemedi.' : 'Could not load reasons.',
                style: TextStyle(color: colorScheme.error),
              ),
            ),
          ),

          const SizedBox(height: 8),
          // Note field
          TextField(
            controller: _noteController,
            onChanged: (_) {
              if (_noteError != null) setState(() => _noteError = null);
            },
            decoration: InputDecoration(
              labelText: _isCustom
                  ? (isTr
                      ? 'Neden açıklayın (zorunlu)'
                      : 'Describe reason (required)')
                  : (isTr
                      ? 'Ek not (isteğe bağlı)'
                      : 'Additional note (optional)'),
              border: const OutlineInputBorder(),
              errorText: _noteError,
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),

          // Reschedule proposal toggle
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              isTr ? 'Yeni tarih öner' : 'Propose reschedule',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            value: _proposeReschedule,
            onChanged: (v) => setState(() {
              _proposeReschedule = v;
              _selectedReasonId = null;
              _rescheduleDate = null;
              _rescheduleSlot = null;
              _rescheduleError = null;
            }),
          ),
          if (_proposeReschedule) ...[
            OutlinedButton.icon(
              onPressed: () {
                setState(() => _rescheduleError = null);
                unawaited(_pickRescheduleDate(context));
              },
              icon: const Icon(Icons.calendar_today),
              label: Text(
                _rescheduleDate != null
                    ? AppDateUtils.formatDate(_rescheduleDate!)
                    : (isTr ? 'Tarih seçin' : 'Select date'),
              ),
            ),
            if (_rescheduleError != null) ...[
              const SizedBox(height: 4),
              Text(
                _rescheduleError!,
                style: TextStyle(color: Colors.orange.shade700, fontSize: 12),
              ),
            ],
            if (_rescheduleDate != null) ...[
              const SizedBox(height: 8),
              ref.watch(_instructorDataProvider(widget.appointment.instructorId)).when(
                data: (inst) => inst == null
                    ? const SizedBox.shrink()
                    : _buildRescheduleSlotPicker(isTr, inst),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ],
          const SizedBox(height: 4),
                ], // inner Column children
              ), // inner Column
            ), // SingleChildScrollView
          ), // Flexible
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _proposeReschedule
                    ? Colors.orange.shade700
                    : colorScheme.error,
              ),
              onPressed: _submitting ? null : () => _submit(context),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      _proposeReschedule
                          ? (isTr ? 'Reddet ve Ertele' : 'Reject & Re-schedule')
                          : (isTr ? 'Reddet' : 'Reject'),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickRescheduleDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: today.add(const Duration(days: 1)),
      firstDate: today,
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) {
      setState(() {
        _rescheduleDate = picked;
        _rescheduleSlot = null;
        _takenSlots = {};
      });
      final dayStr = AppDateUtils.formatDate(picked);
      final taken = await ref
          .read(appointmentRepositoryProvider)
          .getTakenSlotsForDate(
            widget.appointment.instructorId,
            dayStr,
            excludeId: widget.appointment.id,
          );
      if (mounted) setState(() => _takenSlots = taken);
    }
  }

  Widget _buildRescheduleSlotPicker(bool isTr, InstructorModel inst) {
    final slots = AppDateUtils.generateSlots(
        inst.workingHours.start, inst.workingHours.end);
    if (slots.isEmpty) return const SizedBox.shrink();

    final date = _rescheduleDate!;
    final dow = date.weekday;
    final dayStr = AppDateUtils.formatDate(date);
    final dayOk = inst.weeklySlots.isEmpty ||
        inst.weeklySlots.any((s) => s.dayOfWeek == dow);
    final isBlocked = inst.blockedDates.contains(dayStr);

    if (!dayOk || isBlocked) {
      return Text(
        isTr
            ? 'Bu tarihte uygun slot yok.'
            : 'No available slots on this date.',
        style: const TextStyle(color: Colors.red),
      );
    }

    final now = DateTime.now();
    final isSameDay = dayStr == widget.appointment.slotDate;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: slots.map((slot) {
        final parts = slot.split(':');
        final slotDt = DateTime(date.year, date.month, date.day,
            int.parse(parts[0]), int.parse(parts[1]));
        final isPast = slotDt.isBefore(now);
        final isTaken = _takenSlots.contains(slot);
        final isSameSlot = isSameDay && slot == widget.appointment.startTime;
        final isDisabled = isPast || isTaken || isSameSlot;
        final isSelected = slot == _rescheduleSlot;
        return ChoiceChip(
          label: Text((isTaken || isSameSlot) ? '$slot ✗' : slot),
          selected: isSelected,
          disabledColor: (isTaken || isSameSlot)
              ? Colors.red.withValues(alpha: 0.12)
              : null,
          labelStyle: (isTaken || isSameSlot)
              ? const TextStyle(color: Colors.red, fontSize: 12)
              : null,
          onSelected: isDisabled
              ? null
              : (_) => setState(() {
                    _rescheduleSlot =
                        _rescheduleSlot == slot ? null : slot;
                  }),
        );
      }).toList(),
    );
  }

  String _computeEndTime(String slot) {
    final parts = slot.split(':');
    final dt =
        DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1]))
            .add(const Duration(minutes: 30));
    return AppDateUtils.formatTime(dt);
  }

  Future<void> _submit(BuildContext context) async {
    final isTr = widget.isTr;
    final note = _noteController.text.trim().isEmpty
        ? null
        : _noteController.text.trim();

    // Validate: reason must be selected
    if (_selectedReasonId == null) {
      setState(() => _reasonError = isTr
          ? 'Lütfen bir red sebebi seçin.'
          : 'Please select a rejection reason.');
      return;
    }

    // Validate: custom reason requires note
    if (_isCustom && note == null) {
      setState(() => _noteError =
          isTr ? 'Özel neden seçildiğinde not zorunludur' : 'Note is required for custom reason');
      return;
    }

    // Validate: reschedule switch on but no date/slot selected
    if (_proposeReschedule && _rescheduleDate == null) {
      setState(() => _rescheduleError = isTr
          ? 'Erteleme için bir tarih seçmelisiniz.'
          : 'Please select a date to propose a reschedule.');
      return;
    }
    if (_proposeReschedule && _rescheduleSlot == null) {
      setState(() => _rescheduleError = isTr
          ? 'Erteleme için bir saat seçmelisiniz.'
          : 'Please select a time slot to propose a reschedule.');
      return;
    }

    // Validate: proposed slot must differ from the original appointment's slot
    if (_proposeReschedule &&
        _rescheduleDate != null &&
        _rescheduleSlot != null &&
        AppDateUtils.formatDate(_rescheduleDate!) == widget.appointment.slotDate &&
        _rescheduleSlot == widget.appointment.startTime) {
      setState(() => _rescheduleError = isTr
          ? 'Erteleme, orijinal randevuyla aynı saat olamaz.'
          : 'Reschedule cannot be the same time as the original appointment.');
      return;
    }

    // Validate: proposed slot must not already be taken
    if (_proposeReschedule && _rescheduleDate != null && _rescheduleSlot != null) {
      final dayStr = AppDateUtils.formatDate(_rescheduleDate!);
      final taken = await ref.read(appointmentRepositoryProvider).isSlotTaken(
            widget.appointment.instructorId,
            dayStr,
            _rescheduleSlot!,
            excludeId: widget.appointment.id,
          );
      if (taken) {
        setState(() => _rescheduleError = isTr
            ? 'Bu saat diliminde zaten onaylanmış bir randevu var.'
            : 'This slot already has an approved appointment.');
        return;
      }
    }

    setState(() => _submitting = true);
    try {
      await ref.read(appointmentRepositoryProvider).reject(
            widget.appointment.id,
            reasonId: _selectedReasonId ?? 'none',
            note: note,
          );
      unawaited(ref.read(logRepositoryProvider).logAppointmentReject(
            widget.appointment.instructorId,
            widget.appointment.id,
          ));
      // Delete Zoom meeting if one was created
      if (widget.appointment.zoomMeetingId != null && ZoomConfig.isConfigured) {
        try {
          await ref.read(zoomRepositoryProvider).deleteMeeting(
                accountId: ZoomConfig.accountId!,
                clientId: ZoomConfig.clientId!,
                clientSecret: ZoomConfig.clientSecret!,
                meetingId: widget.appointment.zoomMeetingId!,
              );
        } on Exception catch (_) {}
      }

      // Notify student
      final instructorName = await ref
          .read(userNameProvider(widget.appointment.instructorId).future);

      if (_proposeReschedule &&
          _rescheduleDate != null &&
          _rescheduleSlot != null) {
        // Create a reschedule proposal for the student to accept/decline.
        final dayStr = AppDateUtils.formatDate(_rescheduleDate!);
        final endTime = _computeEndTime(_rescheduleSlot!);
        final proposal = AppointmentModel(
          id: '',
          studentId: widget.appointment.studentId,
          instructorId: widget.appointment.instructorId,
          departmentId: widget.appointment.departmentId,
          slotDate: dayStr,
          startTime: _rescheduleSlot!,
          endTime: endTime,
          status: AppointmentStatus.pending,
          topic: _kRescheduleProposalTopic,
          originalTopic: widget.appointment.topic,
          rejectionNote: note,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        final created = await ref
            .read(appointmentRepositoryProvider)
            .createAppointment(proposal);

        await ref.read(notificationRepositoryProvider).createNotification(
              NotificationModel(
                id: '',
                userId: widget.appointment.studentId,
                type: 'appointment_reschedule_proposed',
                title: const LocalizedString(
                  tr: 'Randevu Erteleme Teklifi',
                  en: 'Reschedule Proposal',
                ),
                body: LocalizedString(
                  tr: '$instructorName, randevunuzu $dayStr tarihine saat ${_rescheduleSlot!} için ertelemeyi teklif etti.',
                  en: '$instructorName has proposed rescheduling your appointment to $dayStr at ${_rescheduleSlot!}.',
                ),
                appointmentId: created.id,
                createdAt: DateTime.now(),
              ),
            );
      } else {
        // Plain rejection notification
        await ref.read(notificationRepositoryProvider).createNotification(
              NotificationModel(
                id: '',
                userId: widget.appointment.studentId,
                type: 'appointment_rejected',
                title: const LocalizedString(
                  tr: 'Randevunuz Reddedildi',
                  en: 'Appointment Rejected',
                ),
                body: LocalizedString(
                  tr: '$instructorName ile ${widget.appointment.slotDate} tarihinde saat ${widget.appointment.startTime} randevu talebiniz reddedildi.',
                  en: 'Your appointment request with $instructorName on ${widget.appointment.slotDate} at ${widget.appointment.startTime} has been rejected.',
                ),
                appointmentId: widget.appointment.id,
                createdAt: DateTime.now(),
              ),
            );
      }

      if (context.mounted) {
        Navigator.pop(context, true);
      }
    } on Object catch (e, s) {
      debugPrint('_RejectSheet._submit error: $e\n$s');
      if (context.mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isTr
                ? 'Reddetme sırasında bir hata oluştu.'
                : 'An error occurred while rejecting.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

// ─── status chip ─────────────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.appointment, required this.isTr});

  final AppointmentModel appointment;
  final bool isTr;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _info();
    return Chip(
      label: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.w600, fontSize: 12)),
      backgroundColor: color.withValues(alpha: 0.12),
      side: BorderSide(color: color.withValues(alpha: 0.35)),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      visualDensity: VisualDensity.compact,
    );
  }

  (String, Color) _info() {
    if (appointment.isCompleted) {
      return (isTr ? 'Tamamlandı' : 'Completed', Colors.green);
    }
    if (appointment.isMissed) {
      return (isTr ? 'Yanıtsız' : 'Lapsed', Colors.grey);
    }
    return switch (appointment.status) {
      AppointmentStatus.pending =>
        (isTr ? 'Bekliyor' : 'Pending', Colors.orange),
      AppointmentStatus.approved =>
        (isTr ? 'Onaylandı' : 'Approved', Colors.green),
      AppointmentStatus.rejected =>
        (isTr ? 'Reddedildi' : 'Rejected', Colors.red),
      AppointmentStatus.cancelled =>
        (isTr ? 'İptal Edildi' : 'Cancelled', AppColors.primary),
      AppointmentStatus.expired =>
        (isTr ? 'Yanıtsız' : 'Lapsed', Colors.grey),
    };
  }
}

// ─── info card ───────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.colorScheme,
    this.valueColor,
    this.onCopy,
    this.strikeThrough = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final ColorScheme colorScheme;
  final Color? valueColor;
  final VoidCallback? onCopy;
  final bool strikeThrough;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, onCopy != null ? 4 : 16, 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface.withValues(alpha: 0.55),
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: valueColor ?? colorScheme.onSurface,
                    decoration: strikeThrough ? TextDecoration.lineThrough : null,
                    decorationColor: valueColor ?? colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          if (onCopy != null)
            IconButton(
              icon: const Icon(Icons.copy_outlined, size: 18),
              color: colorScheme.onSurfaceVariant,
              tooltip: 'Kopyala',
              onPressed: onCopy,
            ),
        ],
      ),
    );
  }
}
