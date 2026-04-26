import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/instructor_model.dart';
import '../../shared/providers/repository_providers.dart';
import '../providers/admin_providers.dart';
import '../providers/admin_view_models.dart';
import 'admin_bulk_import_screen.dart';
import 'admin_edit_instructor_screen.dart';

class AdminInstructorsScreen extends ConsumerWidget {
  const AdminInstructorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final instructorsAsync = ref.watch(filteredAdminInstructorsProvider);

    return Scaffold(
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'bulk_import',
            onPressed: () => _showBulkImportDialog(context, ref),
            tooltip: l10n.bulkImport,
            child: const Icon(Icons.upload_file),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'add_instructor',
            onPressed: () => _showAddInstructorDialog(context, ref),
            tooltip: l10n.addInstructor,
            child: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchInstructors,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) =>
                  ref.read(adminInstructorSearchProvider.notifier).state = v,
            ),
          ),
          // Instructor list
          Expanded(
            child: instructorsAsync.when(
              data: (instructors) {
                if (instructors.isEmpty) {
                  return Center(child: Text(l10n.noInstructorsFound));
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(adminInstructorsProvider);
                  },
                  child: ListView.builder(
                    itemCount: instructors.length,
                    itemBuilder: (_, i) {
                      final view = instructors[i];
                      final user = view.user;
                      final inst = view.instructor;
                      final deptName = view.departmentName(langCode);
                      final initials = _initials(user.fullName);
                      final displayName =
                          '${inst.title} ${user.fullName}';

                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(initials),
                        ),
                        title: Text(displayName),
                        subtitle: Text(deptName),
                        trailing: _buildPopupMenu(
                          context,
                          ref,
                          view,
                          l10n,
                        ),
                        onTap: () => openAdminEditInstructorScreen(
                          context: context,
                          ref: ref,
                          view: view,
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('${l10n.error}: $e')),
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '?';
  }

  Widget _buildPopupMenu(
    BuildContext context,
    WidgetRef ref,
    AdminInstructorView view,
    AppLocalizations l10n,
  ) {
    final user = view.user;
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'edit':
            openAdminEditInstructorScreen(
              context: context,
              ref: ref,
              view: view,
            );
          case 'delete':
            unawaited(_confirmDelete(context, ref, view, l10n));
          case 'toggle_active':
            _toggleActive(context, ref, user, l10n);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: ListTile(
            leading: const Icon(Icons.edit),
            title: Text(l10n.edit),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'toggle_active',
          child: ListTile(
            leading: Icon(
              user.isActive ? Icons.block : Icons.check_circle,
            ),
            title: Text(
              user.isActive ? l10n.deactivate : l10n.activate,
            ),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: Text(
              l10n.delete,
              style: const TextStyle(color: Colors.red),
            ),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }

  void _toggleActive(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
    AppLocalizations l10n,
  ) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProviderScope(
          child: _ToggleActiveScreen(user: user),
        ),
      ),
    ));
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AdminInstructorView view,
    AppLocalizations l10n,
  ) async {
    final appointments = await ref
        .read(appointmentRepositoryProvider)
        .getAllAppointments(
          instructorId: view.instructor.uid,
          status: 'pending',
        );
    final hasPending = appointments.isNotEmpty;
    if (!context.mounted) return;

    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProviderScope(
          child: _DeleteInstructorScreen(
              view: view, hasPendingAppointments: hasPending),
        ),
      ),
    ));
  }

  void _showAddInstructorDialog(BuildContext context, WidgetRef ref) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => const ProviderScope(
          child: _AddInstructorScreen(),
        ),
      ),
    ));
  }

  void _showBulkImportDialog(BuildContext context, WidgetRef ref) {
    openAdminBulkImportScreen(context, ref);
  }
}

// ---------------------------------------------------------------------------
// Add Instructor Screen
// ---------------------------------------------------------------------------

class _AddInstructorScreen extends ConsumerStatefulWidget {
  const _AddInstructorScreen();

  @override
  ConsumerState<_AddInstructorScreen> createState() =>
      _AddInstructorScreenState();
}

