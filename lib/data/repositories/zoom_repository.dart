import '../datasources/zoom_datasource.dart';

class ZoomRepository {
  ZoomRepository(this._datasource);

  final ZoomDatasource _datasource;

  Future<({String meetingId, String joinUrl})> createMeeting({
    required String accountId,
    required String clientId,
    required String clientSecret,
    required String topic,
    required DateTime startTime,
  }) async {
    final token = await _datasource.getAccessToken(
      accountId: accountId,
      clientId: clientId,
      clientSecret: clientSecret,
    );
    final data = await _datasource.createMeeting(
      accessToken: token,
      topic: topic,
      startTime: startTime,
    );
    return (
      meetingId: data['id'].toString(),
      joinUrl: data['join_url'] as String,
    );
  }

  Future<void> deleteMeeting({
    required String accountId,
    required String clientId,
    required String clientSecret,
    required String meetingId,
  }) async {
    final token = await _datasource.getAccessToken(
      accountId: accountId,
      clientId: clientId,
      clientSecret: clientSecret,
    );
    await _datasource.deleteMeeting(
      accessToken: token,
      meetingId: meetingId,
    );
  }
}
