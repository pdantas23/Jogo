import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configurações da aplicação lidas do arquivo `.env`.
///
/// Chamar `validate` imediatamente após `dotenv.load` no bootstrap —
/// falha rápida se variável obrigatória estiver ausente.
abstract final class AppConfig {
  /// URL do projeto Supabase.
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';

  /// Chave anônima do Supabase (segura para uso no client).
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  /// DSN do Sentry (opcional em desenvolvimento).
  static String get sentryDsn => dotenv.env['SENTRY_DSN'] ?? '';

  /// Ambiente atual: development | staging | production.
  static String get environment =>
      dotenv.env['APP_ENV'] ?? 'development';

  /// Verdadeiro se estiver rodando em produção.
  static bool get isProduction => environment == 'production';

  /// Valida variáveis obrigatórias — chama no início do bootstrap.
  ///
  /// Lança [AssertionError] em modo debug se alguma variável estiver ausente,
  /// garantindo falha rápida e mensagem clara ao desenvolvedor.
  static void validate() {
    assert(
      supabaseUrl.isNotEmpty,
      'SUPABASE_URL não definida no .env',
    );
    assert(
      supabaseAnonKey.isNotEmpty,
      'SUPABASE_ANON_KEY não definida no .env',
    );
    // SENTRY_DSN é opcional em development
  }
}
