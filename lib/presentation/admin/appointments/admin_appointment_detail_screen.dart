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

void openAdminAppointmentDetailScreen(
  BuildContext context,
  WidgetRef ref,
  AdminAppointmentView view, {
  required bool isTr,
}) {
  unawaited(Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ProviderScope(
        child: AdminAppointmentDetailScreen(view: view, isTr: isTr),
      ),
    ),
  ));
}

class AdminAppointmentDetailScreen extends ConsumerWidget {
  const AdminAppointmentDetailScreen({
    required this.view,
    required this.isTr,
    super.key,
  });

  final AdminAppointmentView view;
  final bool isTr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final appt = view.appointment;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appointmentDetails),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Status
          _row(l10n.appointmentStatus,
              child: AppointmentStatusBadge(appointment: appt)),
          const Divider(height: 24),

          // Parties
          _row(l10n.appointmentStudent, text: view.studentName),
          const SizedBox(height: 12),
          _row(l10n.appointmentInstructor, text: view.instructorName),
          const SizedBox(height: 12),
          _row(l10n.department,
              text: view.departmentName(isTr ? 'tr' : 'en')),

          const Divider(height: 24),

          // Date & time
          _row(l10n.appointmentDate, text: appt.slotDate),
          const SizedBox(height: 12),
          _row(l10n.appointmentTime,
              text: '${appt.startTime} – ${appt.endTime}'),

          // Topic
          if ((appt.originalTopic ?? appt.topic) != null &&
              (appt.originalTopic ?? appt.topic)!.isNotEmpty &&
              (appt.originalTopic ?? appt.topic) != '__RESCHEDULE_PROPOSAL__') ...[
            const SizedBox(height: 12),
            _row(l10n.appointmentTopic, text: appt.originalTopic ?? appt.topic),
          ],

          // Zoom
          if (appt.zoomLink != null && appt.zoomLink!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _row(l10n.zoomLink, text: appt.zoomLink),
          ],

          // Rejection note
          if (appt.status == AppointmentStatus.rejected &&
              appt.rejectionNote != null &&
              appt.rejectionNote!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _row(l10n.rejectionReason, text: appt.rejectionNote),
          ],

          // Cancellation note
          if (appt.status == AppointmentStatus.cancelled &&
              appt.cancellationNote != null &&
              appt.cancellationNote!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _row(l10n.cancellationReason, text: appt.cancellationNote),
          ],

          const Divider(height: 24),

          // Timestamps
          if (appt.createdAt != null)
            _row('Created', text: _formatDateTime(appt.createdAt!)),
          if (appt.updatedAt != null) ...[
            const SizedBox(height: 4),
            _row('Updated', text: _formatDateTime(appt.updatedAt!)),
          ],

          const SizedBox(height: 32),

          // Cancel (sets status=cancelled) — only if not already terminal
          if (!appt.isHistory) ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange.shade700,
                side: BorderSide(color: Colors.orange.shade700),
              ),
              onPressed: () => _openCancelConfirm(context, ref, l10n),
              icon: const Icon(Icons.cancel_outlined),
              label: Text(isTr ? 'Randevuyu İptal Et' : 'Cancel Appointment'),
            ),
            const SizedBox(height: 12),
          ],

          // Delete — navigate to confirm page
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
            onPressed: () => _openDeleteConfirm(context, ref, l10n),
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.deleteAppointment),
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
          width: 120,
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

  void _openCancelConfirm(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProviderScope(
          child: _CancelAppointmentConfirmScreen(view: view, isTr: isTr),
        ),
      ),
    ));
  }

  void _openDeleteConfirm(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProviderScope(
          child: _DeleteAppointmentConfirmScreen(view: view),
        ),
      ),
    ));
  }
}

// ---------------------------------------------------------------------------
// Cancel confirmation page
// ---------------------------------------------------------------------------

class _CancelAppointmentConfirmScreen extends ConsumerWidget {
  const _CancelAppointmentConfirmScreen({
    required this.view,
    required this.isTr,
  });

  final AdminAppointmentView view;
  final bool isTr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final borderRadius = BorderRadius.circular(8);
    final shape = RoundedRectangleBorder(borderRadius: borderRadius);

    return Scaffold(
      appBar: AppBar(
        title: Text(isTr ? 'Randevuyu İptal Et' : 'Cancel Appointment'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cancel_outlined, size: 48, color: Colors.orange.shade700),
            const SizedBox(height: 20),
            Text(
              isTr
                  ? 'Bu randevuyu iptal etmek istediğinizden emin misiniz? Randevu silinmez, iptal edilmiş olarak işaretlenir.'
                  : 'Are you sure you want to cancel this appointment? It will be marked as cancelled, not deleted.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Text(
              '${view.studentName}  ↔  ${view.instructorName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('${view.appointment.slotDate}  ${view.appointment.startTime}'),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(shape: shape),
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: shape,
                      foregroundColor: Colors.orange.shade700,
                      side: BorderSide(color: Colors.orange.shade700),
                    ),
                    onPressed: () async {
                      try {
                        await ref
                            .read(appointmentRepositoryProvider)
                            .cancel(
                              view.appointment.id,
                              cancelledBy: CancelledBy.admin,
                            );
                        ref.invalidate(adminAppointmentsProvider);
                        if (context.mounted) {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        }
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
                    },
                    child: Text(isTr ? 'İptal Et' : 'Cancel Appointment'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Delete confirmation page
// ---------------------------------------------------------------------------

class _DeleteAppointmentConfirmScreen extends ConsumerWidget {
  const _DeleteAppointmentConfirmScreen({required this.view});

  final AdminAppointmentView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final borderRadius = BorderRadius.circular(8);
    final shape = RoundedRectangleBorder(borderRadius: borderRadius);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deleteAppointment),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded,
                size: 48, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              l10n.deleteAppointmentConfirm,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Text(
              '${view.studentName}  ↔  ${view.instructorName}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('${view.appointment.slotDate}  ${view.appointment.startTime}'),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(shape: shape),
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: shape,
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    onPressed: () async {
                      try {
                        await ref
                            .read(appointmentRepositoryProvider)
                            .deleteAppointment(view.appointment.id);
                        final adminId =
                            FirebaseAuth.instance.currentUser?.uid ?? '';
                        unawaited(ref
                            .read(logRepositoryProvider)
                            .logAppointmentDelete(
                              adminId,
                              view.appointment.id,
                            ));
                        ref.invalidate(adminAppointmentsProvider);
                        if (context.mounted) {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        }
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
                    },
                    child: Text(l10n.delete),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
