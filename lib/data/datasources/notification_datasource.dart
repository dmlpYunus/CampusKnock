import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';
import '../../core/constants/app_constants.dart';

class NotificationDatasource {
  NotificationDatasource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.notificationsCollection);

  Stream<List<NotificationModel>> watchUserNotifications(String userId) =>
      _col
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) =>
              snap.docs.map(NotificationModel.fromFirestore).toList());

  Future<void> createNotification(NotificationModel notification) =>
      _col.add(notification.toFirestore());

  Future<void> markAsRead(String id) =>
      _col.doc(id).update({'read': true});

  Future<void> markAllAsRead(String userId) async {
    final snap =
        await _col.where('userId', isEqualTo: userId).where('read', isEqualTo: false).get();
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  Future<void> deleteNotification(String id) => _col.doc(id).delete();

  Future<int> getUnreadCount(String userId) async {
    final snap = await _col
        .where('userId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .count()
        .get();
    return snap.count ?? 0;
  }
}
