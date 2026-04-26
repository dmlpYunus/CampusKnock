import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/settings_model.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import 'admin_departments_screen.dart';
import 'admin_rejection_reasons_screen.dart';

class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settingsAsync = ref.watch(adminGlobalSettingsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // System settings
          Text(
            l10n.systemSettings,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          settingsAsync.when(
            data: (settings) => _SystemSettingsForm(settings: settings),
            loading: () => const CircularProgressIndicator(),
            error: (e, _) => Text('${l10n.error}: $e'),
          ),
          const Divider(height: 32),

          // Departments navigation
          Text(
            l10n.departments,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.school_outlined),
            title: Text(l10n.departments),
            subtitle: Text(
              l10n.addDepartment,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openAdminDepartmentsScreen(context),
          ),
          const Divider(height: 32),

          // Rejection/cancellation reasons navigation
          Text(
            l10n.rejectionCancellationReasons,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.cancel_outlined),
            title: Text(l10n.rejectionCancellationReasons),
            subtitle: Text(
              l10n.addReason,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openAdminRejectionReasonsScreen(context),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// System settings form with dirty-state save button
// ---------------------------------------------------------------------------

class _SystemSettingsForm extends ConsumerStatefulWidget {
  const _SystemSettingsForm({required this.settings});

  final GlobalSettings settings;

  @override
  ConsumerState<_SystemSettingsForm> createState() =>
      _SystemSettingsFormState();
}

class _SystemSettingsFormState extends ConsumerState<_SystemSettingsForm> {
  late TextEditingController _maxController;
  late TextEditingController _deadlineController;
  late TextEditingController _nearController;
  late TextEditingController _midController;
  late bool _deadlineEnabled;
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _deadlineEnabled = widget.settings.deadlineEnabled;
    _maxController = TextEditingController(
      text: widget.settings.maxActiveAppointmentsPerInstructor.toString(),
    );
    _deadlineController = TextEditingController(
      text: widget.settings.responseDeadlineHours.toString(),
    );
    _nearController = TextEditingController(
      text: widget.settings.deadlineNearMinutes.toString(),
    );
    _midController = TextEditingController(
      text: widget.settings.deadlineMidMinutes.toString(),
    );
    _maxController.addListener(_onChanged);
    _deadlineController.addListener(_onChanged);
    _nearController.addListener(_onChanged);
    _midController.addListener(_onChanged);
  }

  void _onChanged() {
    final maxVal = int.tryParse(_maxController.text);
    final deadlineVal = int.tryParse(_deadlineController.text);
    final nearVal = int.tryParse(_nearController.text);
    final midVal = int.tryParse(_midController.text);
    final s = widget.settings;
    final dirty = maxVal != null &&
        deadlineVal != null &&
        nearVal != null &&
        midVal != null &&
        (maxVal != s.maxActiveAppointmentsPerInstructor ||
            deadlineVal != s.responseDeadlineHours ||
            nearVal != s.deadlineNearMinutes ||
            midVal != s.deadlineMidMinutes ||
            _deadlineEnabled != s.deadlineEnabled);
    if (dirty != _isDirty) setState(() => _isDirty = dirty);
  }

  @override
  void dispose() {
    _maxController.dispose();
    _deadlineController.dispose();
    _nearController.dispose();
    _midController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Max active appointments
        _SettingsRow(
          label: l10n.maxActiveAppointmentsPerInstructor,
          controller: _maxController,
        ),
        const SizedBox(height: 12),

        // Deadline toggle
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.deadlineEnabled),
          subtitle: Text(
            l10n.deadlineEnabledSubtitle,
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          value: _deadlineEnabled,
          onChanged: (v) {
            setState(() => _deadlineEnabled = v);
            _onChanged();
          },
        ),

        // Deadline inputs — visible only when enabled
        if (_deadlineEnabled) ...[
          const SizedBox(height: 4),
          _SettingsRow(label: l10n.deadlineNear, controller: _nearController),
          const SizedBox(height: 8),
          _SettingsRow(label: l10n.deadlineMid, controller: _midController),
          const SizedBox(height: 8),
          _SettingsRow(label: l10n.deadlineFar, controller: _deadlineController),
        ],

        const SizedBox(height: 12),

        // Info text
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline,
                size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.deadlineSettingsInfo,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _isDirty ? _save : null,
            child: Text(l10n.saveSettings),
          ),
        ),
      ],
    );
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final max = int.tryParse(_maxController.text);
    final deadline = int.tryParse(_deadlineController.text);
    final near = int.tryParse(_nearController.text);
    final mid = int.tryParse(_midController.text);
    if (max == null || deadline == null || near == null || mid == null) return;

    unawaited(ref.read(settingsRepositoryProvider).updateGlobalSettings(
          widget.settings.copyWith(
            maxActiveAppointmentsPerInstructor: max,
            deadlineEnabled: _deadlineEnabled,
            deadlineNearMinutes: near,
            deadlineMidMinutes: mid,
            responseDeadlineHours: deadline,
          ),
        ));
    setState(() => _isDirty = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.settingsSaved),
        backgroundColor: Colors.green,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        SizedBox(
          width: 80,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ),
      ],
    );
  }
}
