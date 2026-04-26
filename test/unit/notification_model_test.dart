import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/models/department_model.dart';
import 'package:campusknock/data/models/notification_model.dart';

/// Round-trips through the production serialization path
/// (toFirestore writes the doc body, fromJson rebuilds with id re-attached).
NotificationModel _roundTrip(NotificationModel original) {
  final fire = original.toFirestore();
  return NotificationModel.fromJson({...fire, 'id': original.id});
}

void main() {
  group('NotificationModel', () {
    test('toFirestore + fromJson round-trip preserves all populated fields',
        () {
      // Local time (TimestampConverter rebuilds in local zone after Firestore
      // round-trip; using a local DateTime keeps freezed equality intact).
      final original = NotificationModel(
        id: 'n1',
        userId: 'u1',
        type: 'appointment.created',
        title: const LocalizedString(tr: 'Yeni randevu', en: 'New appointment'),
        body: const LocalizedString(
          tr: 'Onayınızı bekliyor',
          en: 'Waiting for your approval',
        ),
        appointmentId: 'a1',
        read: true,
        createdAt: DateTime(2026, 6, 15, 10),
      );

      expect(_roundTrip(original), original);
    });

    test('read defaults to false and appointmentId is optional', () {
      const original = NotificationModel(
        id: 'n1',
        userId: 'u1',
        type: 'system',
        title: LocalizedString(tr: 'Bilgi', en: 'Info'),
        body: LocalizedString(tr: 'Bir şey oldu', en: 'Something happened'),
      );

      final restored = _roundTrip(original);
      expect(restored.read, isFalse);
      expect(restored.appointmentId, isNull);
      expect(restored.createdAt, isNull);
      expect(restored, original);
    });

    test('toFirestore strips id and writes title/body as nested maps', () {
      const model = NotificationModel(
        id: 'n1',
        userId: 'u1',
        type: 'appointment.created',
        title: LocalizedString(tr: 'Yeni randevu', en: 'New appointment'),
        body: LocalizedString(
          tr: 'Onayınızı bekliyor',
          en: 'Waiting for your approval',
        ),
        appointmentId: 'a1',
      );

      final map = model.toFirestore();

      expect(map.containsKey('id'), isFalse);
      expect(map['userId'], 'u1');
      expect(map['type'], 'appointment.created');
      expect(map['appointmentId'], 'a1');
      expect(map['title'], {'tr': 'Yeni randevu', 'en': 'New appointment'});
      expect(map['body'],
          {'tr': 'Onayınızı bekliyor', 'en': 'Waiting for your approval'});
    });
  });
}
