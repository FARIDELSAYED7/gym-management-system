import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  // Supports both legacy anon key name and Supabase's newer publishable key name.
  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ?? dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ?? '';
  static String get appEnv => dotenv.env['APP_ENV'] ?? 'development';
  static String get gymTimezone => dotenv.env['GYM_TIMEZONE'] ?? 'Africa/Cairo';
  static String get gymCurrency => dotenv.env['GYM_CURRENCY'] ?? 'EGP';

  static void validate() {
    final url = supabaseUrl;
    final key = supabaseAnonKey;
    if (url.isEmpty || url.contains('YOUR_PROJECT_REF')) {
      throw StateError('SUPABASE_URL is missing. Copy .env.example to .env and set values.');
    }
    if (key.isEmpty || key.contains('YOUR_SUPABASE_ANON_KEY') || key.contains('YOUR_SUPABASE_PUBLISHABLE_KEY')) {
      throw StateError('SUPABASE_ANON_KEY (or SUPABASE_PUBLISHABLE_KEY) is missing. Copy .env.example to .env and set values.');
    }
  }

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty &&
      !supabaseUrl.contains('YOUR_PROJECT_REF') &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseAnonKey.contains('YOUR_SUPABASE_ANON_KEY') &&
      !supabaseAnonKey.contains('YOUR_SUPABASE_PUBLISHABLE_KEY');
}
