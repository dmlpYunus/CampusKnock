import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../data/models/department_model.dart';
import '../../../../data/models/instructor_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../shared/providers/repository_providers.dart';
import 'reservation_screen.dart';

// ─── helpers ────────────────────────────────────────────────────────────────

/// Returns the day names for this week that the instructor is available,
/// filtering out blocked dates.
List<String> _thisWeekAvailableDayNames(
  InstructorModel instructor,
  bool isTr,
) {
  if (instructor.weeklySlots.isEmpty) return [];

  final now = DateTime.now();
  // Monday of current week
  final monday = now.subtract(Duration(days: now.weekday - 1));

  final dayNamesTr = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  final dayNamesEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final names = isTr ? dayNamesTr : dayNamesEn;

  final availableDays = <String>[];
  for (final slot in instructor.weeklySlots) {
    final day = monday.add(Duration(days: slot.dayOfWeek - 1));
    final dateStr =
        '${day.day.toString().padLeft(2, '0')}.${day.month.toString().padLeft(2, '0')}.${day.year}';
    if (!_isFullDayBlocked(instructor, slot.dayOfWeek, dateStr)) {
      final label = names[slot.dayOfWeek - 1];
      if (!availableDays.contains(label)) availableDays.add(label);
    }
  }
  return availableDays;
}

bool _isFullDayBlocked(InstructorModel instructor, int dayOfWeek, String dateStr) {
  if (instructor.blockedDates.contains(dateStr)) return true;
  for (final bs in instructor.blockedSlots) {
    // Date range — check if dateStr falls within range
    if (bs.date != null && bs.endDate != null) {
      final s = AppDateUtils.parseDate(bs.date!);
      final e = AppDateUtils.parseDate(bs.endDate!);
      final d = AppDateUtils.parseDate(dateStr);
      if (s != null && e != null && d != null &&
          !d.isBefore(s) && !d.isAfter(e)) {
        return true;
      }
      continue;
    }
    if (bs.startTime != null) continue; // partial-day, skip for availability display
    if (bs.date != null && bs.date == dateStr) return true;
    if (bs.daysOfWeek.contains(dayOfWeek) && bs.date == null) return true;
  }
  return false;
}

String _localizedTitle(String title, String locale) {
  if (locale == 'en') {
    return switch (title) {
      'Prof. Dr.' => 'Prof. Dr.',
      'Doç. Dr.' => 'Assoc. Prof. Dr.',
      'Dr. Öğr. Üyesi' => 'Asst. Prof.',
      'Öğr. Gör. Dr.' => 'Lecturer Dr.',
      'Öğr. Gör.' => 'Lecturer',
      'Arş. Gör. Dr.' => 'Research Asst. Dr.',
      'Arş. Gör.' => 'Research Asst.',
      'Uzman' => 'Specialist',
      _ => title,
    };
  }
  return title;
}

final FutureProvider<List<({
  UserModel user,
  InstructorModel instructor,
  LocalizedString departmentName
})>> _instructorsProvider = FutureProvider.autoDispose<
    List<({UserModel user, InstructorModel instructor, LocalizedString departmentName})>>(
  (ref) async {
    final userRepo = ref.watch(userRepositoryProvider);
    final instructorRepo = ref.watch(instructorRepositoryProvider);
    final departments =
        await ref.watch(departmentRepositoryProvider).getDepartments();
    final instructors = await instructorRepo.getAllInstructors();
    final result =
        <({UserModel user, InstructorModel instructor, LocalizedString departmentName})>[];
    for (final inst in instructors) {
      final user = await userRepo.getUser(inst.uid);
      if (user != null && user.isActive) {
        final dept = departments
            .where((d) => d.id == inst.departmentId)
            .firstOrNull;
        result.add((
          user: user,
          instructor: inst,
          departmentName: dept?.name ??
              const LocalizedString(tr: 'Bölüm Atanmamış', en: 'No Department'),
        ));
      }
    }
    result.sort((a, b) => a.user.fullName.compareTo(b.user.fullName));
    return result;
  },
);

class InstructorListScreen extends ConsumerStatefulWidget {
  const InstructorListScreen({super.key});

  @override
  ConsumerState<InstructorListScreen> createState() =>
      _InstructorListScreenState();
}

