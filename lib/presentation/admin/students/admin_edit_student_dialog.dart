import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';

void showAdminEditStudentDialog({
  required BuildContext context,
  required WidgetRef ref,
  required AdminStudentView view,
}) {
  unawaited(showDialog<void>(
    context: context,
    builder: (_) => ProviderScope(
      child: _EditStudentDialog(view: view),
    ),
  ));
}

class _EditStudentDialog extends ConsumerStatefulWidget {
  const _EditStudentDialog({required this.view});

  final AdminStudentView view;

  @override
  ConsumerState<_EditStudentDialog> createState() => _EditStudentDialogState();
}

class _EditStudentDialogState extends ConsumerState<_EditStudentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _studentNumberCtrl;
  String? _selectedDepartmentId;
  String? _studentNumberError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = widget.view.user;
    final student = widget.view.student;
    _firstNameCtrl = TextEditingController(text: user.firstName);
    _lastNameCtrl = TextEditingController(text: user.lastName);
    _emailCtrl = TextEditingController(text: user.email);
    _studentNumberCtrl = TextEditingController(text: student.studentNumber);
    _selectedDepartmentId = student.departmentId;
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
    final departmentsAsync = ref.watch(adminDepartmentsProvider);

    return AlertDialog(
      title: Text(l10n.editStudent),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _firstNameCtrl,
                decoration: InputDecoration(labelText: l10n.firstName),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _lastNameCtrl,
                decoration: InputDecoration(labelText: l10n.lastName),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 8),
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
              const SizedBox(height: 8),
              TextFormField(
                controller: _studentNumberCtrl,
                decoration: InputDecoration(
                  labelText: l10n.studentNumber,
                  errorText: _studentNumberError,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 8),
              departmentsAsync.when(
                data: (deps) => DropdownButtonFormField<String>(
                  initialValue: _selectedDepartmentId,
                  decoration: InputDecoration(labelText: l10n.department),
                  items: deps
                      .map(
                        (d) => DropdownMenuItem(
                          value: d.id,
                          child: Text(d.name.localized(langCode)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedDepartmentId = v),
                  validator: (v) =>
                      v == null ? l10n.pleaseSelectDepartment : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => Text(l10n.couldNotLoadDepartments),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _onSubmit,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.updateStudent),
        ),
      ],
    );
  }

  Future<void> _onSubmit() async {
    setState(() => _studentNumberError = null);

    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final student = widget.view.student;

    setState(() => _saving = true);

    try {
      // Student number uniqueness check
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

      // Save user fields
      await ref.read(userRepositoryProvider).updateUser(
        student.uid,
        {
          'firstName': _firstNameCtrl.text.trim(),
          'lastName': _lastNameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
        },
      );

      // Save student fields
      await ref.read(studentRepositoryProvider).updateStudent(
        student.uid,
        {
          'studentNumber': newNumber,
          'departmentId': _selectedDepartmentId,
        },
      );

      // Invalidate to refresh list
      ref.invalidate(adminStudentsProvider);

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.studentUpdated)),
      );
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.error}: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
