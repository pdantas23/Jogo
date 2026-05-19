/// Constantes gerais da aplicação.
abstract final class AppConstants {
  /// Nome do aplicativo exibido ao usuário.
  static const String appName = 'Quoridor';

  /// Versão mínima de ELO (não vai abaixo).
  static const int minElo = 100;

  /// ELO inicial de novos jogadores.
  static const int defaultElo = 1000;

  /// Número máximo de partidas no histórico local.
  static const int maxLocalMatchHistory = 20;

  /// TTL do cache de feature flags em minutos.
  static const int featureFlagCacheTtlMinutes = 5;

  /// Debounce de inputs de busca em ms.
  static const int searchDebouncems = 300;

  /// Range de ELO inicial para matchmaking ranqueado.
  static const int rankedEloRange = 200;

  /// Expiração de sala privada em minutos.
  static const int privateRoomExpiryMinutes = 10;
}
