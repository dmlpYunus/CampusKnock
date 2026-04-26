import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/appointment_model.dart';
import '../../../data/models/department_model.dart';
import '../../../data/models/instructor_model.dart';
import '../../../data/models/notification_model.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';

Future<void> showAdminCreateAppointmentDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const ProviderScope(
        child: _CreateAppointmentPage(),
      ),
    ),
  );
}

class _CreateAppointmentPage extends ConsumerStatefulWidget {
  const _CreateAppointmentPage();

  @override
  ConsumerState<_CreateAppointmentPage> createState() =>
      _CreateAppointmentPageState();
}

class _CreateAppointmentPageState
    extends ConsumerState<_CreateAppointmentPage> {
  AdminStudentView? _selectedStudent;
  AdminInstructorView? _selectedInstructor;
  DateTime? _selectedDate;
  String? _selectedSlot;
  bool _submitting = false;
  List<AppointmentModel> _instructorAppts = [];
  bool _loadingAppts = false;

  Future<void> _loadAppointments() async {
    if (_selectedInstructor == null) return;
    setState(() => _loadingAppts = true);
    final appts = await ref
        .read(appointmentRepositoryProvider)
        .getAllAppointments(instructorId: _selectedInstructor!.instructor.uid);
    if (mounted) {
      setState(() {
        _instructorAppts = appts;
        _loadingAppts = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final studentsAsync = ref.watch(adminStudentsProvider);
    final instructorsAsync = ref.watch(adminInstructorsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createOnBehalf),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Warning banner
          Card(
            color: Colors.orange.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.orange.shade800),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${l10n.adminOverride} - ${l10n.bypassLimitWarning}',
                      style: TextStyle(color: Colors.orange.shade900),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 1. Student selector
          Text(l10n.selectStudent,
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          studentsAsync.when(
            data: (students) => _StudentSearchField(
              students: students,
              selected: _selectedStudent,
              isTr: isTr,
              onSelected: (s) => setState(() => _selectedStudent = s),
              l10n: l10n,
            ),
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('${l10n.error}: $e'),
          ),
          const SizedBox(height: 20),

          // 2. Instructor selector
          Text(l10n.selectInstructor,
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          instructorsAsync.when(
            data: (instructors) => _InstructorDropdown(
              instructors: instructors,
              selected: _selectedInstructor,
              isTr: isTr,
              onSelected: (inst) {
                setState(() {
                  _selectedInstructor = inst;
                  _selectedDate = null;
                  _selectedSlot = null;
                  _instructorAppts = [];
                });
                unawaited(_loadAppointments());
              },
              l10n: l10n,
            ),
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('${l10n.error}: $e'),
          ),
          const SizedBox(height: 20),

          // 3. Date picker
          Text(l10n.selectDate,
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed:
                _selectedInstructor == null ? null : () => _pickDate(context),
            icon: const Icon(Icons.calendar_today),
            label: Text(
              _selectedDate != null
                  ? AppDateUtils.formatDate(_selectedDate!)
                  : l10n.selectDate,
            ),
          ),
          if (_selectedDate != null && _selectedInstructor != null) ...[
            if (_isBlockedDate()) ...[
              const SizedBox(height: 8),
              Text(
                isTr
                    ? 'Bu tarih engellenmiş.'
                    : 'This date is blocked by the instructor.',
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
          const SizedBox(height: 20),

          // 4. Time slot picker
          Text(l10n.selectTime,
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          if (_selectedInstructor != null && _selectedDate != null)
            _buildSlotPicker(l10n, isTr)
          else
            Text(
              isTr
                  ? 'Slot görmek için öğretim görevlisi ve tarih seçin.'
                  : 'Select an instructor and date to see available slots.',
              style: TextStyle(color: Theme.of(context).hintColor),
            ),

          const SizedBox(height: 32),

          // Submit
          FilledButton(
            onPressed: _canSubmit ? () => _submit(l10n, isTr) : null,
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.confirm),
          ),
        ],
      ),
    );
  }

  bool get _canSubmit =>
      _selectedStudent != null &&
      _selectedInstructor != null &&
      _selectedDate != null &&
      _selectedSlot != null &&
      !_submitting;

  // Returns true when the entire selected day is blocked for the instructor.
  bool _isBlockedDate() {
    if (_selectedDate == null || _selectedInstructor == null) return false;
    return _isDayBlockedForInstructor(
        _selectedInstructor!.instructor, _selectedDate!);
  }

  bool _isDayBlockedForInstructor(InstructorModel inst, DateTime day) {
    final dayStr = AppDateUtils.formatDate(day);
    final dow = day.weekday;

    if (inst.blockedDates.contains(dayStr)) return true;

    for (final bs in inst.blockedSlots) {
      if (bs.date != null && bs.endDate != null) {
        final s = AppDateUtils.parseDate(bs.date!);
        final e = AppDateUtils.parseDate(bs.endDate!);
        if (s != null && e != null && !day.isBefore(s) && !day.isAfter(e)) {
          return true;
        }
        continue;
      }
      if (bs.date != null && bs.date == dayStr && bs.startTime == null) {
        return true;
      }
      if (bs.daysOfWeek.contains(dow) &&
          bs.date == null &&
          bs.startTime == null) {
        return true;
      }
    }

    if (inst.weeklySlots.isNotEmpty &&
        !inst.weeklySlots.any((s) => s.dayOfWeek == dow)) {
      return true;
    }

    return false;
  }

  bool _isDayAvailable() {
    if (_selectedDate == null || _selectedInstructor == null) return false;
    return !_isDayBlockedForInstructor(
        _selectedInstructor!.instructor, _selectedDate!);
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today.add(const Duration(days: 1)),
      firstDate: today,
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedSlot = null;
      });
      await _loadAppointments();
    }
  }

  Widget _buildSlotPicker(AppLocalizations l10n, bool isTr) {
    final inst = _selectedInstructor!.instructor;
    final slots =
        AppDateUtils.generateSlots(inst.workingHours.start, inst.workingHours.end);

    if (!_isDayAvailable()) {
      return Text(
        isTr
            ? 'Bu tarih için uygun slot bulunmuyor.'
            : 'No available slots for this date.',
        style: const TextStyle(color: Colors.red),
      );
    }

    if (slots.isEmpty) {
      return Text(
        isTr ? 'Slot bulunamadı.' : 'No slots found.',
        style: TextStyle(color: Theme.of(context).hintColor),
      );
    }

    if (_loadingAppts) {
      return const Center(child: CircularProgressIndicator());
    }

    final dayStr = AppDateUtils.formatDate(_selectedDate!);
    final now = DateTime.now();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: slots.map((slot) {
        final isSelected = slot == _selectedSlot;
        final slotDt = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
          int.parse(slot.split(':')[0]),
          int.parse(slot.split(':')[1]),
        );
        final isPast = slotDt.isBefore(now);

        // Count pending+approved bookings for this slot (Issue 10)
        final bookedCount = _instructorAppts
            .where((a) =>
                a.slotDate == dayStr &&
                a.startTime == slot &&
                (a.status == AppointmentStatus.pending ||
                    a.status == AppointmentStatus.approved))
            .length;
        final isFull = bookedCount >= 2;

        return ChoiceChip(
          label: Text(isFull ? '$slot ($bookedCount/2)' : slot),
          selected: isSelected,
          onSelected: (isPast || isFull)
              ? null
              : (_) => setState(
                    () => _selectedSlot = _selectedSlot == slot ? null : slot,
                  ),
        );
      }).toList(),
    );
  }

  Future<void> _submit(AppLocalizations l10n, bool isTr) async {
    if (!_canSubmit) return;
    setState(() => _submitting = true);

    try {
      final student = _selectedStudent!;
      final instructor = _selectedInstructor!;
      final dayStr = AppDateUtils.formatDate(_selectedDate!);
      final endSlot = _computeEndTime(_selectedSlot!);

      final now = DateTime.now();
      final settings = ref.read(adminGlobalSettingsProvider).asData?.value;
      final deadline = settings != null
          ? now.add(Duration(hours: settings.responseDeadlineHours))
          : null;

      final appointment = AppointmentModel(
        id: '',
        studentId: student.student.uid,
        instructorId: instructor.instructor.uid,
        departmentId: instructor.instructor.departmentId ?? '',
        slotDate: dayStr,
        startTime: _selectedSlot!,
        endTime: endSlot,
        status: AppointmentStatus.pending,
        createdAt: now,
        updatedAt: now,
        responseDeadline: deadline,
      );

      final created = await ref
          .read(appointmentRepositoryProvider)
          .createAppointment(appointment);

      // Notify the instructor
      final studentName = student.user.fullName;
      await ref.read(notificationRepositoryProvider).createNotification(
            NotificationModel(
              id: '',
              userId: instructor.instructor.uid,
              type: 'appointment_request',
              title: const LocalizedString(
                tr: 'Yeni Randevu Talebi (Admin)',
                en: 'New Appointment Request (Admin)',
              ),
              body: LocalizedString(
                tr: '$studentName icin $dayStr - ${_selectedSlot!} randevusu yonetici tarafindan olusturuldu.',
                en: 'An appointment for $studentName on $dayStr at ${_selectedSlot!} was created by an admin.',
              ),
              appointmentId: created.id,
              createdAt: DateTime.now(),
            ),
          );

      ref.invalidate(adminAppointmentsProvider);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.success),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.error}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _computeEndTime(String slot) {
    final parts = slot.split(':');
    final dt = DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1]))
        .add(const Duration(minutes: 30));
    return AppDateUtils.formatTime(dt);
  }
}

