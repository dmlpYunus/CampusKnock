import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/appointment_model.dart';
import '../../../data/models/instructor_model.dart';
import '../../shared/providers/auth_providers.dart';
import '../../shared/providers/repository_providers.dart';
import '../../shared/screens/appointment_detail_screen.dart';

// ─── helpers ────────────────────────────────────────────────────────────────

String _formattedDate(DateTime dt, bool isTr) {
  final dayNamesTr = [
    'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'
  ];
  final dayNamesEn = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  final monthNamesTr = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
  ];
  final monthNamesEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  if (isTr) {
    return '${dt.day} ${monthNamesTr[dt.month - 1]} ${dt.year}, ${dayNamesTr[dt.weekday - 1]}';
  }
  return '${dayNamesEn[dt.weekday - 1]}, ${monthNamesEn[dt.month - 1]} ${dt.day}';
}

// ─── providers ───────────────────────────────────────────────────────────────

// ignore: specify_nonobvious_property_types // Reason: Riverpod type
final _instructorTodayProvider = StreamProvider.autoDispose.family<InstructorModel?, String>(
  (ref, uid) =>
      ref.watch(instructorRepositoryProvider).watchInstructor(uid),
);

// ─── screen ──────────────────────────────────────────────────────────────────

class InstructorTodayScreen extends ConsumerStatefulWidget {
  const InstructorTodayScreen({super.key});

  @override
  ConsumerState<InstructorTodayScreen> createState() =>
      _InstructorTodayScreenState();
}

