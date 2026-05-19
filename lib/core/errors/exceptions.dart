// Exceções internas lançadas pelas camadas de data.
// Não escapam para o domain — o RepositoryImpl as captura e
// converte em Failure.

/// Exceção de comunicação com o Supabase.
final class SupabaseException implements Exception {
  const SupabaseException(this.message);

  final String message;

  @override
  String toString() => 'SupabaseException: $message';
}

/// Exceção de leitura/escrita no Hive.
final class HiveException implements Exception {
  const HiveException(this.message);

  final String message;

  @override
  String toString() => 'HiveException: $message';
}

/// Exceção de parse de dados (JSON malformado, campos ausentes).
final class ParseException implements Exception {
  const ParseException(this.message);

  final String message;

  @override
  String toString() => 'ParseException: $message';
}
