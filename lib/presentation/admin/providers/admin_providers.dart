import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../data/models/appointment_model.dart';
import '../../../data/models/department_model.dart';
import '../../../data/models/instructor_model.dart';
import '../../../data/models/rejection_reason_model.dart';
import '../../../data/models/settings_model.dart';
import '../../../data/models/student_model.dart';
import '../../../data/models/user_model.dart';
import '../../shared/providers/repository_providers.dart';
import 'admin_view_models.dart';

// ---------------------------------------------------------------------------
// Shared data providers (named — safe to use in build())
// ---------------------------------------------------------------------------

final FutureProvider<List<DepartmentModel>> adminDepartmentsProvider =
    FutureProvider.autoDispose<List<DepartmentModel>>((ref) {
  return ref.watch(departmentRepositoryProvider).getDepartments();
});

final StreamProvider<List<DepartmentModel>>
    adminDepartmentsStreamProvider =
    StreamProvider.autoDispose<List<DepartmentModel>>((ref) {
  return ref.watch(departmentRepositoryProvider).watchDepartments();
});

final StreamProvider<GlobalSettings> adminGlobalSettingsProvider =
    StreamProvider.autoDispose<GlobalSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).watchGlobalSettings();
});

final StreamProvider<List<RejectionReasonModel>>
    adminRejectionReasonsProvider =
    StreamProvider.autoDispose<List<RejectionReasonModel>>((ref) {
  return ref.watch(settingsRepositoryProvider).watchRejectionReasons();
});

final FutureProvider<List<StudentModel>> adminAllStudentsRawProvider =
    FutureProvider.autoDispose((ref) {
  return ref.watch(studentRepositoryProvider).getAllStudents();
});

final FutureProvider<List<InstructorModel>>
    adminAllInstructorsRawProvider = FutureProvider.autoDispose((ref) {
  return ref.watch(instructorRepositoryProvider).getAllInstructors();
});

final FutureProvider<List<AppointmentModel>>
    adminAllAppointmentsRawProvider = FutureProvider.autoDispose((ref) {
  return ref.watch(appointmentRepositoryProvider).getAllAppointments();
});

final FutureProvider<List<UserModel>> adminAllUsersRawProvider =
    FutureProvider.autoDispose((ref) async {
  final userRepo = ref.watch(userRepositoryProvider);
  final students = await ref.watch(studentRepositoryProvider).getAllStudents();
  final users = <UserModel>[];
  for (final s in students) {
    try {
      final u = await userRepo.getUser(s.uid);
      if (u != null) users.add(u);
    } on Exception catch (_) {}
  }
  return users;
});

// ---------------------------------------------------------------------------
// Filter state providers
// ---------------------------------------------------------------------------

final StateProvider<AppointmentStatus?> adminAppointmentStatusFilterProvider =
    StateProvider<AppointmentStatus?>((ref) => null);

final StateProvider<DateTimeRange?> adminAppointmentDateRangeProvider =
    StateProvider<DateTimeRange?>((ref) => null);

final StateProvider<String> adminStudentSearchProvider =
    StateProvider<String>((ref) => '');

final StateProvider<String> adminInstructorSearchProvider =
    StateProvider<String>((ref) => '');

// ---------------------------------------------------------------------------
// Joined data providers
// ---------------------------------------------------------------------------

final FutureProvider<List<AdminAppointmentView>>
    adminAppointmentsProvider =
    FutureProvider.autoDispose<List<AdminAppointmentView>>((ref) async {
  final repo = ref.watch(appointmentRepositoryProvider);
  final userRepo = ref.watch(userRepositoryProvider);
  final deptRepo = ref.watch(departmentRepositoryProvider);

  final appointments = await repo.getAllAppointments();
  final departments = await deptRepo.getDepartments();

  // Batch fetch all unique user IDs
  final userIds = <String>{};
  for (final a in appointments) {
    userIds.add(a.studentId);
    userIds.add(a.instructorId);
  }

  final users = <String, UserModel>{};
  for (final uid in userIds) {
    try {
      final user = await userRepo.getUser(uid);
      if (user != null) users[uid] = user;
    } on Exception catch (_) {}
  }

  final deptMap = {for (final d in departments) d.id: d};

  return appointments
      .map((a) => AdminAppointmentView(
            appointment: a,
            studentName: users[a.studentId]?.fullName ?? a.studentId,
            instructorName:
                users[a.instructorId]?.fullName ?? a.instructorId,
            departmentNameTr: deptMap[a.departmentId]?.name.tr,
            departmentNameEn: deptMap[a.departmentId]?.name.en,
          ))
      .toList();
});

