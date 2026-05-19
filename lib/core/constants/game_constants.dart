/// Constantes do jogo Quoridor.
abstract final class GameConstants {
  /// Tamanho do tabuleiro (9×9).
  static const int boardSize = 9;

  /// Paredes por jogador em partida 2P.
  static const int wallsPerPlayer2P = 10;

  /// Paredes por jogador em partida 4P (futuro).
  static const int wallsPerPlayer4P = 5;

  /// Tempo padrão por jogador em segundos (5 minutos).
  static const int defaultTimerSeconds = 300;

  /// Timeout de abandono por desconexão em segundos.
  static const int abandonTimeoutSeconds = 60;

  /// Tamanho base de célula em pixels (para cálculos offline, bot e testes).
  ///
  /// Na UI, usar `GameLayout.cellSize` que adapta ao `MediaQuery`.
  static const double cellSizeBase = 56;

  /// Espessura de parede em pixels (= gap entre células).
  static const double wallThickness = 8;

  /// Gap entre células — igual à espessura da parede.
  static const double gapSize = wallThickness;

  /// Comprimento de parede em pixels (cobre 2 células + 1 gap).
  static const double wallLength = cellSizeBase * 2 + wallThickness;

  /// Tamanho total do tabuleiro em pixels (base).
  ///
  /// Fórmula: (cellSizeBase × 9) + (gapSize × 8) = 504 + 64 = 568px.
  static const double boardSizeBase =
      (cellSizeBase * boardSize) + (gapSize * (boardSize - 1));
}
