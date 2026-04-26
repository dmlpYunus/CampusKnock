import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/instructor_model.dart';
import '../../../data/models/user_model.dart';
import '../../shared/providers/firebase_providers.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';

/// Expected CSV columns (in order):
/// firstName, lastName, email, password, title, departmentId

void openAdminBulkImportScreen(BuildContext context, WidgetRef ref) {
  unawaited(Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => const ProviderScope(
        child: AdminBulkImportScreen(),
      ),
    ),
  ));
}

class _CsvRow {
  const _CsvRow({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.title,
    required this.departmentId,
    this.error,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String title;
  final String departmentId;
  final String? error;

  bool get isValid => error == null;
}

class AdminBulkImportScreen extends ConsumerStatefulWidget {
  const AdminBulkImportScreen({super.key});

  @override
  ConsumerState<AdminBulkImportScreen> createState() =>
      _AdminBulkImportScreenState();
}

class _AdminBulkImportScreenState
    extends ConsumerState<AdminBulkImportScreen> {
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

    // Fetch valid department IDs from Firestore before validating rows
    final departments =
        await ref.read(departmentRepositoryProvider).getDepartments();
    final validDepartmentIds = departments.map((d) => d.id).toSet();

    final content = utf8.decode(bytes, allowMalformed: true);
    final rows = Csv(lineDelimiter: '\n').decode(content);
    if (rows.isEmpty) return;

    final startIndex =
        rows.first.any((c) => c.toString().toLowerCase() == 'firstname')
            ? 1
            : 0;

    final parsed = <_CsvRow>[];
    for (var i = startIndex; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 6) {
        parsed.add(_CsvRow(
          firstName: row.isNotEmpty ? row[0].toString() : '',
          lastName: row.length > 1 ? row[1].toString() : '',
          email: row.length > 2 ? row[2].toString() : '',
          password: row.length > 3 ? row[3].toString() : '',
          title: row.length > 4 ? row[4].toString() : '',
          departmentId: row.length > 5 ? row[5].toString() : '',
          error: 'Row ${i + 1}: incomplete (expected 6 columns)',
        ));
        continue;
      }

      final firstName = row[0].toString().trim();
      final lastName = row[1].toString().trim();
      final email = row[2].toString().trim();
      final password = row[3].toString().trim();
      final title = row[4].toString().trim();
      final departmentId = row[5].toString().trim();

      String? err;
      if (firstName.isEmpty) {
        err = 'Row ${i + 1}: firstName is empty';
      } else if (lastName.isEmpty) {
        err = 'Row ${i + 1}: lastName is empty';
      } else if (!email.contains('@')) {
        err = 'Row ${i + 1}: invalid email "$email"';
      } else if (password.length < 8) {
        err = 'Row ${i + 1}: password must be at least 8 characters';
      } else if (!password.contains(RegExp('[A-Z]'))) {
        err = 'Row ${i + 1}: password must contain an uppercase letter';
      } else if (!password.contains(RegExp('[0-9]'))) {
        err = 'Row ${i + 1}: password must contain a digit';
      } else if (title.isEmpty) {
        err = 'Row ${i + 1}: title is empty';
      } else if (departmentId.isEmpty) {
        err = 'Row ${i + 1}: departmentId is empty';
      } else if (!validDepartmentIds.contains(departmentId)) {
        err = 'Row ${i + 1}: departmentId "$departmentId" not found';
      }

      parsed.add(_CsvRow(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        title: title,
        departmentId: departmentId,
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

    final createAccount = ref.read(createInstructorAccountProvider);

    for (final row in validRows) {
      try {
        final uid = await createAccount(row.email, row.password);

        final user = UserModel(
          uid: uid,
          firstName: row.firstName,
          lastName: row.lastName,
          email: row.email,
          role: UserRole.instructor,
          isActive: true,
          createdAt: DateTime.now(),
        );
        final instructor = InstructorModel(
          uid: uid,
          title: row.title,
          departmentId: row.departmentId,
          weeklySlots: const [
            WeeklySlot(dayOfWeek: 1, startTime: '09:00', endTime: '17:00'),
            WeeklySlot(dayOfWeek: 2, startTime: '09:00', endTime: '17:00'),
            WeeklySlot(dayOfWeek: 3, startTime: '09:00', endTime: '17:00'),
            WeeklySlot(dayOfWeek: 4, startTime: '09:00', endTime: '17:00'),
            WeeklySlot(dayOfWeek: 5, startTime: '09:00', endTime: '17:00'),
          ],
        );

        await ref
            .read(instructorRepositoryProvider)
            .createInstructor(user: user, instructor: instructor);

        if (mounted) setState(() => _imported++);
      } on Exception catch (e) {
        _importErrors.add('${row.email}: $e');
        if (mounted) setState(() => _imported++);
      }

      await Future<void>.delayed(const Duration(milliseconds: 150));
    }

    if (mounted) {
      setState(() {
        _importing = false;
        _done = true;
      });
      ref.invalidate(adminInstructorsProvider);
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.csvFormat,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'firstName,lastName,email,password,title,departmentId',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Pick file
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
                      unawaited(Clipboard.setData(ClipboardData(text: errors)));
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
                  '${row.firstName} ${row.lastName} (${row.email})',
                  style: const TextStyle(fontSize: 13),
                ),
                subtitle: row.error != null
                    ? SelectableText(
                        row.error!,
                        style: const TextStyle(
                            color: Colors.red, fontSize: 11),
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
                      unawaited(Clipboard.setData(ClipboardData(text: all)));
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
                    style: const TextStyle(
                        color: Colors.red, fontSize: 12)),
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
