import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'reservation_confirmation_screen.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../data/models/appointment_model.dart';
import '../../../../data/models/instructor_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../shared/providers/auth_providers.dart';
import '../../../shared/providers/repository_providers.dart';

// Live instructor stream – keeps blocked dates in sync with Firestore.
// ignore: specify_nonobvious_property_types // Reason: Riverpod type
final _liveInstructorStreamProvider =
    StreamProvider.autoDispose.family<InstructorModel?, String>(
  (ref, uid) =>
      ref.watch(instructorRepositoryProvider).watchInstructor(uid),
);

class ReservationScreen extends ConsumerStatefulWidget {
  const ReservationScreen({
    required this.instructorUser,
    required this.instructor,
    super.key,
  });

  final UserModel instructorUser;
  final InstructorModel instructor;

  @override
  ConsumerState<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends ConsumerState<ReservationScreen> {
  late DateTime _currentDateTime;
  late DateTime _selectedDay;
  String? _selectedSlot;
  late ScrollController _scrollController;
  bool _isLoading = false;
  // Falls back to widget.instructor while the stream hasn't emitted yet.
  late InstructorModel _liveInstructor;

  @override
  void initState() {
    super.initState();
    _liveInstructor = widget.instructor;
    _currentDateTime = DateTime.now();
    _selectedDay = DateTime(
      _currentDateTime.year,
      _currentDateTime.month,
      _currentDateTime.day,
    );
    _scrollController =
        ScrollController(initialScrollOffset: 70.0 * _currentDateTime.day);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<DateTime> _daysInMonth(DateTime dt) {
    final last = DateTime(dt.year, dt.month + 1, 0);
    return List.generate(
      last.day,
      (i) => DateTime(dt.year, dt.month, i + 1),
    );
  }

  List<String> _buildSlots() {
    final wh = _liveInstructor.workingHours;
    return AppDateUtils.generateSlots(wh.start, wh.end);
  }

  bool _isSlotAvailable(String slot) =>
      _isSlotAvailableForDay(slot, _selectedDay);

  bool _isSlotAvailableForDay(String slot, DateTime day) {
    final dayStr = AppDateUtils.formatDate(day);
    final dow = day.weekday;

    if (_liveInstructor.blockedDates.contains(dayStr)) return false;

    for (final bs in _liveInstructor.blockedSlots) {
      if (bs.date != null && bs.endDate != null) {
        final s = AppDateUtils.parseDate(bs.date!);
        final e = AppDateUtils.parseDate(bs.endDate!);
        if (s != null && e != null && !day.isBefore(s) && !day.isAfter(e)) {
          return false;
        }
        continue;
      }
      final matchesDate = bs.date != null && bs.date == dayStr;
      final matchesDay = bs.daysOfWeek.contains(dow) && bs.date == null;
      if (matchesDate || matchesDay) {
        if (bs.startTime == null) return false;
        if (_slotInRange(slot, bs.startTime!, bs.endTime!)) return false;
      }
    }

    if (_liveInstructor.weeklySlots.isNotEmpty &&
        !_liveInstructor.weeklySlots.any((s) => s.dayOfWeek == dow)) {
      return false;
    }

    return true;
  }

  /// Returns true if all bookable slots on [day] are at capacity.
  bool _isDayFullyBooked(DateTime day, List<AppointmentModel> appts) {
    if (_isDayBlocked(day)) return false;
    final dayStr = AppDateUtils.formatDate(day);
    final now = DateTime.now();
    final slots = _buildSlots();

    final bookableSlots = slots.where((slot) {
      final parts = slot.split(':');
      final slotDt = DateTime(day.year, day.month, day.day,
          int.parse(parts[0]), int.parse(parts[1]));
      if (slotDt.isBefore(now)) return false;
      return _isSlotAvailableForDay(slot, day);
    }).toList();

    if (bookableSlots.isEmpty) return false;

    return bookableSlots.every((slot) {
      final count = appts
          .where((a) =>
              a.slotDate == dayStr &&
              a.startTime == slot &&
              (a.status == AppointmentStatus.pending ||
                  a.status == AppointmentStatus.approved))
          .length;
      return count >= 2;
    });
  }

  /// Returns true if the entire day is blocked (no slots can be booked).
  bool _isDayBlocked(DateTime day) {
    final dayStr = AppDateUtils.formatDate(day);
    final dow = day.weekday;

    if (_liveInstructor.blockedDates.contains(dayStr)) return true;

    for (final bs in _liveInstructor.blockedSlots) {
      // Date range
      if (bs.date != null && bs.endDate != null) {
        final s = AppDateUtils.parseDate(bs.date!);
        final e = AppDateUtils.parseDate(bs.endDate!);
        if (s != null && e != null && !day.isBefore(s) && !day.isAfter(e)) {
          return true;
        }
        continue;
      }
      // Full-day single date
      if (bs.date != null && bs.date == dayStr && bs.startTime == null) {
        return true;
      }
      // Full-day weekly
      if (bs.daysOfWeek.contains(dow) && bs.date == null && bs.startTime == null) {
        return true;
      }
    }

    // Not a working day
    if (_liveInstructor.weeklySlots.isNotEmpty &&
        !_liveInstructor.weeklySlots.any((s) => s.dayOfWeek == dow)) {
      return true;
    }

    return false;
  }

  bool _slotInRange(String slot, String start, String end) {
    final slotTime = AppDateUtils.parseTime(slot);
    final startTime = AppDateUtils.parseTime(start);
    final endTime = AppDateUtils.parseTime(end);
    if (slotTime == null || startTime == null || endTime == null) return false;
    return !slotTime.isBefore(startTime) && slotTime.isBefore(endTime);
  }

  @override
  Widget build(BuildContext context) {
    // Keep _liveInstructor up-to-date with the latest Firestore data.
    _liveInstructor = ref
            .watch(_liveInstructorStreamProvider(widget.instructor.uid))
            .asData
            ?.value ??
        _liveInstructor;

    final slots = _buildSlots();
    final dayStr = AppDateUtils.formatDate(_selectedDay);
    final currentUserId =
        ref.watch(currentUserProvider).asData?.value?.uid ?? '';

    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final monthNames = isTr
        ? ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
           'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık']
        : ['January', 'February', 'March', 'April', 'May', 'June',
           'July', 'August', 'September', 'October', 'November', 'December'];
    final dayNames = isTr
        ? ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']
        : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        title: Text(widget.instructorUser.fullName),
        centerTitle: true,
      ),
      body: StreamBuilder<List<AppointmentModel>>(
        stream: ref
            .watch(appointmentRepositoryProvider)
            .watchInstructorAppointments(widget.instructor.uid),
        builder: (context, snap) {
          final appts = snap.data ?? [];
          final isTr = Localizations.localeOf(context).languageCode == 'tr';
          return Column(
            children: [
              _titleView(monthNames),
              _horizontalDayPicker(appts, dayNames),
              Expanded(
                  child: _slotsView(slots, dayStr, appts, currentUserId, isTr)),
            ],
          );
        },
      ),
      floatingActionButton: _selectedSlot != null
          ? FloatingActionButton.extended(
              onPressed: _isLoading ? null : _onContinuePressed,
              label: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isTr ? 'Devam Et' : 'Continue'),
              icon: _isLoading ? null : const Icon(Icons.arrow_forward_rounded),
            )
          : null,
    );
  }

  Widget _titleView(List<String> months) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => setState(() {
              _currentDateTime =
                  DateTime(_currentDateTime.year, _currentDateTime.month - 1);
              _scrollController.jumpTo(0);
            }),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 30),
          ),
          const SizedBox(width: 20),
          Text(
            '${months[_currentDateTime.month - 1]} ${_currentDateTime.year}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(width: 20),
          GestureDetector(
            onTap: () => setState(() {
              _currentDateTime =
                  DateTime(_currentDateTime.year, _currentDateTime.month + 1);
              _scrollController.jumpTo(0);
            }),
            child: const Icon(Icons.arrow_forward_ios, size: 30),
          ),
        ],
      ),
    );
  }

  Widget _horizontalDayPicker(List<AppointmentModel> appts, List<String> days) {
    final daysInMonth = _daysInMonth(_currentDateTime);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      height: 120,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: daysInMonth.length,
        itemBuilder: (_, i) {
          final day = daysInMonth[i];
          final isSelected = day.day == _selectedDay.day &&
              day.month == _selectedDay.month &&
              day.year == _selectedDay.year;
          final isPast = day.isBefore(
            DateTime(
              DateTime.now().year,
              DateTime.now().month,
              DateTime.now().day,
            ),
          );
          final isBlocked = !isPast && _isDayBlocked(day);
          final isFullyBooked =
              !isPast && !isBlocked && _isDayFullyBooked(day, appts);
          final isUnavailable = isBlocked || isFullyBooked;

          Color bgColor;
          Color textColor;
          Color borderColor;
          IconData? badgeIcon;

          if (isSelected) {
            bgColor = colorScheme.primary;
            textColor = colorScheme.onPrimary;
            borderColor = colorScheme.primary;
          } else if (isPast) {
            bgColor = Colors.transparent;
            textColor = colorScheme.onSurface.withValues(alpha: 0.35);
            borderColor = colorScheme.outline.withValues(alpha: 0.35);
          } else if (isBlocked) {
            bgColor = isDark
                ? colorScheme.error.withValues(alpha: 0.15)
                : colorScheme.errorContainer;
            textColor = isDark
                ? colorScheme.error.withValues(alpha: 0.85)
                : colorScheme.onErrorContainer;
            borderColor = colorScheme.error.withValues(alpha: isDark ? 0.4 : 0.5);
            badgeIcon = Icons.block_rounded;
          } else if (isFullyBooked) {
            bgColor = isDark
                ? colorScheme.tertiary.withValues(alpha: 0.15)
                : colorScheme.tertiaryContainer;
            textColor = isDark
                ? colorScheme.tertiary.withValues(alpha: 0.85)
                : colorScheme.onTertiaryContainer;
            borderColor =
                colorScheme.tertiary.withValues(alpha: isDark ? 0.4 : 0.5);
            badgeIcon = Icons.people_rounded;
          } else {
            bgColor = Colors.transparent;
            textColor = colorScheme.onSurface;
            borderColor = colorScheme.outline;
          }

          return GestureDetector(
            onTap: (isPast || isUnavailable)
                ? null
                : () => setState(() {
                      _selectedDay = day;
                      _selectedSlot = null;
                    }),
            child: Container(
              width: 70,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    days[day.weekday - 1],
                    style: TextStyle(
                        color: textColor, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    day.day.toString(),
                    style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  if (badgeIcon != null)
                    Icon(badgeIcon, size: 14, color: textColor),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _slotsView(
    List<String> slots,
    String dayStr,
    List<AppointmentModel> appts,
    String currentUserId,
    bool isTr,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 15, 15),
      child: ListView.builder(
        itemCount: slots.length,
        itemBuilder: (_, i) {
          final slot = slots[i];
          final now = DateTime.now();
          final slotDt = _slotDateTime(slot);
          final isPast = slotDt.isBefore(now);
          final isSelected = _selectedSlot == slot;
          final dayAvail = _isSlotAvailable(slot);

          // Booked by the current student
          final isBooked = appts.any(
            (a) =>
                a.studentId == currentUserId &&
                a.slotDate == dayStr &&
                a.startTime == slot &&
                (a.status == AppointmentStatus.pending ||
                    a.status == AppointmentStatus.approved),
          );

          // Slot already has a pending or approved appointment (any student) — fully taken
          final isApproved = appts.any(
            (a) =>
                a.slotDate == dayStr &&
                a.startTime == slot &&
                (a.status == AppointmentStatus.approved ||
                    a.status == AppointmentStatus.pending),
          );

              final isBlocked = !dayAvail || isPast;

              return ListTile(
                tileColor: isSelected
                    ? Colors.blueGrey.withValues(alpha: 0.2)
                    : Colors.transparent,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                leading: const Icon(
                  Icons.access_time,
                  size: 28,
                ),
                title: Text(
                  '$slot - ${_addMinutes(slot)}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    decoration: isPast
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                trailing: isBlocked
                    ? const Icon(Icons.block_rounded,
                        color: Colors.blueGrey, size: 30)
                    : (isBooked || isApproved)
                        ? Text(
                            isTr ? 'Dolu' : 'Busy',
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : Text(
                            isSelected
                                ? (isTr ? 'Seçildi' : 'Selected')
                                : (isTr ? 'Müsait' : 'Free'),
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.blue
                                  : Colors.green,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                onTap: isBlocked || isBooked || isApproved
                    ? null
                    : () => setState(
                          () => _selectedSlot =
                              _selectedSlot == slot ? null : slot,
                        ),
              );
        },
      ),
    );
  }

  DateTime _slotDateTime(String slot) {
    final parts = slot.split(':');
    return DateTime(
      _selectedDay.year,
      _selectedDay.month,
      _selectedDay.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  String _addMinutes(String slot) {
    final dt = _slotDateTime(slot).add(const Duration(minutes: 30));
    return AppDateUtils.formatTime(dt);
  }

  Future<void> _onContinuePressed() async {
    if (_selectedSlot == null) return;
    final user = ref.read(currentUserProvider).asData?.value;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      final isTr = Localizations.localeOf(context).languageCode == 'tr';
      final settings = await ref.read(settingsRepositoryProvider).getGlobalSettings();
      final activeCount = await ref
          .read(appointmentRepositoryProvider)
          .getActiveCountForInstructor(widget.instructor.uid, user.uid);

      if (activeCount >= settings.maxActiveAppointmentsPerInstructor) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isTr ? 'Maksimum onaylanmış/bekleyen randevu limitine ulaştınız. (${settings.maxActiveAppointmentsPerInstructor})' 
                     : 'Max ${settings.maxActiveAppointmentsPerInstructor} active appointments per instructor',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final dayStr = AppDateUtils.formatDate(_selectedDay);
      final slotCount = await ref
          .read(appointmentRepositoryProvider)
          .getSlotRequestCount(widget.instructor.uid, dayStr, _selectedSlot!);

      if (slotCount >= 1) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(
              content: Text(isTr ? 'Bu saat dilimi zaten dolu.' : 'This slot is already taken.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (mounted) {
        setState(() => _isLoading = false);
        // ignore: unawaited_futures // Reason: Navigation push without await
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => ReservationConfirmationScreen(
            instructorUser: widget.instructorUser,
            instructor: widget.instructor,
            selectedDay: _selectedDay,
            selectedSlot: _selectedSlot!,
          ),
        ));
      }
    } on Object catch (e, s) {
      debugPrint('ReservationScreen._onContinuePressed error: $e\n$s');
      if (mounted) {
        setState(() => _isLoading = false);
        final isTr = Localizations.localeOf(context).languageCode == 'tr';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isTr
                ? 'Kota bilgisi alınırken bir hata oluştu.'
                : 'An error occurred while fetching quota info.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

}
