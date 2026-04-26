import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/appointment_model.dart';
import '../../shared/providers/repository_providers.dart';
import '../../shared/widgets/appointment_status_badge.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';

Future<void> showAppointmentDetailDialog(
  BuildContext context,
  WidgetRef ref,
  AdminAppointmentView view, {
  required bool isTr,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _DetailSheet(view: view, isTr: isTr, ref: ref),
  );
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({
    required this.view,
    required this.isTr,
    required this.ref,
  });

  final AdminAppointmentView view;
  final bool isTr;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appt = view.appointment;
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.all(20),
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title
          Text(
            l10n.appointmentDetails,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),

          // Status
          _row(l10n.appointmentStatus,
              child: AppointmentStatusBadge(appointment: appt)),

          const Divider(height: 24),

          // Student
          _row(l10n.appointmentStudent, text: view.studentName),
          const SizedBox(height: 8),

          // Instructor
          _row(l10n.appointmentInstructor, text: view.instructorName),
          const SizedBox(height: 8),

          // Department
          _row(l10n.department,
              text: view.departmentName(isTr ? 'tr' : 'en')),
          const SizedBox(height: 8),

          // Date
          _row(l10n.appointmentDate, text: appt.slotDate),
          const SizedBox(height: 8),

          // Time
          _row(l10n.appointmentTime,
              text: '${appt.startTime} - ${appt.endTime}'),

          // Topic
          if ((appt.originalTopic ?? appt.topic) != null &&
              (appt.originalTopic ?? appt.topic)!.isNotEmpty &&
              (appt.originalTopic ?? appt.topic) != '__RESCHEDULE_PROPOSAL__') ...[
            const SizedBox(height: 8),
            _row(l10n.appointmentTopic, text: appt.originalTopic ?? appt.topic),
          ],

          // Zoom link
          if (appt.zoomLink != null && appt.zoomLink!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _row(l10n.zoomLink, text: appt.zoomLink),
          ],

          // Rejection note
          if (appt.status == AppointmentStatus.rejected &&
              appt.rejectionNote != null &&
              appt.rejectionNote!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _row(l10n.rejectionReason, text: appt.rejectionNote),
          ],

          // Cancellation note
          if (appt.status == AppointmentStatus.cancelled &&
              appt.cancellationNote != null &&
              appt.cancellationNote!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _row(l10n.cancellationReason, text: appt.cancellationNote),
          ],

          const Divider(height: 24),

          // Timestamps
          if (appt.createdAt != null)
            _row('Created',
                text: _formatDateTime(appt.createdAt!)),
          if (appt.updatedAt != null) ...[
            const SizedBox(height: 4),
            _row('Updated',
                text: _formatDateTime(appt.updatedAt!)),
          ],

          const SizedBox(height: 24),

          // Delete button
          FilledButton.tonalIcon(
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: Text(
              l10n.deleteAppointment,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, {String? text, Widget? child}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: child ?? Text(text ?? '')),
      ],
    );
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.toLocal();
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAppointment),
        content: Text(l10n.deleteAppointmentConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref
          .read(appointmentRepositoryProvider)
          .deleteAppointment(view.appointment.id);
      final adminId = FirebaseAuth.instance.currentUser?.uid ?? '';
      unawaited(ref
          .read(logRepositoryProvider)
          .logAppointmentDelete(adminId, view.appointment.id));
      ref.invalidate(adminAppointmentsProvider);
      if (context.mounted) Navigator.pop(context);
    } on Exception catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.error}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
