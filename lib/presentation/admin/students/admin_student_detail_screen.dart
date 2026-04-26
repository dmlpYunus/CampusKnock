import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';

void openAdminStudentDetailScreen({
  required BuildContext context,
  required WidgetRef ref,
  required AdminStudentView view,
}) {
  unawaited(Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ProviderScope(
        child: AdminStudentDetailScreen(view: view),
      ),
    ),
  ));
}

class AdminStudentDetailScreen extends ConsumerStatefulWidget {
  const AdminStudentDetailScreen({required this.view, super.key});

  final AdminStudentView view;

  @override
  ConsumerState<AdminStudentDetailScreen> createState() =>
      _AdminStudentDetailScreenState();
}

class _AdminStudentDetailScreenState
    extends ConsumerState<AdminStudentDetailScreen> {
  bool _editing = false;

  // Edit form
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _studentNumberCtrl;
  String? _selectedDepartmentId;
  String? _studentNumberError;
  bool _saving = false;

  late AdminStudentView _view;

  @override
  void initState() {
    super.initState();
    _view = widget.view;
    _initControllers(_view);
  }

  void _initControllers(AdminStudentView v) {
    _firstNameCtrl = TextEditingController(text: v.user.firstName);
    _lastNameCtrl = TextEditingController(text: v.user.lastName);
    _emailCtrl = TextEditingController(text: v.user.email);
    _studentNumberCtrl = TextEditingController(text: v.student.studentNumber);
    _selectedDepartmentId = v.student.departmentId;
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _studentNumberCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? l10n.editStudent : l10n.studentDetail),
        actions: [
          if (!_editing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.edit,
              onPressed: () => setState(() => _editing = true),
            ),
          if (_editing)
            TextButton(
              onPressed: () => setState(() {
                _editing = false;
                // Reset controllers
                _firstNameCtrl.text = _view.user.firstName;
                _lastNameCtrl.text = _view.user.lastName;
                _emailCtrl.text = _view.user.email;
                _studentNumberCtrl.text = _view.student.studentNumber;
                _selectedDepartmentId = _view.student.departmentId;
                _studentNumberError = null;
              }),
              child: Text(l10n.cancel),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: _editing ? _buildEditForm(l10n, langCode, colorScheme)
            : _buildDetailView(l10n, langCode, theme, colorScheme),
      ),
    );
  }

  Widget _buildDetailView(
    AppLocalizations l10n,
    String langCode,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final user = _view.user;
    final student = _view.student;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar + name header
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: colorScheme.primaryContainer,
                child: Text(
                  _initials(user.fullName),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.fullName,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: user.isActive
                      ? Colors.green.withValues(alpha: 0.15)
                      : Colors.red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user.isActive ? l10n.active : l10n.inactive,
                  style: TextStyle(
                    color: user.isActive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // Info cards
        _InfoTile(icon: Icons.email_outlined, label: l10n.email, value: user.email),
        _InfoTile(icon: Icons.badge_outlined, label: l10n.studentNumber, value: student.studentNumber),
        _InfoTile(icon: Icons.school_outlined, label: l10n.department, value: _view.departmentName(langCode)),
        _InfoTile(
          icon: Icons.calendar_today_outlined,
          label: l10n.accountCreatedAt,
          value: user.createdAt != null
              ? DateFormat.yMMMd(langCode).format(user.createdAt!)
              : l10n.notAvailable,
        ),
        const SizedBox(height: 28),

        // Activate / deactivate
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _toggleActive(context, l10n),
            style: OutlinedButton.styleFrom(
              foregroundColor: user.isActive ? Colors.red : Colors.green,
              side: BorderSide(
                color: user.isActive ? Colors.red : Colors.green,
              ),
            ),
            icon: Icon(user.isActive ? Icons.block : Icons.check_circle),
            label: Text(user.isActive ? l10n.deactivate : l10n.activate),
          ),
        ),
      ],
    );
  }

  Widget _buildEditForm(
    AppLocalizations l10n,
    String langCode,
    ColorScheme colorScheme,
  ) {
    final departmentsAsync = ref.watch(adminDepartmentsProvider);

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _firstNameCtrl,
                  decoration: InputDecoration(labelText: l10n.firstName),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.required : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _lastNameCtrl,
                  decoration: InputDecoration(labelText: l10n.lastName),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.required : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailCtrl,
            decoration: InputDecoration(labelText: l10n.email),
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return l10n.required;
              if (!v.contains('@')) return l10n.invalidEmail;
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _studentNumberCtrl,
            decoration: InputDecoration(
              labelText: l10n.studentNumber,
              errorText: _studentNumberError,
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? l10n.required : null,
          ),
          const SizedBox(height: 12),
          departmentsAsync.when(
            data: (deps) => DropdownButtonFormField<String>(
              initialValue: _selectedDepartmentId,
              decoration: InputDecoration(labelText: l10n.department),
              items: deps
                  .map((d) => DropdownMenuItem(
                        value: d.id,
                        child: Text(d.name.localized(langCode)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedDepartmentId = v),
              validator: (v) => v == null ? l10n.pleaseSelectDepartment : null,
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => Text(l10n.couldNotLoadDepartments),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _onSave,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.save),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onSave() async {
    setState(() => _studentNumberError = null);
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final student = _view.student;
    setState(() => _saving = true);

    try {
      final newNumber = _studentNumberCtrl.text.trim();
      final isTaken = await ref
          .read(studentRepositoryProvider)
          .isStudentNumberTaken(newNumber, excludeUid: student.uid);
      if (isTaken) {
        setState(() {
          _studentNumberError = l10n.studentNumberExists;
          _saving = false;
        });
        return;
      }

      await ref.read(userRepositoryProvider).updateUser(student.uid, {
        'firstName': _firstNameCtrl.text.trim(),
        'lastName': _lastNameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
      });
      await ref.read(studentRepositoryProvider).updateStudent(student.uid, {
        'studentNumber': newNumber,
        'departmentId': _selectedDepartmentId,
      });

      ref.invalidate(adminStudentsProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.studentUpdated)),
      );
      setState(() => _editing = false);
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.error}: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toggleActive(BuildContext context, AppLocalizations l10n) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProviderScope(
          child: _ToggleStudentActiveScreen(view: _view),
        ),
      ),
    ));
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '?';
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                Text(value, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Toggle student active confirm screen
// ---------------------------------------------------------------------------

class _ToggleStudentActiveScreen extends ConsumerWidget {
  const _ToggleStudentActiveScreen({required this.view});

  final AdminStudentView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = view.user;
    final action = user.isActive ? l10n.deactivate : l10n.activate;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.confirmAction),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              user.isActive ? Icons.block : Icons.check_circle,
              size: 48,
              color: user.isActive ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 20),
            Text(
              l10n.activateUser(action, user.fullName),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          user.isActive ? Colors.red : Colors.green,
                    ),
                    onPressed: () async {
                      final newActive = !user.isActive;
                      await ref.read(userRepositoryProvider).updateUser(
                        user.uid,
                        {
                          'isActive': newActive,
                          if (!newActive) 'fcmTokens': <String>[],
                        },
                      );
                      final adminId =
                          FirebaseAuth.instance.currentUser?.uid ?? '';
                      unawaited(ref
                          .read(logRepositoryProvider)
                          .logStudentToggleActive(
                            adminId,
                            user.uid,
                            newValue: newActive,
                          ));
                      ref.invalidate(adminStudentsProvider);
                      if (context.mounted) {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      }
                    },
                    child: Text(action),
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
