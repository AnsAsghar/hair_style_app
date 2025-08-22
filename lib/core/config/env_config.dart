import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static Future<void> init() async {
    await dotenv.load(fileName: '.env');
  }

  static String get openAiApiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  static String get openAiBaseUrl =>
      dotenv.env['OPENAI_BASE_URL'] ?? 'https://api.openai.com/v1';
  static String get apiBaseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'https://api.example.com';
  static String get appEnv => dotenv.env['APP_ENV'] ?? 'development';
  static bool get debugMode =>
      dotenv.env['DEBUG_MODE']?.toLowerCase() == 'true';

  // Organization verification for gpt-image-1 access
  static bool get orgVerified =>
      dotenv.env['ORG_VERIFIED']?.toLowerCase() == 'true';

  // Force base64 for web safety (avoid CORS)
  static const bool forceBase64 = true;
}