final FutureProvider<List<AdminStudentView>> adminStudentsProvider =
    FutureProvider.autoDispose<List<AdminStudentView>>((ref) async {
  final studentRepo = ref.watch(studentRepositoryProvider);
  final userRepo = ref.watch(userRepositoryProvider);
  final deptRepo = ref.watch(departmentRepositoryProvider);

  final students = await studentRepo.getAllStudents();
  final departments = await deptRepo.getDepartments();

  final deptMap = {for (final d in departments) d.id: d};

  final views = <AdminStudentView>[];
  for (final student in students) {
    try {
      final user = await userRepo.getUser(student.uid);
      if (user != null && user.role == UserRole.student) {
        final dept = deptMap[student.departmentId];
        views.add(AdminStudentView(
          student: student,
          user: user,
          departmentNameTr: dept?.name.tr,
          departmentNameEn: dept?.name.en,
        ));
      }
    } on Exception catch (_) {}
  }

  return views;
});

final FutureProvider<List<AdminInstructorView>>
    adminInstructorsProvider =
    FutureProvider.autoDispose<List<AdminInstructorView>>((ref) async {
  final instructorRepo = ref.watch(instructorRepositoryProvider);
  final userRepo = ref.watch(userRepositoryProvider);
  final deptRepo = ref.watch(departmentRepositoryProvider);

  final instructors = await instructorRepo.getAllInstructors();
  final departments = await deptRepo.getDepartments();

  final deptMap = {for (final d in departments) d.id: d};

  final views = <AdminInstructorView>[];
  for (final instructor in instructors) {
    try {
      final user = await userRepo.getUser(instructor.uid);
      if (user != null) {
        final dept = deptMap[instructor.departmentId];
        views.add(AdminInstructorView(
          instructor: instructor,
          user: user,
          departmentNameTr: dept?.name.tr,
          departmentNameEn: dept?.name.en,
        ));
      }
    } on Exception catch (_) {}
  }

  return views;
});

// ---------------------------------------------------------------------------
// Filtered providers
// ---------------------------------------------------------------------------

final Provider<AsyncValue<List<AdminAppointmentView>>>
    filteredAdminAppointmentsProvider =
    Provider.autoDispose<AsyncValue<List<AdminAppointmentView>>>((ref) {
  final data = ref.watch(adminAppointmentsProvider);
  final statusFilter = ref.watch(adminAppointmentStatusFilterProvider);
  final dateRange = ref.watch(adminAppointmentDateRangeProvider);

  return data.whenData((list) {
    var filtered = list;
    if (statusFilter != null) {
      filtered = filtered
          .where((a) => a.appointment.status == statusFilter)
          .toList();
    }
    if (dateRange != null) {
      filtered = filtered.where((a) {
        try {
          final parts = a.appointment.slotDate.split('.');
          final date = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
          return !date.isBefore(dateRange.start) &&
              !date.isAfter(dateRange.end);
        } on Exception catch (_) {
          return true;
        }
      }).toList();
    }
    return filtered;
  });
});

final Provider<AsyncValue<List<AdminStudentView>>>
    filteredAdminStudentsProvider =
    Provider.autoDispose<AsyncValue<List<AdminStudentView>>>((ref) {
  final data = ref.watch(adminStudentsProvider);
  final query = ref.watch(adminStudentSearchProvider).toLowerCase();

  return data.whenData((list) {
    if (query.isEmpty) return list;
    return list.where((s) {
      final fullName = s.user.fullName.toLowerCase();
      final studentNumber = s.student.studentNumber.toLowerCase();
      final deptTr = (s.departmentNameTr ?? '').toLowerCase();
      final deptEn = (s.departmentNameEn ?? '').toLowerCase();
      return fullName.contains(query) ||
          studentNumber.contains(query) ||
          deptTr.contains(query) ||
          deptEn.contains(query);
    }).toList();
  });
});

final Provider<AsyncValue<List<AdminInstructorView>>>
    filteredAdminInstructorsProvider =
    Provider.autoDispose<AsyncValue<List<AdminInstructorView>>>((ref) {
  final data = ref.watch(adminInstructorsProvider);
  final query = ref.watch(adminInstructorSearchProvider).toLowerCase();

  return data.whenData((list) {
    if (query.isEmpty) return list;
    return list.where((inst) {
      final fullName = inst.user.fullName.toLowerCase();
      final deptTr = (inst.departmentNameTr ?? '').toLowerCase();
      final deptEn = (inst.departmentNameEn ?? '').toLowerCase();
      return fullName.contains(query) ||
          deptTr.contains(query) ||
          deptEn.contains(query);
    }).toList();
  });
});
