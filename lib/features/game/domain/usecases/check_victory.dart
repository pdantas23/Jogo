import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';

/// Verifica se algum jogador venceu a partida.
///
/// Regras de vitória:
///   - Jogador 1 vence ao alcançar qualquer célula na linha 8
///   - Jogador 2 vence ao alcançar qualquer célula na linha 0
///
/// Pré-condições: o estado contém posições válidas.
/// Pós-condições: retorna o ID do vencedor ou `null` se ninguém venceu.
class CheckVictory {
  const CheckVictory();

  /// Retorna o ID do vencedor ou `null`.
  String? call(GameStateEntity state) {
    if (state.player1Position.row == 8) return state.player1Id;
    if (state.player2Position.row == 0) return state.player2Id;
    return null;
  }
}
