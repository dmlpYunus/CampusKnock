import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'appointment_model.freezed.dart';
part 'appointment_model.g.dart';

enum AppointmentStatus { pending, approved, rejected, cancelled, expired }

enum CancelledBy { student, instructor, admin }

@freezed
abstract class AppointmentModel with _$AppointmentModel {
  const factory AppointmentModel({
    required String id,
    required String studentId,
    required String instructorId,
    required String departmentId,
    required String slotDate, // DD.MM.YYYY
    required String startTime, // HH:mm
    required String endTime, // HH:mm
    required AppointmentStatus status,
    String? topic,
    String? originalTopic,
    String? zoomLink,
    String? zoomMeetingId,
    String? rejectionReasonId,
    String? rejectionNote,
    CancelledBy? cancelledBy,
    String? cancellationReasonId,
    String? cancellationNote,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
    @TimestampConverter() DateTime? responseDeadline,
    @TimestampConverter() DateTime? approvedAt,
    @TimestampConverter() DateTime? rejectedAt,
  }) = _AppointmentModel;

  factory AppointmentModel.fromJson(Map<String, dynamic> json) =>
      _$AppointmentModelFromJson(json);

  factory AppointmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return AppointmentModel.fromJson({...data, 'id': doc.id});
  }

  const AppointmentModel._();

  bool get isPast {
    try {
      final parts = slotDate.split('.');
      if (parts.length != 3) return false;
      final timeParts = startTime.split(':');
      if (timeParts.length != 2) return false;
      final dt = DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );
      return dt.isBefore(DateTime.now());
    } on Exception catch (_) {
      return false;
    }
  }

  bool get isCompleted => status == AppointmentStatus.approved && isPast;
  // expired = set by cloud function when response deadline passed without action.
  // Also covers the brief window before the cloud function runs (pending && isPast).
  bool get isMissed =>
      status == AppointmentStatus.expired ||
      (status == AppointmentStatus.pending && isPast);
  bool get isHistory =>
      isPast ||
      status == AppointmentStatus.cancelled ||
      status == AppointmentStatus.rejected ||
      status == AppointmentStatus.expired;
  bool get isActive =>
      (status == AppointmentStatus.pending ||
          status == AppointmentStatus.approved) &&
      !isPast;

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
