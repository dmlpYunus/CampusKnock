import 'package:flutter_test/flutter_test.dart';

import 'package:campusknock/data/datasources/zoom_datasource.dart';
import 'package:campusknock/data/repositories/zoom_repository.dart';

class _FakeZoomDatasource implements ZoomDatasource {
  String tokenToReturn = 'access-tok';
  Map<String, dynamic> meetingToReturn = const {
    'id': 12345,
    'join_url': 'https://zoom.us/j/12345',
  };

  String? capturedAccountId;
  String? capturedClientId;
  String? capturedClientSecret;
  String? capturedAccessToken;
  String? capturedTopic;
  DateTime? capturedStartTime;
  String? capturedDeleteMeetingId;
  String? capturedDeleteAccessToken;

  Exception? createMeetingError;
  Exception? deleteMeetingError;
  Exception? getAccessTokenError;

  @override
  Future<String> getAccessToken({
    required String accountId,
    required String clientId,
    required String clientSecret,
  }) async {
    capturedAccountId = accountId;
    capturedClientId = clientId;
    capturedClientSecret = clientSecret;
    if (getAccessTokenError != null) throw getAccessTokenError!;
    return tokenToReturn;
  }

  @override
  Future<Map<String, dynamic>> createMeeting({
    required String accessToken,
    required String topic,
    required DateTime startTime,
    int durationMinutes = 30,
  }) async {
    capturedAccessToken = accessToken;
    capturedTopic = topic;
    capturedStartTime = startTime;
    if (createMeetingError != null) throw createMeetingError!;
    return meetingToReturn;
  }

  @override
  Future<void> deleteMeeting({
    required String accessToken,
    required String meetingId,
  }) async {
    capturedDeleteAccessToken = accessToken;
    capturedDeleteMeetingId = meetingId;
    if (deleteMeetingError != null) throw deleteMeetingError!;
  }
}

void main() {
  late _FakeZoomDatasource fake;
  late ZoomRepository repository;

  setUp(() {
    fake = _FakeZoomDatasource();
    repository = ZoomRepository(fake);
  });

  group('createMeeting', () {
    test('exchanges credentials for token, then creates meeting and returns '
        'meetingId + joinUrl', () async {
      final start = DateTime.utc(2026, 6, 15, 10, 30);

      final result = await repository.createMeeting(
        accountId: 'acc',
        clientId: 'cid',
        clientSecret: 'secret',
        topic: 'Office hours',
        startTime: start,
      );

      expect(fake.capturedAccountId, 'acc');
      expect(fake.capturedClientId, 'cid');
      expect(fake.capturedClientSecret, 'secret');
      expect(fake.capturedAccessToken, 'access-tok');
      expect(fake.capturedTopic, 'Office hours');
      expect(fake.capturedStartTime, start);

      expect(result.meetingId, '12345');
      expect(result.joinUrl, 'https://zoom.us/j/12345');
    });

    test('coerces non-string meeting id to string', () async {
      fake.meetingToReturn = {'id': 999000111, 'join_url': 'https://x'};

      final result = await repository.createMeeting(
        accountId: 'a',
        clientId: 'c',
        clientSecret: 's',
        topic: 't',
        startTime: DateTime.utc(2026, 1, 1),
      );

      expect(result.meetingId, '999000111');
    });

    test('propagates token-fetch failure without calling createMeeting',
        () async {
      fake.getAccessTokenError = Exception('zoom auth failed');

      await expectLater(
        repository.createMeeting(
          accountId: 'a',
          clientId: 'c',
          clientSecret: 's',
          topic: 't',
          startTime: DateTime.utc(2026, 1, 1),
        ),
        throwsA(isA<Exception>()),
      );
      expect(fake.capturedAccessToken, isNull);
    });
  });

  group('deleteMeeting', () {
    test('fetches token then deletes meeting', () async {
      await repository.deleteMeeting(
        accountId: 'acc',
        clientId: 'cid',
        clientSecret: 'secret',
        meetingId: '12345',
      );

      expect(fake.capturedAccountId, 'acc');
      expect(fake.capturedDeleteAccessToken, 'access-tok');
      expect(fake.capturedDeleteMeetingId, '12345');
    });
  });
}
