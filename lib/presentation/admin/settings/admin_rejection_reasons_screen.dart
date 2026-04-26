import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/department_model.dart';
import '../../../data/models/rejection_reason_model.dart';
import '../../shared/providers/auth_providers.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import 'admin_rejection_reasons_bulk_import_screen.dart';

void openAdminRejectionReasonsScreen(BuildContext context) {
  unawaited(Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => const AdminRejectionReasonsScreen()),
  ));
}

class AdminRejectionReasonsScreen extends ConsumerStatefulWidget {
  const AdminRejectionReasonsScreen({super.key});

  @override
  ConsumerState<AdminRejectionReasonsScreen> createState() =>
      _AdminRejectionReasonsScreenState();
}

class _AdminRejectionReasonsScreenState
    extends ConsumerState<AdminRejectionReasonsScreen> {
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
    final reasonsAsync = ref.watch(adminRejectionReasonsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.rejectionCancellationReasons),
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
      body: reasonsAsync.when(
        data: (all) {
          final reasons = _query.isEmpty
              ? all
              : all
                  .where((r) =>
                      r.label.tr.toLowerCase().contains(_query) ||
                      r.label.en.toLowerCase().contains(_query))
                  .toList();

          if (all.isEmpty) return Center(child: Text(l10n.noData));
          if (reasons.isEmpty) {
            return Center(child: Text(l10n.noSearchResults));
          }

          return ListView.separated(
            itemCount: reasons.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final reason = reasons[i];
              final typeLabel = reason.type == RejectionReasonType.rejection
                  ? l10n.rejectionLabel
                  : l10n.cancellationLabel;
              final mainLabel = langCode == 'tr'
                  ? reason.label.tr
                  : reason.label.en;
              final subLabel = langCode == 'tr'
                  ? reason.label.en
                  : reason.label.tr;

              return ListTile(
                title: Text(mainLabel),
                subtitle: Text('$subLabel  •  $typeLabel'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: l10n.delete,
                  onPressed: () =>
                      _confirmDelete(context, ref, reason, l10n),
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
            heroTag: 'bulk_import_reasons',
            onPressed: () =>
                openAdminRejectionReasonsBulkImportScreen(context),
            tooltip: l10n.bulkImport,
            child: const Icon(Icons.upload_file),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'add_reason',
            onPressed: () => _openAddForm(context, ref),
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  void _openAddForm(BuildContext context, WidgetRef ref) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
          builder: (_) => const AdminRejectionReasonFormScreen()),
    ));
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    RejectionReasonModel reason,
    AppLocalizations l10n,
  ) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _DeleteReasonConfirmScreen(reason: reason),
      ),
    ));
  }
}

// ---------------------------------------------------------------------------
// Add form
// ---------------------------------------------------------------------------

class AdminRejectionReasonFormScreen extends ConsumerStatefulWidget {
  const AdminRejectionReasonFormScreen({super.key});

  @override
  ConsumerState<AdminRejectionReasonFormScreen> createState() =>
      _AdminRejectionReasonFormScreenState();
}

class _AdminRejectionReasonFormScreenState
    extends ConsumerState<AdminRejectionReasonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _trCtrl = TextEditingController();
  final _enCtrl = TextEditingController();
  RejectionReasonType _type = RejectionReasonType.rejection;
  bool _saving = false;

  @override
  void dispose() {
    _trCtrl.dispose();
    _enCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addReason),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _trCtrl,
                decoration: InputDecoration(
                  labelText: l10n.turkishLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _enCtrl,
                decoration: InputDecoration(
                  labelText: l10n.englishLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<RejectionReasonType>(
                initialValue: _type,
                decoration: InputDecoration(
                  labelText: l10n.appointmentStatus,
                  border: const OutlineInputBorder(),
                ),
                items: RejectionReasonType.values
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(
                          t == RejectionReasonType.rejection
                              ? l10n.rejectionLabel
                              : l10n.cancellationLabel,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _type = v!),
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
                      : Text(l10n.add),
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
    final user = ref.read(currentUserProvider).asData?.value;

    final adminId = FirebaseAuth.instance.currentUser?.uid ?? '';
    try {
      await ref.read(settingsRepositoryProvider).addRejectionReason(
            RejectionReasonModel(
              id: '',
              label: LocalizedString(
                tr: _trCtrl.text.trim(),
                en: _enCtrl.text.trim(),
              ),
              type: _type,
              createdBy: user?.uid ?? '',
            ),
          );
      unawaited(ref
          .read(logRepositoryProvider)
          .logRejectionReasonCreate(adminId, _trCtrl.text.trim()));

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

class _DeleteReasonConfirmScreen extends ConsumerWidget {
  const _DeleteReasonConfirmScreen({required this.reason});

  final RejectionReasonModel reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deleteReason),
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
              '"${reason.label.tr} / ${reason.label.en}"',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.confirmAction,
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
                          .read(settingsRepositoryProvider)
                          .deleteRejectionReason(reason.id);
                      unawaited(ref
                          .read(logRepositoryProvider)
                          .logRejectionReasonDelete(adminId, reason.id));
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
