import 'dart:async';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:go_router/go_router.dart';

import 'package:campusknock/core/services/fcm_service.dart';
import 'package:campusknock/data/repositories/user_repository.dart';

class MockFirebaseMessaging extends Mock implements FirebaseMessaging {}
class MockUserRepository extends Mock implements UserRepository {}
class MockGoRouter extends Mock implements GoRouter {}

class MockNotificationSettings extends Mock implements NotificationSettings {}

void main() {
  late MockFirebaseMessaging mockMessaging;
  late MockUserRepository mockUserRepo;
  late MockGoRouter mockRouter;
  late MockNotificationSettings mockSettings;

  setUpAll(() {
    // FcmService reads FeatureFlags.cloudFunctionsEnabled. Set it to true so
    // the cross-user token-cleanup branch (handled server-side on Blaze) is
    // skipped and the test stays focused on the token-write path.
    dotenv.loadFromString(
      mergeWith: const {'ENABLE_CLOUD_FUNCTIONS': 'true'},
      isOptional: true,
    );
  });

  setUp(() {
    mockMessaging = MockFirebaseMessaging();
    mockUserRepo = MockUserRepository();
    mockRouter = MockGoRouter();
    mockSettings = MockNotificationSettings();

    when(() => mockSettings.authorizationStatus).thenReturn(AuthorizationStatus.authorized);

    // Mock Permissions
    when(() => mockMessaging.requestPermission(
      alert: any(named: 'alert'),
      badge: any(named: 'badge'),
      sound: any(named: 'sound'),
      announcement: any(named: 'announcement'),
      carPlay: any(named: 'carPlay'),
      criticalAlert: any(named: 'criticalAlert'),
      provisional: any(named: 'provisional'),
    )).thenAnswer((_) async => mockSettings);

    // Mock token retrieval
    when(() => mockMessaging.getToken(vapidKey: any(named: 'vapidKey')))
        .thenAnswer((_) async => 'fake-token-123');

    // Streams and specific platform behaviour mocks
    when(() => mockMessaging.onTokenRefresh).thenAnswer((_) => const Stream.empty());
    when(() => mockMessaging.getInitialMessage()).thenAnswer((_) async => null);

    // Repos
    when(() => mockUserRepo.addFcmToken(any(), any())).thenAnswer((_) async {});
    when(() => mockUserRepo.removeFcmToken(any(), any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    // Reset singleton state manually before the next test via dispose
    await FcmService.dispose();
  });

  group('FcmService Token Lifecycle', () {
    test('Initialize retrieves token and stores to UserRepository', () async {
      await FcmService.initialize(
        uid: 'user-xyz',
        userRepository: mockUserRepo,
        router: mockRouter,
        messagingOverride: mockMessaging,
      );

      expect(FcmService.isInitialized, isTrue);
      
      // Verification
      verify(() => mockMessaging.requestPermission(alert: true, badge: true, sound: true)).called(1);
      verify(() => mockMessaging.getToken()).called(1);
      verify(() => mockUserRepo.addFcmToken('user-xyz', 'fake-token-123')).called(1);
    });

    test('onTokenRefresh updates token in UserRepository', () async {
      final tokenStreamController = StreamController<String>.broadcast();
      when(() => mockMessaging.onTokenRefresh).thenAnswer((_) => tokenStreamController.stream);

      await FcmService.initialize(
        uid: 'user-xyz',
        userRepository: mockUserRepo,
        router: mockRouter,
        messagingOverride: mockMessaging,
      );

      // Verify initial hit from `getToken`
      verify(() => mockUserRepo.addFcmToken('user-xyz', 'fake-token-123')).called(1);

      // Emit a brand new token from Firebase background renewal service
      tokenStreamController.add('refreshed-token-456');
      
      // Let Dart process Stream events asynchronously
      await Future<void>.delayed(Duration.zero);

      // Verify that repo gets hit by the new token
      verify(() => mockUserRepo.addFcmToken('user-xyz', 'refreshed-token-456')).called(1);

      await tokenStreamController.close();
    });

    test('dispose deletes current token from UserRepository', () async {
      await FcmService.initialize(
        uid: 'user-xyz',
        userRepository: mockUserRepo,
        router: mockRouter,
        messagingOverride: mockMessaging,
      );

      expect(FcmService.isInitialized, isTrue);
      
      // Act
      await FcmService.dispose();

      expect(FcmService.isInitialized, isFalse);
      // FcmService must communicate with Firestore via user Repo to sever token binding upon dispose (logout)
      verify(() => mockUserRepo.removeFcmToken('user-xyz', 'fake-token-123')).called(1);
    });
  });
}
