import 'dart:convert';
import 'package:dio/dio.dart';

class ZoomDatasource {
  ZoomDatasource(this._dio);

  final Dio _dio;

  static const String _baseUrl = 'https://api.zoom.us/v2';

  /// Creates a Zoom meeting. Returns meeting data including join_url and id.
  Future<Map<String, dynamic>> createMeeting({
    required String accessToken,
    required String topic,
    required DateTime startTime,
    int durationMinutes = 30,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/users/me/meetings',
      data: {
        'topic': topic,
        'type': 2,
        'start_time': startTime.toUtc().toIso8601String(),
        'duration': durationMinutes,
        'settings': {
          'host_video': true,
          'participant_video': true,
          'join_before_host': true,
          'waiting_room': false,
        },
      },
      options: Options(
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
      ),
    );
    return response.data!;
  }

  /// Deletes a Zoom meeting by meeting ID.
  Future<void> deleteMeeting({
    required String accessToken,
    required String meetingId,
  }) async {
    await _dio.delete<void>(
      '$_baseUrl/meetings/$meetingId',
      options: Options(
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    );
  }

  /// Gets a Server-to-Server OAuth access token.
  Future<String> getAccessToken({
    required String accountId,
    required String clientId,
    required String clientSecret,
  }) async {
    final credentials = base64Encode(utf8.encode('$clientId:$clientSecret'));
    final response = await _dio.post<Map<String, dynamic>>(
      'https://zoom.us/oauth/token',
      queryParameters: {
        'grant_type': 'account_credentials',
        'account_id': accountId,
      },
      options: Options(
        headers: {
          'Authorization': 'Basic $credentials',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      ),
    );
    final data = response.data!;
    return data['access_token'] as String;
  }
}
