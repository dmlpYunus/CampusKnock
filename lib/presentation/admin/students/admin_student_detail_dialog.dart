import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';
import 'admin_edit_student_dialog.dart';

void showAdminStudentDetailDialog({
  required BuildContext context,
  required WidgetRef ref,
  required AdminStudentView view,
}) {
  unawaited(showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _StudentDetailSheet(view: view, parentRef: ref),
  ));
}

class _StudentDetailSheet extends StatelessWidget {
  const _StudentDetailSheet({
    required this.view,
    required this.parentRef,
  });

  final AdminStudentView view;
  final WidgetRef parentRef;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final user = view.user;
    final student = view.student;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title
          Text(
            l10n.studentDetail,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Full name
          _DetailRow(
            icon: Icons.person,
            label: '${l10n.firstName} ${l10n.lastName}',
            value: user.fullName,
          ),
          const SizedBox(height: 12),

          // Email
          _DetailRow(
            icon: Icons.email_outlined,
            label: l10n.email,
            value: user.email,
          ),
          const SizedBox(height: 12),

          // Student number
          _DetailRow(
            icon: Icons.badge_outlined,
            label: l10n.studentNumber,
            value: student.studentNumber,
          ),
          const SizedBox(height: 12),

          // Department
          _DetailRow(
            icon: Icons.school_outlined,
            label: l10n.department,
            value: view.departmentName(langCode),
          ),
          const SizedBox(height: 12),

          // Status
          _DetailRow(
            icon: Icons.circle,
            iconColor: user.isActive ? Colors.green : Colors.red,
            iconSize: 14,
            label: l10n.status,
            value: user.isActive ? l10n.active : l10n.inactive,
          ),
          const SizedBox(height: 12),

          // Created at
          _DetailRow(
            icon: Icons.calendar_today_outlined,
            label: l10n.accountCreatedAt,
            value: user.createdAt != null
                ? DateFormat.yMMMd(langCode).format(user.createdAt!)
                : l10n.notAvailable,
          ),
          const SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    showAdminEditStudentDialog(
                      context: context,
                      ref: parentRef,
                      view: view,
                    );
                  },
                  icon: const Icon(Icons.edit),
                  label: Text(l10n.edit),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _toggleActive(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        user.isActive ? Colors.red[400] : Colors.green[400],
                    foregroundColor: Colors.white,
                  ),
                  icon: Icon(
                    user.isActive ? Icons.block : Icons.check_circle,
                  ),
                  label: Text(
                    user.isActive ? l10n.deactivate : l10n.activate,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _toggleActive(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final user = view.user;
    final action = user.isActive ? l10n.deactivate : l10n.activate;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.activateUser(action, user.fullName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      final newActive = !user.isActive;
      await parentRef.read(userRepositoryProvider).updateUser(
        user.uid,
        {'isActive': newActive},
      );
      final adminId = FirebaseAuth.instance.currentUser?.uid ?? '';
      unawaited(parentRef
          .read(logRepositoryProvider)
          .logStudentToggleActive(adminId, user.uid, newValue: newActive));
      parentRef.invalidate(adminStudentsProvider);
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
    this.iconSize,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? iconColor;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: iconSize ?? 20, color: iconColor ?? Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
