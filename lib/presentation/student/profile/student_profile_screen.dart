import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/department_model.dart';
import '../../../data/models/student_model.dart';
import '../../../data/models/user_model.dart';
import '../../shared/providers/auth_providers.dart';
import '../../shared/providers/repository_providers.dart';

final FutureProvider<StudentModel?> _currentStudentProvider =
    FutureProvider.autoDispose<StudentModel?>(
  (ref) async {
    final user = ref.watch(currentUserProvider).asData?.value;
    if (user == null) return null;
    return ref.watch(studentRepositoryProvider).getStudent(user.uid);
  },
);

final StreamProvider<List<DepartmentModel>> _departmentsProvider =
    StreamProvider.autoDispose<List<DepartmentModel>>(
  (ref) => ref.watch(departmentRepositoryProvider).watchDepartments(),
);

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      data: (user) {
        if (user == null) return const SizedBox.shrink();
        return _ProfileBody(user: user);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final l10n = AppLocalizations.of(context)!;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final studentAsync = ref.watch(_currentStudentProvider);
    final departmentsAsync = ref.watch(_departmentsProvider);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar
          Container(
            margin: EdgeInsets.only(top: height * 0.02),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/student.png',
                  height: height * 0.15,
                  width: width * 0.4,
                ),
                const SizedBox(height: 8),
                Text(
                  user.fullName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(user.email),
                Builder(builder: (_) {
                  final student = studentAsync.asData?.value;
                  final departments = departmentsAsync.asData?.value ?? [];
                  final locale = isTr ? 'tr' : 'en';
                  final dept = departments
                      .where((d) => d.id == student?.departmentId)
                      .firstOrNull;
                  return Text(
                    dept != null
                        ? '${isTr ? 'Öğrenci' : 'Student'} · ${dept.name.localized(locale)}'
                        : (isTr ? 'Öğrenci' : 'Student'),
                    style: const TextStyle(fontSize: 13),
                  );
                }),
                Builder(builder: (_) {
                  final student = studentAsync.asData?.value;
                  if (student?.studentNumber == null ||
                      student!.studentNumber.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      student.studentNumber,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                        letterSpacing: 0.5,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const Divider(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock),
                  title: Text(l10n.changePassword),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.changePassword),
                ),
                ListTile(
                  leading: const Icon(Icons.school),
                  title: Text(l10n.department),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showDepartmentPicker(
                    context,
                    ref,
                    studentAsync.asData?.value,
                    departmentsAsync.asData?.value ?? [],
                    isTr,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.language),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showLanguagePicker(context, ref, l10n),
                ),
                ListTile(
                  leading: const Icon(Icons.dark_mode),
                  title: Text(l10n.theme),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showThemePicker(context, ref, l10n),
                ),
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text(l10n.reminderSettings),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showReminderPicker(context, ref, isTr),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: Text(
                    l10n.logout,
                    style: const TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    await FcmService.dispose();
                    await ref.read(authRepositoryProvider).signOut();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDepartmentPicker(
    BuildContext context,
    WidgetRef ref,
    StudentModel? student,
    List<DepartmentModel> departments,
    bool isTr,
  ) {
    final locale = isTr ? 'tr' : 'en';
    unawaited(showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                isTr ? 'Bölüm Seçin' : 'Select Department',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: departments.map((dept) {
                  return ListTile(
                    title: Text(dept.name.localized(locale)),
                    trailing: student?.departmentId == dept.id
                        ? const Icon(Icons.check, color: Colors.green)
                        : null,
                    onTap: () {
                      unawaited(ref.read(studentRepositoryProvider).updateStudent(
                        user.uid,
                        {'departmentId': dept.id},
                      ));
                      ref.invalidate(_currentStudentProvider);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ));
  }

  void _showLanguagePicker(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    unawaited(showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ...AppLanguage.values.map((lang) {
              return ListTile(
                title: Text(lang == AppLanguage.tr ? 'Türkçe' : 'English'),
                trailing: user.language == lang
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  unawaited(ref.read(userRepositoryProvider).updateLanguage(user.uid, lang));
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ));
  }

  void _showThemePicker(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    unawaited(showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ...AppThemeMode.values.map((theme) {
              final label = switch (theme) {
                AppThemeMode.system => l10n.themeSystem,
                AppThemeMode.light => l10n.themeLight,
                AppThemeMode.dark => l10n.themeDark,
              };
              return ListTile(
                title: Text(label),
                trailing: user.theme == theme
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  unawaited(ref.read(userRepositoryProvider).updateTheme(user.uid, theme));
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ));
  }

  void _showReminderPicker(
    BuildContext context,
    WidgetRef ref,
    bool isTr,
  ) {
    final options = [15, 30, 60, 120, 240];
    unawaited(showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                isTr
                    ? 'Randevudan kaç dakika önce hatırlat'
                    : 'Remind me before (minutes)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...options.map((min) {
              return ListTile(
                title: Text('$min ${isTr ? 'dakika' : 'minutes'}'),
                trailing: user.reminderSettings.beforeMinutes == min
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  unawaited(ref.read(userRepositoryProvider).updateReminderSettings(
                        user.uid,
                        ReminderSettings(beforeMinutes: min),
                      ));
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ));
  }
}
