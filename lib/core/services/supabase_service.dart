import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

class SupabaseService {
  static final SupabaseService instance = SupabaseService._internal();
  SupabaseService._internal();

  static Future<void> initialize() async {
    if (AppConfig.isConfigured) {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        anonKey: AppConfig.supabaseAnonKey,
      );
    }
  }

  SupabaseClient get client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      throw StateError(
        'Supabase belum diinisialisasi. Pastikan parameter --dart-define=SUPABASE_URL dan SUPABASE_ANON_KEY telah disertakan saat menjalankan aplikasi.',
      );
    }
  }

  User? get currentUser => client.auth.currentUser;
  bool get isAuthenticated => currentUser != null;
}
