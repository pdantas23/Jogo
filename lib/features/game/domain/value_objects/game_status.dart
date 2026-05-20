/// Estado do ciclo de vida de uma partida.
enum GameStatus {
  /// Aguardando segundo jogador (matchmaking).
  waiting,

  /// Partida em andamento.
  active,

  /// Partida finalizada (vitória, derrota ou empate).
  finished,

  /// Partida abandonada por desconexão.
  abandoned,
}
