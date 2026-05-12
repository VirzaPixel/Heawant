import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  // Helper untuk validasi
  static bool get isValid => 
    supabaseUrl.isNotEmpty && 
    supabaseAnonKey.isNotEmpty &&
    !supabaseUrl.contains('YOUR_SUPABASE_URL');

  static String get baseUrl => supabaseUrl;
}
