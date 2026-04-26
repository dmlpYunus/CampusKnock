import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/user_model.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';
import 'admin_student_detail_screen.dart';

class AdminStudentsScreen extends ConsumerStatefulWidget {
  const AdminStudentsScreen({super.key});

  @override
  ConsumerState<AdminStudentsScreen> createState() =>
      _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends ConsumerState<AdminStudentsScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    // Initialize controller with current provider state (preserves search on back)
    final initial = ref.read(adminStudentSearchProvider);
    _searchCtrl = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final studentsAsync = ref.watch(filteredAdminStudentsProvider);

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: l10n.searchStudents,
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onChanged: (value) {
              ref.read(adminStudentSearchProvider.notifier).state = value;

              // UUID direct lookup
              if (_looksLikeUuid(value.trim())) {
                unawaited(_handleUuidSearch(context, ref, value.trim()));
              }
            },
          ),
        ),

        // Student list
        Expanded(
          child: studentsAsync.when(
            data: (students) {
              if (students.isEmpty) {
                return Center(child: Text(l10n.noStudentsFound));
              }
              return ListView.builder(
                itemCount: students.length,
                itemBuilder: (_, i) {
                  final view = students[i];
                  final langCode =
                      Localizations.localeOf(context).languageCode;
                  final initials = _getInitials(view.user.fullName);

                  return ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        initials,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(view.user.fullName),
                    subtitle: Text(
                      '${l10n.studentNumberLabel(view.student.studentNumber)} | ${view.departmentName(langCode)}',
                    ),
                    trailing: Icon(
                      Icons.circle,
                      size: 12,
                      color:
                          view.user.isActive ? Colors.green : Colors.red,
                    ),
                    onTap: () => openAdminStudentDetailScreen(
                      context: context,
                      ref: ref,
                      view: view,
                    ),
                    onLongPress: () =>
                        _toggleActive(context, ref, view.user),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('${l10n.error}: $e')),
          ),
        ),
      ],
    );
  }

  // These methods are now on the State class
  String _getInitials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '?';
  }

  bool _looksLikeUuid(String input) {
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    return uuidRegex.hasMatch(input);
  }

  Future<void> _handleUuidSearch(
    BuildContext context,
    WidgetRef ref,
    String uid,
  ) async {
    final student =
        await ref.read(studentRepositoryProvider).getStudent(uid);
    if (student == null || !context.mounted) return;

    final user = await ref.read(userRepositoryProvider).getUser(uid);
    if (user == null || !context.mounted) return;

    final depts =
        await ref.read(departmentRepositoryProvider).getDepartments();
    final deptMap = {for (final d in depts) d.id: d};
    final dept = deptMap[student.departmentId];

    final view = AdminStudentView(
      student: student,
      user: user,
      departmentNameTr: dept?.name.tr,
      departmentNameEn: dept?.name.en,
    );

    if (!context.mounted) return;
    openAdminStudentDetailScreen(context: context, ref: ref, view: view);
  }

  void _toggleActive(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
  ) {
    // Find the view for this user (needed for the confirm screen)
    final studentsAsync = ref.read(filteredAdminStudentsProvider);
    final view = studentsAsync.asData?.value
        .firstWhere((v) => v.user.uid == user.uid);
    if (view == null) return;

    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProviderScope(
          child: _ToggleStudentActiveScreen(view: view),
        ),
      ),
    ));
  }
}

// ---------------------------------------------------------------------------
// Toggle student active confirm screen (list → long press)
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
      appBar: AppBar(title: Text(l10n.confirmAction)),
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
                        {'isActive': newActive},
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
                      if (context.mounted) Navigator.pop(context);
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
