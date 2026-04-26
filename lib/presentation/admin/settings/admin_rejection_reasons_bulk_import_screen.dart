import 'dart:async';
import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/department_model.dart';
import '../../../data/models/rejection_reason_model.dart';
import '../../shared/providers/auth_providers.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';

/// Expected CSV columns (in order):
/// type, label_tr, label_en
///
/// type must be "rejection" or "cancellation"
///
/// Example:
/// type,label_tr,label_en
/// rejection,Program çakışması,Schedule conflict
/// cancellation,Program değişikliği,Schedule change

void openAdminRejectionReasonsBulkImportScreen(BuildContext context) {
  unawaited(Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => const ProviderScope(
        child: AdminRejectionReasonsBulkImportScreen(),
      ),
    ),
  ));
}

class _CsvRow {
  const _CsvRow({
    required this.type,
    required this.labelTr,
    required this.labelEn,
    this.error,
  });

  final RejectionReasonType? type;
  final String labelTr;
  final String labelEn;
  final String? error;

  bool get isValid => error == null;
}

class AdminRejectionReasonsBulkImportScreen extends ConsumerStatefulWidget {
  const AdminRejectionReasonsBulkImportScreen({super.key});

  @override
  ConsumerState<AdminRejectionReasonsBulkImportScreen> createState() =>
      _AdminRejectionReasonsBulkImportScreenState();
}

class _AdminRejectionReasonsBulkImportScreenState
    extends ConsumerState<AdminRejectionReasonsBulkImportScreen> {
  List<_CsvRow> _rows = [];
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

    final content = utf8.decode(bytes, allowMalformed: true);
    final rawRows = Csv(lineDelimiter: '\n').decode(content);
    if (rawRows.isEmpty) return;

    final startIndex = rawRows.first
            .any((c) => c.toString().toLowerCase() == 'type')
        ? 1
        : 0;

    final parsed = <_CsvRow>[];
    for (var i = startIndex; i < rawRows.length; i++) {
      final row = rawRows[i];
      if (row.length < 3) {
        if (row.every((c) => c.toString().trim().isEmpty)) continue;
        parsed.add(_CsvRow(
          type: null,
          labelTr: '',
          labelEn: '',
          error: 'Satır ${i + 1}: eksik sütun (3 sütun bekleniyor)',
        ));
        continue;
      }

      final typeStr = row[0].toString().trim().toLowerCase();
      final labelTr = row[1].toString().trim();
      final labelEn = row[2].toString().trim();

      RejectionReasonType? type;
      String? err;

      if (typeStr == 'rejection') {
        type = RejectionReasonType.rejection;
      } else if (typeStr == 'cancellation') {
        type = RejectionReasonType.cancellation;
      } else {
        err = 'Satır ${i + 1}: geçersiz tür "$typeStr" (rejection veya cancellation olmalı)';
      }

      if (err == null && labelTr.isEmpty) {
        err = 'Satır ${i + 1}: label_tr boş olamaz';
      }
      if (err == null && labelEn.isEmpty) {
        err = 'Satır ${i + 1}: label_en boş olamaz';
      }

      parsed.add(_CsvRow(
        type: type,
        labelTr: labelTr,
        labelEn: labelEn,
        error: err,
      ));
    }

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

    final repo = ref.read(settingsRepositoryProvider);
    final uid = ref.read(currentUserProvider).asData?.value?.uid ?? '';

    for (final row in validRows) {
      try {
        await repo.addRejectionReason(
          RejectionReasonModel(
            id: '',
            label: LocalizedString(tr: row.labelTr, en: row.labelEn),
            type: row.type!,
            createdBy: uid,
          ),
        );
        if (mounted) setState(() => _imported++);
      } on Exception catch (e) {
        _importErrors.add('${row.labelTr}: $e');
        if (mounted) setState(() => _imported++);
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    if (mounted) {
      setState(() {
        _importing = false;
        _done = true;
      });
      ref.invalidate(adminRejectionReasonsProvider);
      final adminId = FirebaseAuth.instance.currentUser?.uid ?? '';
      unawaited(ref
          .read(logRepositoryProvider)
          .logRejectionReasonImport(adminId, count: _imported));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final validCount = _rows.where((r) => r.isValid).length;
    final invalidCount = _rows.where((r) => !r.isValid).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bulkImport),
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CSV Format',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'type,label_tr,label_en\n'
                  'rejection,Program çakışması,Schedule conflict\n'
                  'cancellation,Program değişikliği,Schedule change',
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
                    '${_rows.length} rows  •  ✓ $validCount valid  •  ✗ $invalidCount invalid',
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
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  row.isValid ? Icons.check_circle : Icons.error,
                  color: row.isValid ? Colors.green : Colors.red,
                  size: 20,
                ),
                title: Text(
                  row.isValid
                      ? '${row.labelTr} / ${row.labelEn}'
                      : '${row.labelTr.isNotEmpty ? row.labelTr : "?"} / ${row.labelEn.isNotEmpty ? row.labelEn : "?"}',
                  style: const TextStyle(fontSize: 13),
                ),
                subtitle: row.error != null
                    ? SelectableText(
                        row.error!,
                        style: const TextStyle(color: Colors.red, fontSize: 11),
                      )
                    : Text(
                        row.type == RejectionReasonType.rejection
                            ? l10n.rejectionLabel
                            : l10n.cancellationLabel,
                        style: const TextStyle(fontSize: 11),
                      ),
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
                l10n.importSuccess,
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
                onPressed: _importing || validCount == 0 ? null : _startImport,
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
