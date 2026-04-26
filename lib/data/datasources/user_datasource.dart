import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';

class UserDatasource {
  UserDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.usersCollection);

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _col.doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        // If we don't have permission to read this user (e.g. role is not instructor or doc doesn't exist)
        return null;
      }
      rethrow;
    }
  }

  Stream<UserModel?> watchUser(String uid) => _col.doc(uid).snapshots().map(
        (doc) => doc.exists ? UserModel.fromFirestore(doc) : null,
      );

  Future<void> createUser(UserModel user) =>
      _col.doc(user.uid).set(user.toFirestore());

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _col.doc(uid).update(data);

  Future<void> addFcmToken(String uid, String token) => _col.doc(uid).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
      });

  Future<void> removeFcmToken(String uid, String token) =>
      _col.doc(uid).update({
        'fcmTokens': FieldValue.arrayRemove([token]),
      });

  /// Removes [token] from every user document except [currentUid].
  /// Handles the case where the same device token was left behind in a
  /// previous user's document after an unclean logout (e.g. app kill).
  Future<void> removeFcmTokenFromOtherUsers(
      String currentUid, String token) async {
    final snap = await _col
        .where('fcmTokens', arrayContains: token)
        .get();
    final others = snap.docs.where((d) => d.id != currentUid);
    if (others.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in others) {
      batch.update(doc.reference, {
        'fcmTokens': FieldValue.arrayRemove([token]),
      });
    }
    await batch.commit();
  }
}
