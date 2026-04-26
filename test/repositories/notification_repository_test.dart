import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/datasources/notification_datasource.dart';
import 'package:campusknock/data/datasources/user_datasource.dart';
import 'package:campusknock/data/models/department_model.dart';
import 'package:campusknock/data/models/notification_model.dart';
import 'package:campusknock/data/models/user_model.dart';
import 'package:campusknock/data/repositories/notification_repository.dart';

class _FakeNotificationDatasource implements NotificationDatasource {
  final List<NotificationModel> created = [];
  final List<String> markedRead = [];
  final List<String> markedAllReadFor = [];
  final List<String> deleted = [];
  int unreadCountToReturn = 0;
  Stream<List<NotificationModel>>? watchStream;

  @override
  Future<void> createNotification(NotificationModel notification) async {
    created.add(notification);
  }

  @override
  Future<void> markAsRead(String id) async {
    markedRead.add(id);
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    markedAllReadFor.add(userId);
  }

  @override
  Future<void> deleteNotification(String id) async {
    deleted.add(id);
  }

  @override
  Future<int> getUnreadCount(String userId) async => unreadCountToReturn;

  @override
  Stream<List<NotificationModel>> watchUserNotifications(String userId) =>
      watchStream ?? const Stream.empty();
}

class _FakeUserDatasource implements UserDatasource {
  final Map<String, UserModel> users = {};

  @override
  Future<UserModel?> getUser(String uid) async => users[uid];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

NotificationModel _notification({String userId = 'u1'}) => NotificationModel(
      id: 'n1',
      userId: userId,
      type: 'appointment.created',
      title: const LocalizedString(tr: 'Başlık', en: 'Title'),
      body: const LocalizedString(tr: 'İçerik', en: 'Body'),
      appointmentId: 'a1',
    );

void main() {
  late _FakeNotificationDatasource fakeNotifs;
  late _FakeUserDatasource fakeUsers;
  late NotificationRepository repository;

  setUpAll(() {
    // Initialize dotenv with no values — FeatureFlags.cloudFunctionsEnabled
    // resolves to false, exercising the Spark code path.
    dotenv.loadFromString(isOptional: true);
  });

  setUp(() {
    fakeNotifs = _FakeNotificationDatasource();
    fakeUsers = _FakeUserDatasource();
    repository = NotificationRepository(fakeNotifs, fakeUsers);
  });

  group('NotificationRepository.createNotification', () {
    test('writes notification to the datasource', () async {
      await repository.createNotification(_notification());
      expect(fakeNotifs.created, hasLength(1));
      expect(fakeNotifs.created.first.id, 'n1');
    });

    test('does not throw when Spark direct-push path runs without a service '
        'account configured', () async {
      // FcmDirectService.isConfigured returns false in the test environment
      // (no asset bundle), so _sendDirectPush exits gracefully.
      fakeUsers.users['u1'] = UserModel(
        uid: 'u1',
        firstName: 'A',
        lastName: 'B',
        email: 'a@b.c',
        role: UserRole.student,
        fcmTokens: const ['tok1'],
        createdAt: DateTime(2026, 1, 1),
      );

      await expectLater(
        repository.createNotification(_notification()),
        completes,
      );
      // Yield a microtask so the unawaited push attempt runs and fails silently.
      await Future<void>.delayed(Duration.zero);
    });
  });

  group('NotificationRepository pass-through methods', () {
    test('markAsRead forwards id', () async {
      await repository.markAsRead('n1');
      expect(fakeNotifs.markedRead, ['n1']);
    });

    test('markAllAsRead forwards userId', () async {
      await repository.markAllAsRead('u1');
      expect(fakeNotifs.markedAllReadFor, ['u1']);
    });

    test('deleteNotification forwards id', () async {
      await repository.deleteNotification('n1');
      expect(fakeNotifs.deleted, ['n1']);
    });

    test('getUnreadCount returns datasource value', () async {
      fakeNotifs.unreadCountToReturn = 7;
      expect(await repository.getUnreadCount('u1'), 7);
    });

    test('watchUserNotifications forwards stream', () async {
      final notif = _notification();
      fakeNotifs.watchStream = Stream.value([notif]);

      final list = await repository.watchUserNotifications('u1').first;
      expect(list, [notif]);
    });
  });
}
