import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mobile/core/config/supabase_config.dart';

final class SupabaseBootstrap {
  static Future<void> initialize() async {
    SupabaseConfig.ensureConfigured();

    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