class _InstructorListScreenState extends ConsumerState<InstructorListScreen> {
  String _query = '';
  final _sheetOpen = ValueNotifier<bool>(false);
  OverlayEntry? _toastEntry;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _toastEntry?.remove();
    _toastEntry = null;
    _sheetOpen.dispose();
    super.dispose();
  }

  void _showCopyToast(BuildContext context, bool isTr) {
    _toastEntry?.remove();
    _toastEntry = OverlayEntry(
      builder: (_) => _CopyToastOverlay(sheetOpen: _sheetOpen, isTr: isTr),
    );
    Overlay.of(context).insert(_toastEntry!);
    Future.delayed(const Duration(seconds: 2), () {
      _toastEntry?.remove();
      _toastEntry = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final instructorsAsync = ref.watch(_instructorsProvider);
    final locale = Localizations.localeOf(context).languageCode;
    final isTr = locale == 'tr';

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: isTr ? 'Öğretim görevlisi ara...' : 'Search instructor...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
            ),
            onChanged: (v) => setState(() => _query = v.toLowerCase()),
          ),
        ),
        // List
        Expanded(
          child: instructorsAsync.when(
            data: (list) {
              final filtered = _query.isEmpty
                  ? list
                  : list
                      .where(
                        (e) =>
                            e.user.fullName
                                .toLowerCase()
                                .contains(_query) ||
                            e.departmentName
                                .localized(locale)
                                .toLowerCase()
                                .contains(_query),
                      )
                      .toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    isTr ? 'Öğretim görevlisi bulunamadı' : 'No instructors found',
                  ),
                );
              }

              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final entry = filtered[i];
                  return ListTile(
                    onTap: () => _showInstructorProfile(
                      context,
                      entry: entry,
                      locale: locale,
                      isTr: isTr,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 15),
                    trailing: Text(_localizedTitle(entry.instructor.title, locale)),
                    leading: Image.asset(
                      'assets/images/instructor.png',
                      scale: 13,
                    ),
                    subtitle: Text(entry.departmentName.localized(locale)),
                    title: Text(entry.user.fullName),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ],
    ),
    );
  }

  void _showInstructorProfile(
    BuildContext context, {
    required ({
      UserModel user,
      InstructorModel instructor,
      LocalizedString departmentName
    }) entry,
    required String locale,
    required bool isTr,
  }) {
    _sheetOpen.value = true;
    unawaited(showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _InstructorProfileSheet(
        entry: entry,
        locale: locale,
        isTr: isTr,
        onCopy: () => _showCopyToast(context, isTr),
      ),
    ).then((_) => _sheetOpen.value = false));
  }
}

// ─── bottom sheet ────────────────────────────────────────────────────────────

class _InstructorProfileSheet extends StatelessWidget {
  const _InstructorProfileSheet({
    required this.entry,
    required this.locale,
    required this.isTr,
    required this.onCopy,
  });

  final ({
    UserModel user,
    InstructorModel instructor,
    LocalizedString departmentName
  }) entry;
  final String locale;
  final bool isTr;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final availDays = _thisWeekAvailableDayNames(entry.instructor, isTr);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Avatar + name/title row
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: colorScheme.primaryContainer,
                child: Image.asset('assets/images/instructor.png', scale: 10),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.user.fullName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _localizedTitle(entry.instructor.title, locale),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          // Department
          _InfoRow(
            icon: Icons.school_outlined,
            label: isTr ? 'Bölüm' : 'Department',
            value: entry.departmentName.localized(locale),
          ),
          const SizedBox(height: 10),
          // Email
          _EmailRow(
            email: entry.user.email,
            isTr: isTr,
            onCopy: () {
              unawaited(Clipboard.setData(ClipboardData(text: entry.user.email)));
              onCopy();
            },
          ),
          const SizedBox(height: 10),
          // Available days this week
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: isTr ? 'Bu hafta müsait' : 'Available this week',
            value: availDays.isEmpty
                ? (isTr ? 'Müsait gün yok' : 'No available days')
                : availDays.join(', '),
          ),
          const SizedBox(height: 24),
          // Book button
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(context);
                unawaited(Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ReservationScreen(
                      instructorUser: entry.user,
                      instructor: entry.instructor,
                    ),
                  ),
                ));
              },
              child: Text(isTr ? 'Randevu Al' : 'Book Appointment'),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              Text(value, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmailRow extends StatelessWidget {
  const _EmailRow({
    required this.email,
    required this.isTr,
    required this.onCopy,
  });

  final String email;
  final bool isTr;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.email_outlined, size: 18, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isTr ? 'E-posta' : 'Email',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              Text(email, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy_outlined, size: 18),
          color: colorScheme.onSurfaceVariant,
          tooltip: isTr ? 'Kopyala' : 'Copy',
          onPressed: onCopy,
        ),
      ],
    );
  }
}

// ─── overlay toast ───────────────────────────────────────────────────────────

class _CopyToastOverlay extends StatelessWidget {
  const _CopyToastOverlay({required this.sheetOpen, required this.isTr});

  final ValueNotifier<bool> sheetOpen;
  final bool isTr;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mq = MediaQuery.of(context);
    // Normal (sheet closed) position: just above the bottom nav bar
    final normalBottom = mq.viewPadding.bottom + kBottomNavigationBarHeight + 12;
    // Sheet-open position: above the sheet (sheet ~42% of screen height)
    final aboveSheetBottom = mq.size.height * 0.42 + 12;

    return ValueListenableBuilder<bool>(
      valueListenable: sheetOpen,
      builder: (context, isOpen, _) {
        return AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          bottom: isOpen ? aboveSheetBottom : normalBottom,
          left: 16,
          right: 16,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(10),
            color: colorScheme.inverseSurface,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: colorScheme.onInverseSurface,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isTr ? 'E-posta kopyalandı' : 'Email copied',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onInverseSurface,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
