import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/instructor_model.dart';
import '../../shared/providers/auth_providers.dart';
import '../../shared/providers/repository_providers.dart';

// ignore: specify_nonobvious_property_types // Reason: Riverpod type
final _instructorAvailabilityProvider = StreamProvider.autoDispose.family<InstructorModel?, String>(
  (ref, uid) =>
      ref.watch(instructorRepositoryProvider).watchInstructor(uid),
);

// ─── display helpers ──────────────────────────────────────────────────────────

String _longDate(String dateStr, bool isTr) {
  final dt = AppDateUtils.parseDate(dateStr);
  if (dt == null) return dateStr;
  final days = isTr
      ? ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar']
      : ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  final months = isTr
      ? ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
         'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık']
      : ['January', 'February', 'March', 'April', 'May', 'June',
         'July', 'August', 'September', 'October', 'November', 'December'];
  return '${dt.day} ${months[dt.month - 1]} ${days[dt.weekday - 1]} ${dt.year}';
}

List<String> _dayNames(bool isTr) => isTr
    ? ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar']
    : ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

String _slotTitle(BlockedSlot slot, bool isTr) {
  if (slot.name != null && slot.name!.isNotEmpty) return slot.name!;
  return _slotSubtitle(slot, isTr);
}

String _slotSubtitle(BlockedSlot slot, bool isTr) {
  // Date range
  if (slot.date != null && slot.endDate != null) {
    return '${_longDate(slot.date!, isTr)} – ${_longDate(slot.endDate!, isTr)}';
  }
  // Weekly recurring
  if (slot.daysOfWeek.isNotEmpty) {
    final names = _dayNames(isTr);
    final dayList =
        (slot.daysOfWeek.toList()..sort()).map((d) => names[d - 1]).join(', ');
    final when = isTr ? 'Her $dayList' : 'Every $dayList';
    return slot.startTime == null
        ? '$when — ${isTr ? 'Tüm Gün' : 'All Day'}'
        : '$when — ${slot.startTime}-${slot.endTime}';
  }
  // Single date
  if (slot.date != null) {
    return slot.startTime == null
        ? '${slot.date} — ${isTr ? 'Tüm Gün' : 'All Day'}'
        : '${slot.date} — ${slot.startTime}-${slot.endTime}';
  }
  return '';
}

// ─── main screen ─────────────────────────────────────────────────────────────

