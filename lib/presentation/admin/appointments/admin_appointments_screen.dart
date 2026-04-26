import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/appointment_model.dart';
import '../../shared/widgets/appointment_status_badge.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';
import 'admin_appointment_detail_screen.dart';
import 'admin_create_appointment_dialog.dart';

class AdminAppointmentsScreen extends ConsumerWidget {
  const AdminAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final statusFilter = ref.watch(adminAppointmentStatusFilterProvider);
    final dateRange = ref.watch(adminAppointmentDateRangeProvider);
    final appointmentsAsync = ref.watch(filteredAdminAppointmentsProvider);

    return Scaffold(
      body: Column(
        children: [
          // Status filter chips
          _StatusFilterChips(
            selected: statusFilter,
            onSelected: (s) => ref
                .read(adminAppointmentStatusFilterProvider.notifier)
                .state = s,
            l10n: l10n,
          ),

          // Date range chip + picker button
          _DateRangeFilter(
            dateRange: dateRange,
            onPick: () => _pickDateRange(context, ref, dateRange),
            onClear: () => ref
                .read(adminAppointmentDateRangeProvider.notifier)
                .state = null,
            l10n: l10n,
          ),

          // Appointment list
          Expanded(
            child: appointmentsAsync.when(
              data: (list) {
                if (list.isEmpty) {
                  return Center(child: Text(l10n.noAppointmentsFound));
                }
                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(adminAppointmentsProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _AppointmentTile(
                      view: list[i],
                      isTr: isTr,
                      l10n: l10n,
                      onTap: () => openAdminAppointmentDetailScreen(
                        context,
                        ref,
                        list[i],
                        isTr: isTr,
                      ),
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('${l10n.error}: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAdminCreateAppointmentDialog(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.createOnBehalf),
      ),
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    WidgetRef ref,
    DateTimeRange? current,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: current,
    );
    if (picked != null) {
      ref.read(adminAppointmentDateRangeProvider.notifier).state = picked;
    }
  }
}

// ---------------------------------------------------------------------------
// Status filter chips
// ---------------------------------------------------------------------------

class _StatusFilterChips extends StatelessWidget {
  const _StatusFilterChips({
    required this.selected,
    required this.onSelected,
    required this.l10n,
  });

  final AppointmentStatus? selected;
  final ValueChanged<AppointmentStatus?> onSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final entries = <AppointmentStatus?, String>{
      null: l10n.filterAll,
      AppointmentStatus.pending: l10n.pending,
      AppointmentStatus.approved: l10n.approved,
      AppointmentStatus.rejected: l10n.rejected,
      AppointmentStatus.cancelled: l10n.cancelled,
      AppointmentStatus.expired: l10n.expired,
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: entries.entries.map((e) {
          final isSelected = e.key == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(e.value),
              selected: isSelected,
              onSelected: (_) => onSelected(e.key),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Date range filter
// ---------------------------------------------------------------------------

class _DateRangeFilter extends StatelessWidget {
  const _DateRangeFilter({
    required this.dateRange,
    required this.onPick,
    required this.onClear,
    required this.l10n,
  });

  final DateTimeRange? dateRange;
  final VoidCallback onPick;
  final VoidCallback onClear;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd.MM.yyyy');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.date_range),
            tooltip: l10n.dateRange,
            onPressed: onPick,
          ),
          if (dateRange != null) ...[
            const SizedBox(width: 4),
            Expanded(
              child: InputChip(
                label: Text(
                  '${fmt.format(dateRange!.start)} - ${fmt.format(dateRange!.end)}',
                ),
                onDeleted: onClear,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Appointment tile
// ---------------------------------------------------------------------------

class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile({
    required this.view,
    required this.isTr,
    required this.l10n,
    required this.onTap,
  });

  final AdminAppointmentView view;
  final bool isTr;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final appt = view.appointment;
    return ListTile(
      title: Text(
        '${view.studentName} → ${view.instructorName}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${appt.slotDate}  ${appt.startTime} - ${appt.endTime}  |  ${view.departmentName(isTr ? 'tr' : 'en')}',
      ),
      trailing: AppointmentStatusBadge(appointment: appt),
      onTap: onTap,
    );
  }
}