class _InstructorTodayScreenState extends ConsumerState<InstructorTodayScreen> {
  final _scrollController = ScrollController();
  bool _hasScrolled = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _maybeScrollToNow(List<String> slots) {
    if (_hasScrolled || slots.isEmpty) return;
    _hasScrolled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final now = TimeOfDay.now();
      final nowMinutes = now.hour * 60 + now.minute;

      var target = slots.length - 1;
      for (var i = 0; i < slots.length; i++) {
        final p = slots[i].split(':');
        final slotMin = int.parse(p[0]) * 60 + int.parse(p[1]);
        if (slotMin >= nowMinutes) {
          target = i;
          break;
        }
      }
      if (target <= 0) return;

      // Estimated heights: header ≈ 200px, each slot card ≈ 72px
      const kHeader = 200.0;
      const kItem = 72.0;
      final offset = (kHeader + target * kItem)
          .clamp(0.0, _scrollController.position.maxScrollExtent);
      unawaited(_scrollController.animateTo(
        offset,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).asData?.value;
    if (user == null) return const SizedBox.shrink();

    final today = DateTime.now();
    final todayStr = AppDateUtils.formatDate(
      DateTime(today.year, today.month, today.day),
    );

    final instructorAsync = ref.watch(_instructorTodayProvider(user.uid));
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final colorScheme = Theme.of(context).colorScheme;

    return instructorAsync.when(
      data: (instructor) {
        if (instructor == null) {
          return const Center(child: Text('Instructor data not found'));
        }
        final wh = instructor.workingHours;
        final slots = AppDateUtils.generateSlots(wh.start, wh.end);

        return StreamBuilder<List<AppointmentModel>>(
          stream: ref
              .watch(appointmentRepositoryProvider)
              .watchInstructorAppointments(user.uid),
          builder: (context, snap) {
            final allAppts = snap.data ?? [];

            final todayApproved = allAppts
                .where((a) =>
                    a.slotDate == todayStr &&
                    a.status == AppointmentStatus.approved)
                .toList();

            // Pending today that need instructor action (exclude reschedule proposals)
            final todayPending = allAppts
                .where((a) =>
                    a.slotDate == todayStr &&
                    a.status == AppointmentStatus.pending &&
                    !a.isPast &&
                    a.topic != '__RESCHEDULE_PROPOSAL__')
                .toList();

            final pendingCount = allAppts
                .where((a) =>
                    a.status == AppointmentStatus.pending && !a.isPast)
                .length;

            _maybeScrollToNow(slots);

            return CustomScrollView(
              controller: _scrollController,
              slivers: [
                // ── date header ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTr ? 'Bugün' : 'Today',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.8,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formattedDate(today, isTr),
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── stats row ────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      children: [
                        _StatChip(
                          icon: Icons.event_available_outlined,
                          label: isTr
                              ? '${todayApproved.length} randevu'
                              : '${todayApproved.length} appointment${todayApproved.length != 1 ? 's' : ''}',
                          color: colorScheme.primaryContainer,
                          textColor: colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 10),
                        if (pendingCount > 0)
                          _StatChip(
                            icon: Icons.pending_actions_outlined,
                            label: isTr
                                ? '$pendingCount bekleyen'
                                : '$pendingCount pending',
                            color: colorScheme.errorContainer,
                            textColor: colorScheme.onErrorContainer,
                          ),
                      ],
                    ),
                  ),
                ),

                // ── section title ────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      isTr ? 'Günlük Program' : 'Daily Schedule',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                    ),
                  ),
                ),

                // ── slot list ────────────────────────────────────────────
                if (slots.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Text(
                        isTr
                            ? 'Çalışma saatleri tanımlanmamış'
                            : 'No working hours defined',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        final slot = slots[i];
                        final slotAppts = [
                          ...todayApproved.where((a) => a.startTime == slot),
                          ...todayPending.where((a) => a.startTime == slot),
                        ];
                        if (slotAppts.isEmpty) {
                          return _SlotCard(
                            slot: slot,
                            appointment: null,
                            isTr: isTr,
                          );
                        }
                        return Column(
                          children: slotAppts
                              .map((a) => _SlotCard(
                                    slot: slot,
                                    appointment: a,
                                    isTr: isTr,
                                  ))
                              .toList(),
                        );
                      },
                      childCount: slots.length,
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

// ─── stat chip ───────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.textColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: textColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: textColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ─── slot card ───────────────────────────────────────────────────────────────

class _SlotCard extends ConsumerWidget {
  const _SlotCard({
    required this.slot,
    required this.appointment,
    required this.isTr,
  });

  final String slot;
  final AppointmentModel? appointment;
  final bool isTr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final appt = appointment;
    final isPending = appt?.status == AppointmentStatus.pending;

    final studentNameAsync = appt != null
        ? ref.watch(userNameProvider(appt.studentId))
        : null;

    final studentName = studentNameAsync?.when(
      data: (n) => n,
      loading: () => '...',
      error: (_, _) => appt?.studentId ?? '',
    );

    final cardColor = appt == null
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
        : isPending
            ? Colors.orange.withValues(alpha: 0.12)
            : colorScheme.primaryContainer.withValues(alpha: 0.4);

    final leadingColor = appt == null
        ? Colors.transparent
        : isPending
            ? Colors.orange.withValues(alpha: 0.18)
            : colorScheme.primary.withValues(alpha: 0.12);

    final timeTextColor = appt == null
        ? colorScheme.onSurfaceVariant
        : isPending
            ? Colors.orange.shade700
            : colorScheme.primary;

    final displayTopic = appt != null
        ? (appt.originalTopic ?? appt.topic)
        : null;
    final showTopic = displayTopic != null &&
        displayTopic != '__RESCHEDULE_PROPOSAL__';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      elevation: appt != null ? 1 : 0,
      color: cardColor,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        onTap: appt != null
            ? () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => AppointmentDetailScreen(
                      appointment: appt,
                      viewerRole: AppointmentViewerRole.instructor,
                    ),
                  ),
                )
            : null,
        leading: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: leadingColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            slot,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: timeTextColor,
            ),
          ),
        ),
        title: appt != null
            ? Text(
                studentName ?? '...',
                style: const TextStyle(fontWeight: FontWeight.w600),
              )
            : Text(
                isTr ? 'Müsait' : 'Available',
                style: TextStyle(color: Colors.green.shade600),
              ),
        subtitle: appt == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showTopic)
                    Text(
                      displayTopic,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (isPending)
                    Text(
                      isTr ? '⏳ Onayınız bekleniyor' : '⏳ Awaiting your approval',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange.shade700,
                      ),
                    ),
                ],
              ),
        trailing: appt != null
            ? Icon(Icons.chevron_right,
                color: isPending ? Colors.orange.shade700 : colorScheme.primary)
            : null,
      ),
    );
  }
}
