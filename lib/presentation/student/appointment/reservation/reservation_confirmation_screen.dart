import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'reservation_success_screen.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../data/models/appointment_model.dart';
import '../../../../data/models/department_model.dart';
import '../../../../data/models/instructor_model.dart';
import '../../../../data/models/notification_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../shared/providers/auth_providers.dart';
import '../../../shared/providers/repository_providers.dart';

class ReservationConfirmationScreen extends ConsumerStatefulWidget {
  const ReservationConfirmationScreen({
    required this.instructorUser,
    required this.instructor,
    required this.selectedDay,
    required this.selectedSlot,
    super.key,
  });

  final UserModel instructorUser;
  final InstructorModel instructor;
  final DateTime selectedDay;
  final String selectedSlot;

  @override
  ConsumerState<ReservationConfirmationScreen> createState() => _ReservationConfirmationScreenState();
}

class _ReservationConfirmationScreenState extends ConsumerState<ReservationConfirmationScreen> {
  final TextEditingController _topicController = TextEditingController();
  bool _isLoading = false;
  bool _hasSlotConflict = false;
  DepartmentModel? _department;

  @override
  void initState() {
    super.initState();
    unawaited(_loadData());
  }

  Future<void> _loadData() async {
    final user = ref.read(currentUserProvider).asData?.value;
    final dayStr = AppDateUtils.formatDate(widget.selectedDay);

    final results = await Future.wait([
      if (widget.instructor.departmentId != null)
        ref.read(departmentRepositoryProvider).getDepartments()
      else
        Future.value(<DepartmentModel>[]),
      if (user != null)
        ref.read(appointmentRepositoryProvider).hasStudentSlotConflict(
              user.uid,
              dayStr,
              widget.selectedSlot,
              widget.instructor.uid,
            )
      else
        Future.value(false),
    ]);

    if (!mounted) return;
    setState(() {
      final depts = results[0] as List<DepartmentModel>;
      _department = depts.where((d) => d.id == widget.instructor.departmentId).firstOrNull;
      _hasSlotConflict = results[1] as bool;
    });
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  String _addMinutes(String slot) {
    final parts = slot.split(':');
    final dt = DateTime(
      widget.selectedDay.year,
      widget.selectedDay.month,
      widget.selectedDay.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    ).add(const Duration(minutes: 30));
    return AppDateUtils.formatTime(dt);
  }

  Future<void> _confirmReservation() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final user = ref.read(currentUserProvider).asData?.value;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      final settings = await ref.read(settingsRepositoryProvider).getGlobalSettings();
      final dayStr = AppDateUtils.formatDate(widget.selectedDay);

      final endSlot = _addMinutes(widget.selectedSlot);
      final slotParts = widget.selectedSlot.split(':');
      final slotDateTime = DateTime(
        widget.selectedDay.year,
        widget.selectedDay.month,
        widget.selectedDay.day,
        int.parse(slotParts[0]),
        int.parse(slotParts[1]),
      );
      final now = DateTime.now();
      final DateTime deadline;
      if (!settings.deadlineEnabled) {
        deadline = slotDateTime;
      } else {
        final minutesUntilSlot = slotDateTime.difference(now).inMinutes;
        if (minutesUntilSlot < settings.deadlineNearMinutes) {
          // Too close to slot — deadline is the slot time itself
          deadline = slotDateTime;
        } else if (minutesUntilSlot < 180) {
          deadline = now.add(Duration(minutes: settings.deadlineNearMinutes));
        } else if (minutesUntilSlot < 1440) {
          deadline = now.add(Duration(minutes: settings.deadlineMidMinutes));
        } else {
          deadline = now.add(Duration(hours: settings.responseDeadlineHours));
        }
      }

      final appointment = AppointmentModel(
        id: '',
        studentId: user.uid,
        instructorId: widget.instructor.uid,
        departmentId: widget.instructor.departmentId ?? '',
        slotDate: dayStr,
        startTime: widget.selectedSlot,
        endTime: endSlot,
        status: AppointmentStatus.pending,
        topic: topic,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        responseDeadline: deadline,
      );

      final created = await ref
          .read(appointmentRepositoryProvider)
          .createAppointment(appointment);
      unawaited(ref.read(logRepositoryProvider).logAppointmentCreate(
            user.uid,
            created.id,
            instructorId: widget.instructor.uid,
          ));

      final studentName = user.fullName;
      await ref.read(notificationRepositoryProvider).createNotification(
            NotificationModel(
              id: '',
              userId: widget.instructor.uid,
              type: 'appointment_request',
              title: const LocalizedString(
                tr: 'Yeni Randevu Talebi',
                en: 'New Appointment Request',
              ),
              body: LocalizedString(
                tr: '$studentName ${appointment.slotDate} - ${appointment.startTime} için randevu talebinde bulundu.',
                en: '$studentName has requested an appointment for ${appointment.slotDate} at ${appointment.startTime}.',
              ),
              appointmentId: created.id,
              createdAt: DateTime.now(),
            ),
          );

      if (mounted) {
        setState(() => _isLoading = false);
        // ignore: unawaited_futures // Reason: Navigation push without await
        Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          builder: (_) => const ReservationSuccessScreen(),
        ));
      }
    } on Object catch (e, s) {
      debugPrint('ReservationConfirmationScreen._confirmReservation error: $e\n$s');
      if (mounted) {
        setState(() => _isLoading = false);
        final isTr = Localizations.localeOf(context).languageCode == 'tr';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isTr
                ? 'Randevu oluşturulurken bir hata oluştu.'
                : 'An error occurred while creating the appointment.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final dateStr = AppDateUtils.formatDate(widget.selectedDay);
    
    final dayNamesTr = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final dayNamesEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayName = isTr ? dayNamesTr[widget.selectedDay.weekday - 1] : dayNamesEn[widget.selectedDay.weekday - 1];

    final canSubmit = _topicController.text.trim().isNotEmpty && !_isLoading;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          title: Text(isTr ? 'Randevu Özeti' : 'Booking Summary'),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        isTr ? 'Lütfen aşağıdan detayları onaylayıp randevu nedeninizi belirtin.' : 'Please review details below and provide a reason.',
                        style: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Explicit Date / Time Box
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.event_available_rounded, size: 36, color: colorScheme.primary),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$dateStr ($dayName)',
                                    style: textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${widget.selectedSlot} - ${_addMinutes(widget.selectedSlot)}',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Instructor Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: colorScheme.secondaryContainer,
                              child: Icon(Icons.school, color: colorScheme.onSecondaryContainer, size: 28),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.instructorUser.fullName,
                                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  if (_department != null)
                                    Text(
                                      isTr ? _department!.name.tr : _department!.name.en,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_hasSlotConflict) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.warning_amber_rounded,
                                  color: Colors.red.shade700, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isTr
                                      ? 'Bu saat diliminde başka bir öğretim görevlisiyle zaten bekleyen veya onaylanmış bir randevunuz var.'
                                      : 'You already have a pending or approved appointment with another instructor at this time slot.',
                                  style: TextStyle(
                                      color: Colors.red.shade700, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),

                      // Mandatory Note Field
                      Row(
                        children: [
                          Icon(Icons.notes_rounded, size: 20, color: colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            isTr ? 'Görüşme Konusu (Zorunlu)' : 'Topic / Note (Required)',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _topicController,
                        onChanged: (_) => setState(() {}),
                        maxLines: 5,
                        maxLength: 300,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: isTr 
                              ? 'Ne hakkında görüşmek istiyorsunuz?' 
                              : 'What would you like to discuss?',
                          filled: true,
                          fillColor: colorScheme.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: colorScheme.outline),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: colorScheme.primary, width: 2),
                          ),
                          contentPadding: const EdgeInsets.all(16),
                        ),
                      ),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FilledButton(
                          onPressed: canSubmit ? _confirmReservation : null,
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                                )
                              : Text(
                                  isTr ? 'Talebi Gönder' : 'Submit Request',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
