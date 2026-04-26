import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';

void openAdminEditInstructorScreen({
  required BuildContext context,
  required WidgetRef ref,
  required AdminInstructorView view,
}) {
  unawaited(Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ProviderScope(
        child: AdminEditInstructorScreen(view: view),
      ),
    ),
  ));
}

class AdminEditInstructorScreen extends ConsumerStatefulWidget {
  const AdminEditInstructorScreen({required this.view, super.key});

  final AdminInstructorView view;

  @override
  ConsumerState<AdminEditInstructorScreen> createState() =>
      _AdminEditInstructorScreenState();
}

class _AdminEditInstructorScreenState
    extends ConsumerState<AdminEditInstructorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _emailCtrl;
  late String? _selectedTitle;
  late String? _selectedDepartmentId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _firstNameCtrl = TextEditingController(text: widget.view.user.firstName);
    _lastNameCtrl = TextEditingController(text: widget.view.user.lastName);
    _emailCtrl = TextEditingController(text: widget.view.user.email);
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

  List<String> _titleKeys(AppLocalizations l10n) => [
        l10n.dr,
        l10n.prof,
        l10n.assocProf,
        l10n.assistProf,
        l10n.lecturer,
        l10n.researchAssistant,
      ];

  /// Saklanan title değerini (TR veya EN) mevcut locale'deki karşılığına çevirir.
  String? _normalizeTitle(String? stored, List<String> titles, AppLocalizations l10n) {
    if (stored == null) return null;
    if (titles.contains(stored)) return stored;
    final variants = <String, int>{
      'Dr.': 0,
      l10n.dr: 0,
      'Prof. Dr.': 1, 'Prof.': 1,
      l10n.prof: 1,
      'Doç. Dr.': 2, 'Assoc. Prof. Dr.': 2,
      l10n.assocProf: 2,
      'Dr. Öğr. Üyesi': 3, 'Asst. Prof. Dr.': 3,
      l10n.assistProf: 3,
      'Öğr. Gör.': 4, 'Lecturer': 4,
      l10n.lecturer: 4,
      'Arş. Gör.': 5, 'Research Assistant': 5,
      l10n.researchAssistant: 5,
    };
    final idx = variants[stored];
    if (idx != null && idx < titles.length) return titles[idx];
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final titles = _titleKeys(l10n);
    final departmentsAsync = ref.watch(adminDepartmentsProvider);
    final langCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editInstructor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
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
                  const SizedBox(width: 12),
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
              const SizedBox(height: 16),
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
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _normalizeTitle(_selectedTitle, titles, l10n),
                decoration: InputDecoration(labelText: l10n.title),
                items: titles
                    .map((t) =>
                        DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedTitle = v),
                validator: (v) =>
                    v == null || v.isEmpty ? l10n.required : null,
              ),
              const SizedBox(height: 16),
              departmentsAsync.when(
                data: (deps) {
                  final validIds = deps.map((d) => d.id).toSet();
                  final effectiveId = validIds.contains(_selectedDepartmentId)
                      ? _selectedDepartmentId
                      : null;
                  return DropdownButtonFormField<String>(
                    key: ValueKey(effectiveId),
                    initialValue: effectiveId,
                    decoration: InputDecoration(labelText: l10n.department),
                    hint: Text(langCode == 'tr' ? 'Bölüm seçin' : 'Select department'),
                    items: deps
                        .map((d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(d.name.localized(langCode)),
                            ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedDepartmentId = v),
                    validator: (v) => v == null ? l10n.required : null,
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => Text(l10n.couldNotLoadDepartments),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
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
        ),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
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

      ref.invalidate(adminInstructorsProvider);

      if (mounted) {
        Navigator.pop(context);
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
            content: Text('${l10n.error}: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _saving = false);
      }
    }
  }
}
