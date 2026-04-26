import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/instructor_model.dart';
import '../../core/constants/app_constants.dart';

class InstructorDatasource {
  InstructorDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.instructorsCollection);

  Future<InstructorModel?> getInstructor(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return InstructorModel.fromFirestore(doc);
  }

  Stream<InstructorModel?> watchInstructor(String uid) =>
      _col.doc(uid).snapshots().map(
            (doc) => doc.exists ? InstructorModel.fromFirestore(doc) : null,
          );

  Future<void> createInstructor(InstructorModel instructor) =>
      _col.doc(instructor.uid).set(instructor.toFirestore());

  Future<void> updateInstructor(String uid, Map<String, dynamic> data) =>
      _col.doc(uid).update(data);

  Future<List<InstructorModel>> getAllInstructors() async {
    final snap = await _col.get();
    return snap.docs.map(InstructorModel.fromFirestore).toList();
  }

  Future<void> deleteInstructor(String uid) => _col.doc(uid).delete();

  Future<void> addBlockedDate(String uid, String date) =>
      _col.doc(uid).update({
        'blockedDates': FieldValue.arrayUnion([date]),
      });

  Future<void> removeBlockedDate(String uid, String date) =>
      _col.doc(uid).update({
        'blockedDates': FieldValue.arrayRemove([date]),
      });

  Future<void> addBlockedSlot(String uid, BlockedSlot slot) =>
      _col.doc(uid).update({
        'blockedSlots': FieldValue.arrayUnion([_slotJson(slot)]),
      });

  /// arrayRemove requires an exact JSON match which breaks when stored data
  /// was created with an older model (missing fields / different defaults).
  /// Instead: read the current array, remove the matching entry by value
  /// equality, and write the whole array back.
  Future<void> removeBlockedSlot(String uid, BlockedSlot slot) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return;
    final raw =
        doc.data()!['blockedSlots'] as List<dynamic>? ?? [];
    final updated = raw
        .map((e) => BlockedSlot.fromJson(e as Map<String, dynamic>))
        .where((s) => s != slot)
        .map(_slotJson)
        .toList();
    await _col.doc(uid).update({'blockedSlots': updated});
  }

  /// Serializes a [BlockedSlot] to Firestore-compatible JSON.
  /// Excludes `daysOfWeek` when empty so that old and new documents
  /// share the same representation for non-weekly slots.
  Map<String, dynamic> _slotJson(BlockedSlot slot) {
    final json = Map<String, dynamic>.from(slot.toJson());
    if ((json['daysOfWeek'] as List?)?.isEmpty ?? true) {
      json.remove('daysOfWeek');
    }
    return json;
  }
}
