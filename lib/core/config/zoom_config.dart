import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads Zoom Server-to-Server OAuth credentials from the .env file.
/// Returns null for any field that is missing or empty.
class ZoomConfig {
  static String? get accountId => _value('ZOOM_ACCOUNT_ID');
  static String? get clientId => _value('ZOOM_CLIENT_ID');
  static String? get clientSecret => _value('ZOOM_CLIENT_SECRET');

  /// True only when all three credentials are present and non-empty.
  static bool get isConfigured =>
      accountId != null && clientId != null && clientSecret != null;

  static String? _value(String key) {
    final val = dotenv.env[key];
    if (val == null || val.trim().isEmpty) return null;
    return val.trim();
  }
}
