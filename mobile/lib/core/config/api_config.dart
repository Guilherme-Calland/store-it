final class ApiConfig {
  static const baseUrl = String.fromEnvironment('API_BASE_URL');

  static void ensureConfigured() {
    if (baseUrl.isEmpty) {
      throw StateError(
        'Missing API configuration. Copy dart_defines.example.json to '
        'dart_defines.json, set API_BASE_URL to your Render service URL, '
        'and run with --dart-define-from-file=dart_defines.json',
      );
    }
  }
}
