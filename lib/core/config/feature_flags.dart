import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Runtime feature flags read from the .env file.
///
/// Set ENABLE_CLOUD_FUNCTIONS=true in your .env when you have a Firebase
/// Blaze plan and have deployed the Cloud Functions in the /functions directory.
/// Leave it false (default) for the Spark plan — scheduled features like
/// deadline auto-rejection and Zoom meeting cleanup will be skipped.
class FeatureFlags {
  static bool get cloudFunctionsEnabled =>
      dotenv.env['ENABLE_CLOUD_FUNCTIONS']?.toLowerCase() == 'true';
}
