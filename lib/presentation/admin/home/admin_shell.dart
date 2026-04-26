import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/services/fcm_service.dart';
import '../../../data/models/user_model.dart';
import '../../shared/providers/auth_providers.dart';
import '../../shared/providers/repository_providers.dart';
import 'admin_dashboard_screen.dart';
import '../appointments/admin_appointments_screen.dart';
import '../instructors/admin_instructors_screen.dart';
import '../students/admin_students_screen.dart';
import '../settings/admin_settings_screen.dart';

final adminNavIndexProvider = StateProvider<int>((_) => 0);

class AdminShell extends ConsumerWidget {
  const AdminShell({required this.child, super.key});

  final Widget child;

  static final List<Widget> _pages = [
    const AdminDashboardScreen(),
    const AdminAppointmentsScreen(),
    const AdminInstructorsScreen(),
    const AdminStudentsScreen(),
    const AdminSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(adminNavIndexProvider);
    final l10n = AppLocalizations.of(context)!;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final user = ref.watch(currentUserProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusKnock Admin'),
        centerTitle: true,
        actions: [
          // Theme toggle
          if (user != null)
            IconButton(
              icon: Icon(
                user.theme == AppThemeMode.dark
                    ? Icons.wb_sunny_outlined
                    : Icons.dark_mode_outlined,
              ),
              tooltip: isTr ? 'Tema' : 'Theme',
              onPressed: () {
                final newTheme = user.theme == AppThemeMode.dark
                    ? AppThemeMode.light
                    : AppThemeMode.dark;
                unawaited(ref.read(userRepositoryProvider).updateTheme(
                      user.uid,
                      newTheme,
                    ));
              },
            ),
          // Language toggle
          if (user != null)
            TextButton(
              onPressed: () {
                final newLang =
                    isTr ? AppLanguage.en : AppLanguage.tr;
                unawaited(ref
                    .read(userRepositoryProvider)
                    .updateLanguage(user.uid, newLang));
              },
              child: Text(
                isTr ? 'EN' : 'TR',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          // Logout
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: l10n.logout,
            onPressed: () async {
              await FcmService.dispose();
              await ref.read(authRepositoryProvider).signOut();
            },
          ),
        ],
      ),
      body: SelectionArea(child: _pages[index]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => ref.read(adminNavIndexProvider.notifier).state = i,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: l10n.dashboard,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_month),
            label: l10n.appointments,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.school),
            label: l10n.instructors,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.people),
            label: l10n.students,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }
}
