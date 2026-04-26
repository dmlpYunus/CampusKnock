import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/department_model.dart';
import '../../../data/models/user_model.dart';
import '../../shared/providers/auth_providers.dart';
import '../../shared/providers/repository_providers.dart';
import '../availability/instructor_availability_screen.dart';

final FutureProvider<LocalizedString?> _instructorDeptNameProvider =
    FutureProvider.autoDispose<LocalizedString?>((ref) async {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return null;
  final instructor =
      await ref.read(instructorRepositoryProvider).getInstructor(user.uid);
  if (instructor == null) return null;
  final depts = await ref
      .read(departmentRepositoryProvider)
      .watchDepartments()
      .first;
  return depts
      .where((d) => d.id == instructor.departmentId)
      .firstOrNull
      ?.name;
});

class InstructorProfileScreen extends ConsumerWidget {
  const InstructorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      data: (user) {
        if (user == null) return const SizedBox.shrink();
        return _InstructorProfileBody(user: user);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _InstructorProfileBody extends ConsumerWidget {
  const _InstructorProfileBody({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final isTr = locale == 'tr';
    final deptNameAsync = ref.watch(_instructorDeptNameProvider);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            margin: EdgeInsets.only(top: height * 0.02),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/instructor.png',
                  height: height * 0.15,
                  width: width * 0.4,
                ),
                const SizedBox(height: 8),
                Text(
                  user.fullName,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(user.email),
                deptNameAsync.when(
                  data: (deptName) => Text(
                    deptName != null
                        ? '${isTr ? 'Öğretim Görevlisi' : 'Instructor'} · ${deptName.localized(locale)}'
                        : (isTr ? 'Öğretim Görevlisi' : 'Instructor'),
                    style: const TextStyle(fontSize: 13),
                  ),
                  loading: () => Text(isTr ? 'Öğretim Görevlisi' : 'Instructor'),
                  error: (_, _) => Text(isTr ? 'Öğretim Görevlisi' : 'Instructor'),
                ),
              ],
            ),
          ),
          const Divider(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(l10n.myAvailability),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => unawaited(Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const InstructorAvailabilityScreen(),
                    ),
                  )),
                ),
                ListTile(
                  leading: const Icon(Icons.lock),
                  title: Text(l10n.changePassword),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.changePassword),
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.language),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showLanguagePicker(context, ref, user, l10n),
                ),
                ListTile(
                  leading: const Icon(Icons.dark_mode),
                  title: Text(l10n.theme),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showThemePicker(context, ref, user, l10n),
                ),
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text(l10n.reminderSettings),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showReminderPicker(context, ref, user, l10n),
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

  void _showLanguagePicker(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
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
    UserModel user,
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
    UserModel user,
    AppLocalizations l10n,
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
                l10n.reminderBefore,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            ...options.map((min) {
              return ListTile(
                title: Text('$min ${Localizations.localeOf(context).languageCode == 'tr' ? 'dakika' : 'minutes'}'),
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
