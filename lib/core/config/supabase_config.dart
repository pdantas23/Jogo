import 'package:quoridor/core/config/app_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Inicialização do Supabase.
///
/// Deve ser chamado após `AppConfig.validate` e `HiveConfig.initialize`.
abstract final class SupabaseConfig {
  /// Inicializa o cliente Supabase com as credenciais do [AppConfig].
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }
}
