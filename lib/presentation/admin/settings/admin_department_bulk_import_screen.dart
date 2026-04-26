import 'dart:async';
import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/utils/department_csv_parser.dart';
import '../../../data/models/department_model.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';

/// Expected CSV columns (in order):
/// id, name_tr, name_en
///
/// Example:
/// id,name_tr,name_en
/// dept_computer_engineering,Bilgisayar Mühendisliği,Computer Engineering

void openAdminDepartmentBulkImportScreen(BuildContext context) {
  unawaited(Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => const ProviderScope(
        child: AdminDepartmentBulkImportScreen(),
      ),
    ),
  ));
}

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class AdminDepartmentBulkImportScreen extends ConsumerStatefulWidget {
  const AdminDepartmentBulkImportScreen({super.key});

  @override
  ConsumerState<AdminDepartmentBulkImportScreen> createState() =>
      _AdminDepartmentBulkImportScreenState();
}

class _AdminDepartmentBulkImportScreenState
    extends ConsumerState<AdminDepartmentBulkImportScreen> {
  List<DepartmentCsvRow> _rows = [];
  bool _importing = false;
  int _imported = 0;
  int _total = 0;
  final List<String> _importErrors = [];
  bool _done = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final bytes = result.files.first.bytes;
    if (bytes == null) return;

    // Fetch existing department IDs to detect overwrites
    final existing =
        await ref.read(departmentRepositoryProvider).getDepartments();
    final existingIds = existing.map((d) => d.id).toSet();

    final content = utf8.decode(bytes, allowMalformed: true);
    final rawRows = Csv(lineDelimiter: '\n').decode(content);
    if (rawRows.isEmpty) return;

    final parsed = DepartmentCsvParser.parse(rawRows, existingIds: existingIds);

    setState(() {
      _rows = parsed;
      _importing = false;
      _imported = 0;
      _importErrors.clear();
      _done = false;
    });
  }

  Future<void> _startImport() async {
    final validRows = _rows.where((r) => r.isValid).toList();
    if (validRows.isEmpty) return;

    setState(() {
      _importing = true;
      _imported = 0;
      _total = validRows.length;
      _importErrors.clear();
      _done = false;
    });

    final repo = ref.read(departmentRepositoryProvider);

    for (final row in validRows) {
      try {
        final dept = DepartmentModel(
          id: row.id,
          name: LocalizedString(tr: row.nameTr, en: row.nameEn),
          createdBy: 'csv_import',
          createdAt: DateTime.now(),
        );
        await repo.createDepartmentWithId(dept);
        if (mounted) setState(() => _imported++);
      } on Exception catch (e) {
        _importErrors.add('${row.id}: $e');
        if (mounted) setState(() => _imported++);
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    if (mounted) {
      setState(() {
        _importing = false;
        _done = true;
      });
      ref.invalidate(adminDepartmentsStreamProvider);
      ref.invalidate(adminDepartmentsProvider);
      final adminId = FirebaseAuth.instance.currentUser?.uid ?? '';
      unawaited(ref
          .read(logRepositoryProvider)
          .logDepartmentImport(adminId, count: _imported));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final validCount = _rows.where((r) => r.isValid).length;
    final invalidCount = _rows.where((r) => !r.isValid).length;
    final overwriteCount = _rows.where((r) => r.isValid && r.isOverwrite).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bulkImportDepartments),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // CSV format info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.departmentCsvFormat,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'id,name_tr,name_en\ndept_computer_engineering,Bilgisayar Mühendisliği,Computer Engineering',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          OutlinedButton.icon(
            onPressed: _importing ? null : _pickFile,
            icon: const Icon(Icons.upload_file),
            label: Text(l10n.selectCsvFile),
          ),

          // Preview
          if (_rows.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_rows.length} rows  •  ✓ $validCount valid  •  ✗ $invalidCount invalid'
                    '${overwriteCount > 0 ? '  •  ↻ $overwriteCount overwrite' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                if (invalidCount > 0)
                  TextButton.icon(
                    onPressed: () {
                      final errors = _rows
                          .where((r) => r.error != null)
                          .map((r) => r.error!)
                          .join('\n');
                      unawaited(
                          Clipboard.setData(ClipboardData(text: errors)));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Hatalar kopyalandı')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('Hataları Kopyala'),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(_rows.length, (i) {
              final row = _rows[i];
              Color? subtitleColor;
              IconData icon;
              Color iconColor;

              if (!row.isValid) {
                icon = Icons.error;
                iconColor = Colors.red;
                subtitleColor = Colors.red;
              } else if (row.isOverwrite) {
                icon = Icons.update;
                iconColor = Colors.orange;
                subtitleColor = Colors.orange;
              } else {
                icon = Icons.check_circle;
                iconColor = Colors.green;
              }

              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(icon, color: iconColor, size: 20),
                title: Text(
                  '${row.id}  •  ${row.nameTr} / ${row.nameEn}',
                  style: const TextStyle(fontSize: 13),
                ),
                subtitle: row.error != null
                    ? SelectableText(
                        row.error!,
                        style:
                            TextStyle(color: subtitleColor, fontSize: 11),
                      )
                    : row.isOverwrite
                        ? Text(
                            'Mevcut kayıt üzerine yazılacak',
                            style:
                                TextStyle(color: subtitleColor, fontSize: 11),
                          )
                        : null,
              );
            }),
          ],

          // Import progress
          if (_importing || _done) ...[
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: _total > 0 ? _imported / _total : null,
            ),
            const SizedBox(height: 8),
            Text('$_imported / $_total',
                style: const TextStyle(fontWeight: FontWeight.w500)),
            if (_done && _importErrors.isEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l10n.departmentImportSuccess(validCount),
                style: const TextStyle(
                    color: Colors.green, fontWeight: FontWeight.bold),
              ),
            ],
            if (_importErrors.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.importErrors,
                      style: const TextStyle(
                          color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      final all = _importErrors.join('\n');
                      unawaited(
                          Clipboard.setData(ClipboardData(text: all)));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Hatalar kopyalandı')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('Tümünü Kopyala'),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  ),
                ],
              ),
              ..._importErrors.map(
                (e) => SelectableText(e,
                    style:
                        const TextStyle(color: Colors.red, fontSize: 12)),
              ),
            ],
          ],

          // Start import button
          if (_rows.isNotEmpty && !_done) ...[
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed:
                    _importing || validCount == 0 ? null : _startImport,
                icon: _importing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.cloud_upload),
                label: Text(
                  _importing
                      ? l10n.importProgress
                      : '${l10n.importCsv} ($validCount)',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
