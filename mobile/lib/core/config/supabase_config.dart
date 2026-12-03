final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static void ensureConfigured() {
    if (url.isEmpty || anonKey.isEmpty) {
      throw StateError(
        'Missing Supabase configuration. Copy dart_defines.example.json to '
        'dart_defines.json, fill in your project values, and run with '
        '--dart-define-from-file=dart_defines.json',
      );
    }
  }
}
