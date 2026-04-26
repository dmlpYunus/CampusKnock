import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'instructor_model.freezed.dart';
part 'instructor_model.g.dart';

@freezed
abstract class WeeklySlot with _$WeeklySlot {
  const factory WeeklySlot({
    required int dayOfWeek, // 1=Mon, 7=Sun
    required String startTime, // HH:mm
    required String endTime, // HH:mm
  }) = _WeeklySlot;

  factory WeeklySlot.fromJson(Map<String, dynamic> json) =>
      _$WeeklySlotFromJson(json);
}

@freezed
abstract class BlockedSlot with _$BlockedSlot {
  const factory BlockedSlot({
    // Optional display name (e.g. "Kurban Bayramı")
    @JsonKey(includeIfNull: false) String? name,
    // Start date "dd.MM.yyyy". Null for weekly recurring.
    @JsonKey(includeIfNull: false) String? date,
    // End date for date-range blocks. When set, covers date..endDate inclusive.
    @JsonKey(includeIfNull: false) String? endDate,
    // Weekly recurring days: 1=Mon, 7=Sun. Empty for date-specific.
    @Default([]) List<int> daysOfWeek,
    // Null = entire day blocked. Non-null = partial time range (HH:mm).
    @JsonKey(includeIfNull: false) String? startTime,
    @JsonKey(includeIfNull: false) String? endTime,
  }) = _BlockedSlot;

  factory BlockedSlot.fromJson(Map<String, dynamic> json) =>
      _$BlockedSlotFromJson(json);
}

@freezed
abstract class WorkingHours with _$WorkingHours {
  const factory WorkingHours({
    @Default('09:00') String start,
    @Default('17:00') String end,
  }) = _WorkingHours;

  factory WorkingHours.fromJson(Map<String, dynamic> json) =>
      _$WorkingHoursFromJson(json);
}

@freezed
abstract class InstructorModel with _$InstructorModel {
  const factory InstructorModel({
    required String uid,
    required String title,
    String? departmentId,
    @Default([]) List<WeeklySlot> weeklySlots,
    @Default([]) List<String> blockedDates,
    @Default([]) List<BlockedSlot> blockedSlots,
    @Default(WorkingHours()) WorkingHours workingHours,
  }) = _InstructorModel;

  factory InstructorModel.fromJson(Map<String, dynamic> json) =>
      _$InstructorModelFromJson(json);

  factory InstructorModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return InstructorModel.fromJson({...data, 'uid': doc.id});
  }

  const InstructorModel._();

  Map<String, dynamic> toFirestore() => {
        'title': title,
        'departmentId': departmentId,
        'weeklySlots': weeklySlots.map((s) => s.toJson()).toList(),
        'blockedDates': blockedDates,
        'blockedSlots': blockedSlots.map((s) => s.toJson()).toList(),
        'workingHours': workingHours.toJson(),
      };
}
