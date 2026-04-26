import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/config/feature_flags.dart';
import '../../core/services/fcm_direct_service.dart';
import '../datasources/notification_datasource.dart';
import '../datasources/user_datasource.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';

class NotificationRepository {
  NotificationRepository(this._datasource, this._users);

  final NotificationDatasource _datasource;
  final UserDatasource _users;

  Stream<List<NotificationModel>> watchUserNotifications(String userId) =>
      _datasource.watchUserNotifications(userId);

  /// Writes the notification to Firestore.
  ///
  /// When Cloud Functions are enabled (Blaze) the `onNotificationCreated`
  /// trigger handles push delivery automatically.
  ///
  /// When Cloud Functions are disabled (Spark) we call [FcmDirectService]
  /// directly from Flutter after the Firestore write.
  Future<void> createNotification(NotificationModel notification) async {
    await _datasource.createNotification(notification);
    if (!FeatureFlags.cloudFunctionsEnabled) {
      unawaited(_sendDirectPush(notification));
    }
  }

  Future<void> _sendDirectPush(NotificationModel notification) async {
    try {
      if (!await FcmDirectService.isConfigured) return;

      final user = await _users.getUser(notification.userId);
      if (user == null || user.fcmTokens.isEmpty) return;

      final isTr = user.language == AppLanguage.tr;
      final title = isTr ? notification.title.tr : notification.title.en;
      final body = isTr ? notification.body.tr : notification.body.en;

      await FcmDirectService.sendToUser(
        fcmTokens: user.fcmTokens,
        title: title,
        body: body,
        appointmentId: notification.appointmentId,
        role: user.role.name,
      );
    } on Object catch (e, s) {
      debugPrint('NotificationRepository._sendDirectPush error: $e\n$s');
    }
  }

  Future<void> markAsRead(String id) => _datasource.markAsRead(id);

  Future<void> markAllAsRead(String userId) =>
      _datasource.markAllAsRead(userId);

  Future<void> deleteNotification(String id) =>
      _datasource.deleteNotification(id);

  Future<int> getUnreadCount(String userId) =>
      _datasource.getUnreadCount(userId);
}
