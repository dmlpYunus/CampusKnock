import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';

Future<void> showAdminEditInstructorDialog({
  required BuildContext context,
  required WidgetRef ref,
  required AdminInstructorView view,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _EditInstructorDialog(view: view, ref: ref),
  );
}

class _EditInstructorDialog extends ConsumerStatefulWidget {
  const _EditInstructorDialog({required this.view, required this.ref});

  final AdminInstructorView view;
  final WidgetRef ref;

  @override
  ConsumerState<_EditInstructorDialog> createState() =>
      _EditInstructorDialogState();
}

class _EditInstructorDialogState
    extends ConsumerState<_EditInstructorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _emailCtrl;
  late String? _selectedTitle;
  late String? _selectedDepartmentId;
  bool _loading = false;

  List<String> _titleKeys(AppLocalizations l10n) => [
        l10n.dr,
        l10n.prof,
        l10n.assocProf,
        l10n.assistProf,
        l10n.lecturer,
        l10n.researchAssistant,
      ];

  @override
  void initState() {
    super.initState();
    _firstNameCtrl =
        TextEditingController(text: widget.view.user.firstName);
    _lastNameCtrl =
        TextEditingController(text: widget.view.user.lastName);
    _emailCtrl =
        TextEditingController(text: widget.view.user.email);
    _selectedTitle = widget.view.instructor.title;
    _selectedDepartmentId = widget.view.instructor.departmentId;
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final uid = widget.view.user.uid;
      await Future.wait([
        ref.read(userRepositoryProvider).updateUser(uid, {
          'firstName': _firstNameCtrl.text.trim(),
          'lastName': _lastNameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
        }),
        ref.read(instructorRepositoryProvider).updateInstructor(uid, {
          'title': _selectedTitle,
          'departmentId': _selectedDepartmentId,
        }),
      ]);

      if (mounted) {
        Navigator.pop(context);
        ref.invalidate(adminInstructorsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.instructorUpdated),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.error}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final titles = _titleKeys(l10n);
    final departmentsAsync = ref.watch(adminDepartmentsProvider);

    return AlertDialog(
      title: Text(l10n.editInstructor),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _firstNameCtrl,
                        decoration:
                            InputDecoration(labelText: l10n.firstName),
                        validator: (v) =>
                            v == null || v.trim().isEmpty
                                ? l10n.required
                                : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _lastNameCtrl,
                        decoration:
                            InputDecoration(labelText: l10n.lastName),
                        validator: (v) =>
                            v == null || v.trim().isEmpty
                                ? l10n.required
                                : null,
                      ),
                    ),
                  ],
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
                DropdownButtonFormField<String>(
                  initialValue: titles.contains(_selectedTitle)
                      ? _selectedTitle
                      : null,
                  decoration: InputDecoration(labelText: l10n.title),
                  items: titles
                      .map((t) =>
                          DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedTitle = v),
                  validator: (v) =>
                      v == null || v.isEmpty ? l10n.required : null,
                ),
                const SizedBox(height: 8),
                departmentsAsync.when(
                  data: (deps) => DropdownButtonFormField<String>(
                    initialValue: _selectedDepartmentId,
                    decoration:
                        InputDecoration(labelText: l10n.department),
                    items: deps
                        .map((d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(d.name.en),
                            ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedDepartmentId = v),
                    validator: (v) =>
                        v == null ? l10n.required : null,
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) =>
                      Text(l10n.couldNotLoadDepartments),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}
