import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  Env._();

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';

  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }

  static bool get isConfigured {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) return false;
    if (supabaseUrl.contains('your_supabase')) return false;
    if (supabaseAnonKey.contains('your_supabase')) return false;
    return true;
  }

  static void validate() {
    if (!isConfigured) {
      throw Exception(
        'Missing Supabase configuration. Update SUPABASE_URL and '
        'SUPABASE_ANON_KEY in your .env file.',
      );
    }
  }
}
