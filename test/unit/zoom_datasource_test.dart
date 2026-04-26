import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campusknock/data/datasources/zoom_datasource.dart';

class _MockDio extends Mock implements Dio {}

class _FakeOptions extends Fake implements Options {}

Response<Map<String, dynamic>> _jsonResponse(
  Map<String, dynamic> data, {
  String path = 'https://example.com',
  int statusCode = 200,
}) =>
    Response<Map<String, dynamic>>(
      data: data,
      statusCode: statusCode,
      requestOptions: RequestOptions(path: path),
    );

Response<void> _voidResponse({
  String path = 'https://example.com',
  int statusCode = 204,
}) =>
    Response<void>(
      statusCode: statusCode,
      requestOptions: RequestOptions(path: path),
    );

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeOptions());
    registerFallbackValue(<String, dynamic>{});
  });

  late _MockDio dio;
  late ZoomDatasource datasource;

  setUp(() {
    dio = _MockDio();
    datasource = ZoomDatasource(dio);
  });

  group('getAccessToken', () {
    test('posts to OAuth endpoint with Basic auth and returns access_token',
        () async {
      when(
        () => dio.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => _jsonResponse({'access_token': 'tok-123'}),
      );

      final token = await datasource.getAccessToken(
        accountId: 'acc',
        clientId: 'cid',
        clientSecret: 'secret',
      );

      expect(token, 'tok-123');

      final captured = verify(
        () => dio.post<Map<String, dynamic>>(
          captureAny(),
          data: any(named: 'data'),
          queryParameters: captureAny(named: 'queryParameters'),
          options: captureAny(named: 'options'),
        ),
      ).captured;

      expect(captured[0], 'https://zoom.us/oauth/token');
      expect(captured[1], {
        'grant_type': 'account_credentials',
        'account_id': 'acc',
      });
      final options = captured[2] as Options;
      // 'cid:secret' base64-encoded.
      expect(options.headers!['Authorization'], 'Basic Y2lkOnNlY3JldA==');
      expect(
        options.headers!['Content-Type'],
        'application/x-www-form-urlencoded',
      );
    });
  });

  group('createMeeting', () {
    test('posts to /users/me/meetings with bearer auth and ISO start_time',
        () async {
      when(
        () => dio.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => _jsonResponse({
          'id': 12345,
          'join_url': 'https://zoom.us/j/12345',
        }),
      );

      final start = DateTime.utc(2026, 6, 15, 10, 30);
      final result = await datasource.createMeeting(
        accessToken: 'tok-abc',
        topic: 'Office hours',
        startTime: start,
      );

      expect(result['id'], 12345);
      expect(result['join_url'], 'https://zoom.us/j/12345');

      final captured = verify(
        () => dio.post<Map<String, dynamic>>(
          captureAny(),
          data: captureAny(named: 'data'),
          options: captureAny(named: 'options'),
        ),
      ).captured;

      expect(captured[0], 'https://api.zoom.us/v2/users/me/meetings');
      final body = captured[1] as Map<String, dynamic>;
      expect(body['topic'], 'Office hours');
      expect(body['type'], 2);
      expect(body['duration'], 30);
      expect(body['start_time'], start.toIso8601String());
      expect(body['settings'], {
        'host_video': true,
        'participant_video': true,
        'join_before_host': true,
        'waiting_room': false,
      });
      final options = captured[2] as Options;
      expect(options.headers!['Authorization'], 'Bearer tok-abc');
    });

    test('respects custom durationMinutes', () async {
      when(
        () => dio.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => _jsonResponse({'id': 1, 'join_url': 'x'}));

      await datasource.createMeeting(
        accessToken: 't',
        topic: 'x',
        startTime: DateTime.utc(2026, 1, 1),
        durationMinutes: 60,
      );

      final captured = verify(
        () => dio.post<Map<String, dynamic>>(
          any(),
          data: captureAny(named: 'data'),
          options: any(named: 'options'),
        ),
      ).captured;
      expect((captured.first as Map<String, dynamic>)['duration'], 60);
    });
  });

  group('deleteMeeting', () {
    test('issues DELETE with bearer auth to /meetings/{id}', () async {
      when(
        () => dio.delete<void>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => _voidResponse());

      await datasource.deleteMeeting(
        accessToken: 'tok-abc',
        meetingId: '99',
      );

      final captured = verify(
        () => dio.delete<void>(
          captureAny(),
          options: captureAny(named: 'options'),
        ),
      ).captured;

      expect(captured[0], 'https://api.zoom.us/v2/meetings/99');
      final options = captured[1] as Options;
      expect(options.headers!['Authorization'], 'Bearer tok-abc');
    });
  });
}
