import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../shared/notifications/notifications_screen.dart';
import '../../shared/widgets/in_app_notification_listener.dart';
import '../appointment/reservation/instructor_list_screen.dart';
import '../appointment/upcoming/student_upcoming_screen.dart';
import '../appointment/past/student_past_screen.dart';
import '../profile/student_profile_screen.dart';

final StateProvider<int> studentNavIndexProvider = StateProvider<int>((_) => 0);

class StudentShell extends ConsumerWidget {
  const StudentShell({required this.child, super.key});

  final Widget child;

  static final List<Widget> _pages = [
    const InstructorListScreen(),
    const StudentUpcomingScreen(),
    const StudentPastScreen(),
    const NotificationsScreen(),
    const StudentProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(studentNavIndexProvider);
    final unreadCount = ref.watch(unreadCountProvider).asData?.value ?? 0;
    final l10n = AppLocalizations.of(context)!;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';

    final titles = [
      if (isTr) 'Öğretim Görevlileri' else 'Instructors',
      l10n.upcomingAppointments,
      l10n.pastAppointments,
      l10n.notifications,
      l10n.profile,
    ];

    final isDetailPage =
        GoRouterState.of(context).matchedLocation != AppRoutes.studentHome;

    if (isDetailPage) {
      return InAppNotificationListener(child: child);
    }

    return InAppNotificationListener(
      child: Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        flexibleSpace: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: const SizedBox.expand(),
        ),
        title: Text(
          titles[index],
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SelectionArea(child: IndexedStack(index: index, children: _pages)),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => ref.read(studentNavIndexProvider.notifier).state = i,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: isTr ? 'Eğitmenler' : 'Instructors',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_today),
            label: isTr ? 'Yaklaşan' : 'Upcoming',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: isTr ? 'Geçmiş' : 'History',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications),
            ),
            label: l10n.notifications,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: l10n.profile,
          ),
        ],
      ),
    ),
    );
  }
}