class InstructorAvailabilityScreen extends ConsumerWidget {
  const InstructorAvailabilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).asData?.value;
    if (user == null) return const Scaffold();

    final instructorAsync = ref.watch(_instructorAvailabilityProvider(user.uid));
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myAvailability),
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: instructorAsync.when(
        data: (instructor) {
          if (instructor == null) {
            return const Center(child: Text('Data not found'));
          }
          return _AvailabilityBody(instructor: instructor, uid: user.uid);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

// ─── body ─────────────────────────────────────────────────────────────────────

class _AvailabilityBody extends ConsumerStatefulWidget {
  const _AvailabilityBody({required this.instructor, required this.uid});

  final InstructorModel instructor;
  final String uid;

  @override
  ConsumerState<_AvailabilityBody> createState() => _AvailabilityBodyState();
}

class _AvailabilityBodyState extends ConsumerState<_AvailabilityBody> {
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;

  @override
  void initState() {
    super.initState();
    final s = widget.instructor.workingHours.start.split(':');
    _startTime = TimeOfDay(hour: int.parse(s[0]), minute: int.parse(s[1]));
    final e = widget.instructor.workingHours.end.split(':');
    _endTime = TimeOfDay(hour: int.parse(e[0]), minute: int.parse(e[1]));
    // Silently remove expired non-recurring blocked entries on screen open.
    unawaited(_cleanExpiredBlocks());
  }

  Future<void> _cleanExpiredBlocks() async {
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final repo = ref.read(instructorRepositoryProvider);

    // 1. blockedDates — single strings like "dd.MM.yyyy"
    for (final d in List<String>.from(widget.instructor.blockedDates)) {
      final dt = AppDateUtils.parseDate(d);
      if (dt != null && dt.isBefore(todayNorm)) {
        await repo.removeBlockedDate(widget.uid, d);
      }
    }

    // 2. blockedSlots — skip weekly-recurring (daysOfWeek non-empty & date null)
    for (final slot in List<BlockedSlot>.from(widget.instructor.blockedSlots)) {
      // Weekly recurring → never auto-delete
      if (slot.daysOfWeek.isNotEmpty && slot.date == null) continue;

      // Date range: expired when endDate has passed
      if (slot.date != null && slot.endDate != null) {
        final end = AppDateUtils.parseDate(slot.endDate!);
        if (end != null && end.isBefore(todayNorm)) {
          await repo.removeBlockedSlot(widget.uid, slot);
        }
        continue;
      }

      // Single date: expired when date has passed
      if (slot.date != null && slot.daysOfWeek.isEmpty) {
        final dt = AppDateUtils.parseDate(slot.date!);
        if (dt != null && dt.isBefore(todayNorm)) {
          await repo.removeBlockedSlot(widget.uid, slot);
        }
      }
    }
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  void _openAddScreen(BuildContext context, {BlockedSlot? existing}) {
    unawaited(Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _AddBlockedSlotScreen(uid: widget.uid, existing: existing),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final l10n = AppLocalizations.of(context)!;
    final blockedDates = widget.instructor.blockedDates;
    final blockedSlots = widget.instructor.blockedSlots;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Working hours ────────────────────────────────────────────
          Text(l10n.workingHours,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final p = await showTimePicker(
                        context: context, initialTime: _startTime);
                    if (p != null) {
                      setState(() => _startTime = p);
                      await ref.read(instructorRepositoryProvider).updateAvailability(
                            widget.uid,
                            workingHours:
                                WorkingHours(start: _fmt(p), end: _fmt(_endTime)),
                          );
                    }
                  },
                  child: Text('${isTr ? 'Başlangıç' : 'Start'}: ${_fmt(_startTime)}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final p = await showTimePicker(
                        context: context, initialTime: _endTime);
                    if (p != null) {
                      setState(() => _endTime = p);
                      await ref.read(instructorRepositoryProvider).updateAvailability(
                            widget.uid,
                            workingHours:
                                WorkingHours(start: _fmt(_startTime), end: _fmt(p)),
                          );
                    }
                  },
                  child: Text('${isTr ? 'Bitiş' : 'End'}: ${_fmt(_endTime)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Blocked times ────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTr ? 'Kapalı Zamanlar' : 'Blocked Times',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _openAddScreen(context),
              ),
            ],
          ),
          if (blockedDates.isEmpty && blockedSlots.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child:
                  Text(isTr ? 'Kapalı zaman bulunmuyor' : 'No blocked times'),
            )
          else ...[
            // Legacy full-day single-date blocks
            ...blockedDates.map((d) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(d),
                  subtitle: Text(isTr ? 'Tüm Gün' : 'All Day'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => ref
                        .read(instructorRepositoryProvider)
                        .removeBlockedDate(widget.uid, d),
                  ),
                )),
            // Structured blocks — tappable for editing
            ...blockedSlots.map((slot) {
              final title = _slotTitle(slot, isTr);
              final subtitle = (slot.name != null && slot.name!.isNotEmpty)
                  ? _slotSubtitle(slot, isTr)
                  : null;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => _openAddScreen(context, existing: slot),
                title: Text(title),
                subtitle: subtitle != null ? Text(subtitle) : null,
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => ref
                      .read(instructorRepositoryProvider)
                      .removeBlockedSlot(widget.uid, slot),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

// ─── Add / Edit blocked slot screen ──────────────────────────────────────────

enum _BlockType { specificDate, dateRange, weekly }

class _AddBlockedSlotScreen extends ConsumerStatefulWidget {
  const _AddBlockedSlotScreen({required this.uid, this.existing});

  final String uid;
  final BlockedSlot? existing;

  @override
  ConsumerState<_AddBlockedSlotScreen> createState() =>
      _AddBlockedSlotScreenState();
}

class _AddBlockedSlotScreenState extends ConsumerState<_AddBlockedSlotScreen> {
  _BlockType _type = _BlockType.specificDate;
  final _nameController = TextEditingController();
  DateTime? _date;
  DateTime? _endDate;
  Set<int> _daysOfWeek = {1};
  bool _allDay = true;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    if (ex == null) return;

    _nameController.text = ex.name ?? '';

    if (ex.daysOfWeek.isNotEmpty) {
      _type = _BlockType.weekly;
      _daysOfWeek = Set.from(ex.daysOfWeek);
    } else if (ex.endDate != null) {
      _type = _BlockType.dateRange;
      _date = AppDateUtils.parseDate(ex.date!);
      _endDate = AppDateUtils.parseDate(ex.endDate!);
    } else if (ex.date != null) {
      _type = _BlockType.specificDate;
      _date = AppDateUtils.parseDate(ex.date!);
    }

    _allDay = ex.startTime == null;
    if (ex.startTime != null) {
      final sp = ex.startTime!.split(':');
      _startTime =
          TimeOfDay(hour: int.parse(sp[0]), minute: int.parse(sp[1]));
    }
    if (ex.endTime != null) {
      final ep = ex.endTime!.split(':');
      _endTime = TimeOfDay(hour: int.parse(ep[0]), minute: int.parse(ep[1]));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  int _toMin(TimeOfDay t) => t.hour * 60 + t.minute;

  bool get _timeValid => _allDay || _toMin(_startTime) < _toMin(_endTime);

  bool get _canSave {
    if (_saving || !_timeValid) return false;
    return switch (_type) {
      _BlockType.specificDate => _date != null,
      _BlockType.dateRange => _date != null && _endDate != null,
      _BlockType.weekly => _daysOfWeek.isNotEmpty,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final shortDayNames = isTr
        ? ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']
        : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _isEditing
                ? (isTr ? 'Kapalı Zamanı Düzenle' : 'Edit Blocked Time')
                : (isTr ? 'Kapalı Zaman Ekle' : 'Add Blocked Time'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Name ──────────────────────────────────────────────
              Text(isTr ? 'İsim (İsteğe bağlı)' : 'Name (optional)',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: isTr ? 'ör. Sömestr' : 'e.g. Holiday',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 24),

              // ── Type ──────────────────────────────────────────────
              Text(isTr ? 'Tür' : 'Type',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(isTr ? 'Belirli Gün' : 'Specific Date'),
                    selected: _type == _BlockType.specificDate,
                    onSelected: (_) =>
                        setState(() => _type = _BlockType.specificDate),
                  ),
                  ChoiceChip(
                    label: Text(isTr ? 'Tarih Aralığı' : 'Date Range'),
                    selected: _type == _BlockType.dateRange,
                    onSelected: (_) =>
                        setState(() => _type = _BlockType.dateRange),
                  ),
                  ChoiceChip(
                    label: Text(
                        isTr ? 'Haftalık Tekrar' : 'Weekly Recurring'),
                    selected: _type == _BlockType.weekly,
                    onSelected: (_) =>
                        setState(() => _type = _BlockType.weekly),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Date / day selection ───────────────────────────────
              if (_type == _BlockType.specificDate) ...[
                Text(isTr ? 'Tarih' : 'Date',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _DateButton(
                  label: _date != null
                      ? AppDateUtils.formatDate(_date!)
                      : (isTr ? 'Tarih seçin' : 'Select date'),
                  onTap: () async {
                    final p = await _pickDate(context, _date);
                    if (p != null) setState(() => _date = p);
                  },
                ),
              ],

              if (_type == _BlockType.dateRange) ...[
                Text(isTr ? 'Başlangıç Tarihi' : 'Start Date',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _DateButton(
                  label: _date != null
                      ? AppDateUtils.formatDate(_date!)
                      : (isTr ? 'Tarih seçin' : 'Select date'),
                  onTap: () async {
                    final p = await _pickDate(context, _date);
                    if (p != null) setState(() => _date = p);
                  },
                ),
                const SizedBox(height: 16),
                Text(isTr ? 'Bitiş Tarihi' : 'End Date',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _DateButton(
                  label: _endDate != null
                      ? AppDateUtils.formatDate(_endDate!)
                      : (isTr ? 'Tarih seçin' : 'Select date'),
                  onTap: () async {
                    final first = _date ?? DateTime.now();
                    final p = await showDatePicker(
                      context: context,
                      initialDate: _endDate ?? first,
                      firstDate: first,
                      lastDate:
                          DateTime.now().add(const Duration(days: 365)),
                    );
                    if (p != null) setState(() => _endDate = p);
                  },
                ),
              ],

              if (_type == _BlockType.weekly) ...[
                Text(isTr ? 'Günler' : 'Days',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(7, (i) {
                    final day = i + 1;
                    final selected = _daysOfWeek.contains(day);
                    return FilterChip(
                      label: Text(shortDayNames[i]),
                      selected: selected,
                      onSelected: (v) => setState(() {
                        if (v) {
                          _daysOfWeek.add(day);
                        } else if (_daysOfWeek.length > 1) {
                          // En az bir gün seçili kalmalı
                          _daysOfWeek.remove(day);
                        }
                      }),
                    );
                  }),
                ),
              ],

              // ── Time range (not shown for date ranges) ────────────
              if (_type != _BlockType.dateRange) ...[
                const SizedBox(height: 24),
                Text(isTr ? 'Zaman Aralığı' : 'Time Range',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                SwitchListTile(
                  title: Text(isTr ? 'Tüm gün' : 'All day'),
                  value: _allDay,
                  onChanged: (v) => setState(() => _allDay = v),
                  contentPadding: EdgeInsets.zero,
                ),
                if (!_allDay) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final p = await showTimePicker(
                                context: context,
                                initialTime: _startTime);
                            if (p != null) setState(() => _startTime = p);
                          },
                          child: Text(
                              '${isTr ? 'Başlangıç' : 'Start'}: ${_fmt(_startTime)}'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final p = await showTimePicker(
                                context: context, initialTime: _endTime);
                            if (p != null) setState(() => _endTime = p);
                          },
                          child: Text(
                              '${isTr ? 'Bitiş' : 'End'}: ${_fmt(_endTime)}'),
                        ),
                      ),
                    ],
                  ),
                  if (!_timeValid) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.error_outline,
                            size: 16, color: colorScheme.error),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            isTr
                                ? 'Başlangıç saati bitiş saatinden önce olmalıdır'
                                : 'Start time must be before end time',
                            style: TextStyle(
                                color: colorScheme.error, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ],

              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _canSave ? _handleSave : null,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isTr
                          ? (_isEditing ? 'Kaydet' : 'Ekle')
                          : (_isEditing ? 'Save' : 'Add')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<DateTime?> _pickDate(BuildContext context, DateTime? initial) =>
      showDatePicker(
        context: context,
        initialDate: initial ?? DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );

  Future<void> _handleSave() async {
    final name = _nameController.text.trim().isEmpty
        ? null
        : _nameController.text.trim();

    final slot = switch (_type) {
      _BlockType.specificDate => BlockedSlot(
          name: name,
          date: AppDateUtils.formatDate(_date!),
          startTime: _allDay ? null : _fmt(_startTime),
          endTime: _allDay ? null : _fmt(_endTime),
        ),
      _BlockType.dateRange => BlockedSlot(
          name: name,
          date: AppDateUtils.formatDate(_date!),
          endDate: AppDateUtils.formatDate(_endDate!),
        ),
      _BlockType.weekly => BlockedSlot(
          name: name,
          daysOfWeek: _daysOfWeek.toList()..sort(),
          startTime: _allDay ? null : _fmt(_startTime),
          endTime: _allDay ? null : _fmt(_endTime),
        ),
    };

    setState(() => _saving = true);
    final repo = ref.read(instructorRepositoryProvider);
    // Editing: remove old first, then add updated
    if (widget.existing != null) {
      await repo.removeBlockedSlot(widget.uid, widget.existing!);
    }
    await repo.addBlockedSlot(widget.uid, slot);
    if (mounted) Navigator.pop(context);
  }
}

// ─── shared widget ────────────────────────────────────────────────────────────

class _DateButton extends StatelessWidget {
  const _DateButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          icon: const Icon(Icons.calendar_today, size: 18),
          label: Text(label),
          onPressed: onTap,
        ),
      );
}