class _AddInstructorScreenState extends ConsumerState<_AddInstructorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String? _selectedTitle;
  String? _selectedDepartmentId;
  bool _loading = false;
  bool _obscurePassword = true;

  List<String> _titleKeys(AppLocalizations l10n) => [
        l10n.dr,
        l10n.prof,
        l10n.assocProf,
        l10n.assistProf,
        l10n.lecturer,
        l10n.researchAssistant,
      ];

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDepartmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseSelectDepartment)),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final secondaryApp = await Firebase.initializeApp(
        name: 'secondary_instructor_create',
        options: Firebase.app().options,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      late String uid;
      try {
        final credential =
            await secondaryAuth.createUserWithEmailAndPassword(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        );
        uid = credential.user!.uid;
        await secondaryAuth.signOut();
      } finally {
        await secondaryApp.delete();
      }

      final user = UserModel(
        uid: uid,
        firstName: _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        role: UserRole.instructor,
        isActive: true,
        createdAt: DateTime.now(),
      );
      final instructor = InstructorModel(
        uid: uid,
        title: _selectedTitle!,
        departmentId: _selectedDepartmentId,
        weeklySlots: const [
          WeeklySlot(dayOfWeek: 1, startTime: '09:00', endTime: '17:00'),
          WeeklySlot(dayOfWeek: 2, startTime: '09:00', endTime: '17:00'),
          WeeklySlot(dayOfWeek: 3, startTime: '09:00', endTime: '17:00'),
          WeeklySlot(dayOfWeek: 4, startTime: '09:00', endTime: '17:00'),
          WeeklySlot(dayOfWeek: 5, startTime: '09:00', endTime: '17:00'),
        ],
      );

      await ref
          .read(instructorRepositoryProvider)
          .createInstructor(user: user, instructor: instructor);
      final adminUid = FirebaseAuth.instance.currentUser?.uid ?? '';
      unawaited(ref.read(logRepositoryProvider).logInstructorCreate(
            adminUid,
            uid,
          ));

      if (mounted) {
        Navigator.pop(context);
        ref.invalidate(adminInstructorsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.instructorAddedSuccess),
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
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final titles = _titleKeys(l10n);
    final departmentsAsync = ref.watch(adminDepartmentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addInstructor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _firstNameCtrl,
                      decoration:
                          InputDecoration(labelText: l10n.firstName),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? l10n.required
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lastNameCtrl,
                      decoration:
                          InputDecoration(labelText: l10n.lastName),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? l10n.required
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                decoration: InputDecoration(labelText: l10n.email),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return l10n.required;
                  if (!v.contains('@')) return l10n.invalidEmail;
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordCtrl,
                decoration: InputDecoration(
                  labelText: l10n.temporaryPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                    ),
                  ),
                ),
                obscureText: _obscurePassword,
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.required;
                  if (v.length < 8) return l10n.minChars(8);
                  if (!v.contains(RegExp('[A-Z]'))) {
                    return l10n.mustContainUppercase;
                  }
                  if (!v.contains(RegExp('[0-9]'))) {
                    return l10n.mustContainDigit;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedTitle,
                decoration: InputDecoration(labelText: l10n.title),
                items: titles
                    .map(
                      (t) => DropdownMenuItem(value: t, child: Text(t)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedTitle = v),
                validator: (v) =>
                    v == null || v.isEmpty ? l10n.required : null,
              ),
              const SizedBox(height: 16),
              departmentsAsync.when(
                data: (deps) => DropdownButtonFormField<String>(
                  initialValue: _selectedDepartmentId,
                  decoration:
                      InputDecoration(labelText: l10n.department),
                  items: deps
                      .map(
                        (d) => DropdownMenuItem(
                          value: d.id,
                          child: Text(d.name.en),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedDepartmentId = v),
                  validator: (v) => v == null ? l10n.required : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => Text(l10n.couldNotLoadDepartments),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.add),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Toggle active confirm screen
// ---------------------------------------------------------------------------

class _ToggleActiveScreen extends ConsumerWidget {
  const _ToggleActiveScreen({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final action = user.isActive ? l10n.deactivate : l10n.activate;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.confirmAction),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              user.isActive ? Icons.block : Icons.check_circle,
              size: 48,
              color: user.isActive ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 20),
            Text(
              l10n.activateUser(action, user.fullName),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          user.isActive ? Colors.red : Colors.green,
                    ),
                    onPressed: () async {
                      final newActive = !user.isActive;
                      await ref.read(userRepositoryProvider).updateUser(
                        user.uid,
                        {
                          'isActive': newActive,
                          if (!newActive) 'fcmTokens': <String>[],
                        },
                      );
                      final adminId =
                          FirebaseAuth.instance.currentUser?.uid ?? '';
                      unawaited(ref
                          .read(logRepositoryProvider)
                          .logInstructorToggleActive(
                            adminId,
                            user.uid,
                            newValue: newActive,
                          ));
                      ref.invalidate(adminInstructorsProvider);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: Text(action),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Delete instructor confirm screen
// ---------------------------------------------------------------------------

class _DeleteInstructorScreen extends ConsumerWidget {
  const _DeleteInstructorScreen({
    required this.view,
    required this.hasPendingAppointments,
  });

  final AdminInstructorView view;
  final bool hasPendingAppointments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deleteInstructor),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded,
                size: 48, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              view.user.fullName,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(l10n.deleteInstructorConfirm,
                style: Theme.of(context).textTheme.bodyLarge),
            if (hasPendingAppointments) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning,
                        color: Colors.red.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.pendingAppointmentsWarning,
                        style: TextStyle(
                          color: Colors.red.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.red),
                    onPressed: () async {
                      await ref
                          .read(instructorRepositoryProvider)
                          .deleteInstructor(view.instructor.uid);
                      final adminId =
                          FirebaseAuth.instance.currentUser?.uid ?? '';
                      unawaited(ref
                          .read(logRepositoryProvider)
                          .logInstructorDelete(
                            adminId,
                            view.instructor.uid,
                          ));
                      ref.invalidate(adminInstructorsProvider);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.instructorDeleted),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    child: Text(l10n.delete),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
