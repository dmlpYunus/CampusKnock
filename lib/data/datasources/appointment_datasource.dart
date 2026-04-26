import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment_model.dart';
import '../../core/constants/app_constants.dart';

class AppointmentDatasource {
  AppointmentDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.appointmentsCollection);

  Future<AppointmentModel> createAppointment(AppointmentModel appointment) async {
    final ref = await _col.add(appointment.toFirestore());
    return appointment.copyWith(id: ref.id);
  }

  Future<AppointmentModel?> getAppointment(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return AppointmentModel.fromFirestore(doc);
  }

  Stream<AppointmentModel?> watchAppointment(String id) =>
      _col.doc(id).snapshots().map(
            (doc) => doc.exists ? AppointmentModel.fromFirestore(doc) : null,
          );

  Stream<List<AppointmentModel>> watchStudentAppointments(String studentId) =>
      _col
          .where('studentId', isEqualTo: studentId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) =>
              snap.docs.map(AppointmentModel.fromFirestore).toList());

  Stream<List<AppointmentModel>> watchInstructorAppointments(
    String instructorId,
  ) =>
      _col
          .where('instructorId', isEqualTo: instructorId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) =>
              snap.docs.map(AppointmentModel.fromFirestore).toList());

  Future<List<AppointmentModel>> getStudentAppointments(
    String studentId,
  ) async {
    final snap = await _col
        .where('studentId', isEqualTo: studentId)
        .get();
    return snap.docs.map(AppointmentModel.fromFirestore).toList();
  }

  Future<List<AppointmentModel>> getInstructorActiveAppointments(
    String instructorId,
    String studentId,
  ) async {
    final snap = await _col
        .where('instructorId', isEqualTo: instructorId)
        .where('studentId', isEqualTo: studentId)
        .where('status', whereIn: ['pending', 'approved'])
        .get();
    final all = snap.docs.map(AppointmentModel.fromFirestore).toList();
    // Exclude past appointments (completed/missed) — only count truly active ones.
    return all.where((a) => !a.isPast).toList();
  }

  Future<List<AppointmentModel>> getSlotAppointments(
    String instructorId,
    String slotDate,
    String startTime,
  ) async {
    final snap = await _col
        .where('instructorId', isEqualTo: instructorId)
        .where('slotDate', isEqualTo: slotDate)
        .where('startTime', isEqualTo: startTime)
        .where('status', whereIn: ['pending', 'approved'])
        .get();
    return snap.docs.map(AppointmentModel.fromFirestore).toList();
  }

  Future<List<AppointmentModel>> getApprovedAppointmentsForDate(
    String instructorId,
    String slotDate,
  ) async {
    final snap = await _col
        .where('instructorId', isEqualTo: instructorId)
        .where('slotDate', isEqualTo: slotDate)
        .where('status', isEqualTo: 'approved')
        .get();
    return snap.docs.map(AppointmentModel.fromFirestore).toList();
  }

  Future<void> updateStatus(
    String id,
    AppointmentStatus status, {
    Map<String, dynamic>? extra,
  }) {
    final data = <String, dynamic>{
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
      ...?extra,
    };
    return _col.doc(id).update(data);
  }

  Future<void> updateAppointment(String id, Map<String, dynamic> data) =>
      _col.doc(id).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> deleteAppointment(String id) => _col.doc(id).delete();

  /// Admin: all appointments with optional filters
  Future<List<AppointmentModel>> getAllAppointments({
    String? status,
    String? instructorId,
    String? studentId,
  }) async {
    Query<Map<String, dynamic>> query = _col;
    if (status != null) query = query.where('status', isEqualTo: status);
    if (instructorId != null) {
      query = query.where('instructorId', isEqualTo: instructorId);
    }
    if (studentId != null) {
      query = query.where('studentId', isEqualTo: studentId);
    }
    final snap = await query.orderBy('createdAt', descending: true).get();
    return snap.docs.map(AppointmentModel.fromFirestore).toList();
  }
}
