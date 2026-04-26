import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/department_model.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import 'admin_department_bulk_import_screen.dart';

void openAdminDepartmentsScreen(BuildContext context) {
  unawaited(Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => const AdminDepartmentsScreen()),
  ));
}

class AdminDepartmentsScreen extends ConsumerStatefulWidget {
  const AdminDepartmentsScreen({super.key});

  @override
  ConsumerState<AdminDepartmentsScreen> createState() =>
      _AdminDepartmentsScreenState();
}

class _AdminDepartmentsScreenState
    extends ConsumerState<AdminDepartmentsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final departmentsAsync = ref.watch(adminDepartmentsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.departments),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
      ),
      body: departmentsAsync.when(
        data: (all) {
          final departments = _query.isEmpty
              ? all
              : all
                  .where((d) =>
                      d.name.tr.toLowerCase().contains(_query) ||
                      d.name.en.toLowerCase().contains(_query))
                  .toList();

          if (all.isEmpty) return Center(child: Text(l10n.noData));
          if (departments.isEmpty) {
            return Center(child: Text(l10n.noSearchResults));
          }

          return ListView.separated(
            itemCount: departments.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final dept = departments[i];
              return ListTile(
                title: Text(dept.name.localized(langCode)),
                subtitle: Text(
                  langCode == 'tr' ? dept.name.en : dept.name.tr,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: l10n.edit,
                      onPressed: () => _openForm(context, ref, dept: dept),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.red),
                      tooltip: l10n.delete,
                      onPressed: () =>
                          _confirmDelete(context, ref, dept, l10n),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('${l10n.error}: $e')),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'bulk_import_dept',
            onPressed: () => openAdminDepartmentBulkImportScreen(context),
            tooltip: l10n.bulkImportDepartments,
            child: const Icon(Icons.upload_file),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'add_dept',
            onPressed: () => _openForm(context, ref),
            tooltip: l10n.addDepartment,
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  void _openForm(BuildContext context, WidgetRef ref,
      {DepartmentModel? dept}) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminDepartmentFormScreen(existing: dept),
      ),
    ));
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    DepartmentModel dept,
    AppLocalizations l10n,
  ) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _DeleteDepartmentConfirmScreen(dept: dept),
      ),
    ));
  }
}

// ---------------------------------------------------------------------------
// Add / Edit form
// ---------------------------------------------------------------------------

class AdminDepartmentFormScreen extends ConsumerStatefulWidget {
  const AdminDepartmentFormScreen({super.key, this.existing});

  final DepartmentModel? existing;

  @override
  ConsumerState<AdminDepartmentFormScreen> createState() =>
      _AdminDepartmentFormScreenState();
}

class _AdminDepartmentFormScreenState
    extends ConsumerState<AdminDepartmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _idCtrl;
  late final TextEditingController _trCtrl;
  late final TextEditingController _enCtrl;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _idCtrl = TextEditingController();
    _trCtrl = TextEditingController(text: widget.existing?.name.tr ?? '');
    _enCtrl = TextEditingController(text: widget.existing?.name.en ?? '');
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _trCtrl.dispose();
    _enCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? l10n.editDepartment : l10n.addDepartment),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (!_isEdit) ...[
                TextFormField(
                  controller: _idCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.documentIdOptional,
                    hintText: 'dept_computer_engineering',
                    border: const OutlineInputBorder(),
                    helperText: l10n.documentIdHelper,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _trCtrl,
                decoration: InputDecoration(
                  labelText: l10n.departmentNameTr,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _enCtrl,
                decoration: InputDecoration(
                  labelText: l10n.departmentNameEn,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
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
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final l10n = AppLocalizations.of(context)!;
    final tr = _trCtrl.text.trim();
    final en = _enCtrl.text.trim();
    final repo = ref.read(departmentRepositoryProvider);

    final adminId = FirebaseAuth.instance.currentUser?.uid ?? '';
    try {
      if (_isEdit) {
        await repo.updateDepartment(
          widget.existing!.id,
          LocalizedString(tr: tr, en: en),
        );
        unawaited(ref
            .read(logRepositoryProvider)
            .logDepartmentUpdate(adminId, widget.existing!.id));
      } else {
        final customId = _idCtrl.text.trim();
        final dept = DepartmentModel(
          id: customId,
          name: LocalizedString(tr: tr, en: en),
          createdBy: adminId,
          createdAt: DateTime.now(),
        );
        if (customId.isNotEmpty) {
          await repo.createDepartmentWithId(dept);
        } else {
          await repo.createDepartment(dept);
        }
        unawaited(ref
            .read(logRepositoryProvider)
            .logDepartmentCreate(adminId, tr));
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.success),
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

// ---------------------------------------------------------------------------
// Delete confirmation page
// ---------------------------------------------------------------------------

class _DeleteDepartmentConfirmScreen extends ConsumerWidget {
  const _DeleteDepartmentConfirmScreen({required this.dept});

  final DepartmentModel dept;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deleteDepartment),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded,
                size: 48, color: Colors.orange),
            const SizedBox(height: 20),
            Text(
              l10n.deleteDepartmentConfirm(
                  '${dept.name.tr} / ${dept.name.en}'),
              style: Theme.of(context).textTheme.bodyLarge,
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
                        backgroundColor: Colors.red),
                    onPressed: () async {
                      final adminId =
                          FirebaseAuth.instance.currentUser?.uid ?? '';
                      await ref
                          .read(departmentRepositoryProvider)
                          .deleteDepartment(dept.id);
                      unawaited(ref
                          .read(logRepositoryProvider)
                          .logDepartmentDelete(adminId, dept.id));
                      if (context.mounted) Navigator.pop(context);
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
