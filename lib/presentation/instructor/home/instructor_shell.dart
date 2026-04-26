import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../shared/notifications/notifications_screen.dart';
import '../../shared/widgets/in_app_notification_listener.dart';
import '../appointment/approval/instructor_approval_screen.dart';
import '../appointment/upcoming/instructor_upcoming_screen.dart';
import '../appointment/past/instructor_past_screen.dart';
import '../profile/instructor_profile_screen.dart';
import 'instructor_today_screen.dart';

final StateProvider<int> instructorNavIndexProvider =
    StateProvider<int>((_) => 0);

class InstructorShell extends ConsumerWidget {
  const InstructorShell({required this.child, super.key});

  final Widget child;

  static final List<Widget> _pages = [
    const InstructorTodayScreen(),
    const InstructorApprovalScreen(),
    const InstructorUpcomingScreen(),
    const InstructorPastScreen(),
    const InstructorProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(instructorNavIndexProvider);
    final unreadCount = ref.watch(unreadCountProvider).asData?.value ?? 0;
    final pendingCount = ref.watch(pendingApprovalCountProvider).asData?.value ?? 0;
    final l10n = AppLocalizations.of(context)!;

    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final titles = [
      l10n.home,
      if (isTr) 'Onay' else 'Approval',
      l10n.upcomingAppointments,
      l10n.pastAppointments,
      l10n.profile,
    ];

    final isDetailPage =
        GoRouterState.of(context).matchedLocation != AppRoutes.instructorHome;

    // On detail routes the child has its own Scaffold+AppBar — render it alone.
    if (isDetailPage) {
      return InAppNotificationListener(child: child);
    }

    return InAppNotificationListener(
      child: Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        title: Text(
          titles[index],
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications),
            ),
            onPressed: () => unawaited(Navigator.push<void>(
              context,
              MaterialPageRoute(
                  builder: (_) => const NotificationsScreen(showAppBar: true)),
            )),
          ),
        ],
      ),
      body: SelectionArea(child: IndexedStack(index: index, children: _pages)),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => ref.read(instructorNavIndexProvider.notifier).state = i,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.today), label: l10n.home),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              backgroundColor: Colors.red,
              label: Text('$pendingCount'),
              child: const Icon(Icons.pending_actions),
            ),
            label: isTr ? 'Onay' : 'Approval',
          ),
          BottomNavigationBarItem(icon: const Icon(Icons.calendar_today), label: isTr ? 'Yaklaşan' : 'Upcoming'),
          BottomNavigationBarItem(icon: const Icon(Icons.history), label: isTr ? 'Geçmiş' : 'History'),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: l10n.profile),
        ],
      ),
    ),
    );
  }
}
