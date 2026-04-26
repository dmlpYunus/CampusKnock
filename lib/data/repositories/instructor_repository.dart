import '../datasources/instructor_datasource.dart';
import '../datasources/user_datasource.dart';
import '../models/instructor_model.dart';
import '../models/user_model.dart';

class InstructorRepository {
  InstructorRepository({
    required InstructorDatasource instructorDatasource,
    required UserDatasource userDatasource,
  })  : _instructors = instructorDatasource,
        _users = userDatasource;

  final InstructorDatasource _instructors;
  final UserDatasource _users;

  Future<InstructorModel?> getInstructor(String uid) =>
      _instructors.getInstructor(uid);

  Stream<InstructorModel?> watchInstructor(String uid) =>
      _instructors.watchInstructor(uid);

  Future<List<InstructorModel>> getAllInstructors() =>
      _instructors.getAllInstructors();

  Future<void> updateAvailability(
    String uid, {
    List<WeeklySlot>? weeklySlots,
    WorkingHours? workingHours,
  }) =>
      _instructors.updateInstructor(uid, {
        if (weeklySlots != null)
          'weeklySlots': weeklySlots.map((s) => s.toJson()).toList(),
        if (workingHours != null) 'workingHours': workingHours.toJson(),
      });

  Future<void> addBlockedDate(String uid, String date) =>
      _instructors.addBlockedDate(uid, date);

  Future<void> removeBlockedDate(String uid, String date) =>
      _instructors.removeBlockedDate(uid, date);

  Future<void> addBlockedSlot(String uid, BlockedSlot slot) =>
      _instructors.addBlockedSlot(uid, slot);

  Future<void> removeBlockedSlot(String uid, BlockedSlot slot) =>
      _instructors.removeBlockedSlot(uid, slot);

  Future<void> updateInstructor(String uid, Map<String, dynamic> data) =>
      _instructors.updateInstructor(uid, data);

  /// Admin: delete instructor (instructor doc + user doc)
  Future<void> deleteInstructor(String uid) => Future.wait([
        _instructors.deleteInstructor(uid),
        _users.updateUser(uid, {'isActive': false}),
      ]);

  /// Admin: create instructor (user + instructor doc)
  Future<void> createInstructor({
    required UserModel user,
    required InstructorModel instructor,
  }) =>
      Future.wait([
        _users.createUser(user),
        _instructors.createInstructor(instructor),
      ]);
}