// ---------------------------------------------------------------------------
// Student searchable selector
// ---------------------------------------------------------------------------

class _StudentSearchField extends StatefulWidget {
  const _StudentSearchField({
    required this.students,
    required this.selected,
    required this.isTr,
    required this.onSelected,
    required this.l10n,
  });

  final List<AdminStudentView> students;
  final AdminStudentView? selected;
  final bool isTr;
  final ValueChanged<AdminStudentView?> onSelected;
  final AppLocalizations l10n;

  @override
  State<_StudentSearchField> createState() => _StudentSearchFieldState();
}

class _StudentSearchFieldState extends State<_StudentSearchField> {
  @override
  Widget build(BuildContext context) {
    return Autocomplete<AdminStudentView>(
      displayStringForOption: (s) =>
          '${s.user.fullName} (${s.student.studentNumber})',
      optionsBuilder: (textEditingValue) {
        final query = textEditingValue.text.toLowerCase();
        if (query.isEmpty) return widget.students;
        return widget.students.where((s) {
          final name = s.user.fullName.toLowerCase();
          final num = s.student.studentNumber.toLowerCase();
          return name.contains(query) || num.contains(query);
        });
      },
      onSelected: widget.onSelected,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        if (widget.selected != null && controller.text.isEmpty) {
          controller.text =
              '${widget.selected!.user.fullName} (${widget.selected!.student.studentNumber})';
        }
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: '${widget.l10n.searchByName} / ${widget.l10n.searchByStudentNumber}',
            suffixIcon: widget.selected != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      controller.clear();
                      widget.onSelected(null);
                    },
                  )
                : null,
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Instructor dropdown
// ---------------------------------------------------------------------------

class _InstructorDropdown extends StatelessWidget {
  const _InstructorDropdown({
    required this.instructors,
    required this.selected,
    required this.isTr,
    required this.onSelected,
    required this.l10n,
  });

  final List<AdminInstructorView> instructors;
  final AdminInstructorView? selected;
  final bool isTr;
  final ValueChanged<AdminInstructorView?> onSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<AdminInstructorView>(
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        hintText: l10n.selectInstructor,
      ),
      isExpanded: true,
      initialValue: selected,
      items: instructors
          .map(
            (inst) => DropdownMenuItem(
              value: inst,
              child: Text(
                '${inst.user.fullName} (${inst.departmentName(isTr ? 'tr' : 'en')})',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: onSelected,
    );
  }
}
