/// Modo de jogo de uma partida.
enum GameMode {
  /// Partida local contra bot — sem internet.
  offline,

  /// Partida online casual — sem impacto no ELO.
  casual,

  /// Partida online ranqueada — afeta ELO.
  ranked,
}
