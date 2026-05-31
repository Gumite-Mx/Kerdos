import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/constants/api_constants.dart';

final supabase = Supabase.instance.client;

class SupabaseConfig {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: ApiConstants.supabaseUrl,
      anonKey: ApiConstants.supabaseAnonKey,
    );
  }
}
