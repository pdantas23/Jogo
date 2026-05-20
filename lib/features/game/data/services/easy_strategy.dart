import 'dart:math';

import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/services/game_action.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';

/// Estratégia fácil: seleciona aleatoriamente entre movimentos válidos do peão.
///
/// Nunca coloca paredes. Resposta imediata (síncrono).
class EasyStrategy {
  EasyStrategy([Random? random]) : _random = random ?? Random();

  final Random _random;
  static const _getValidMoves = GetValidPawnMoves();

  /// Retorna um movimento de peão aleatório válido.
  GameAction computeMove(GameStateEntity state) {
    final moves = _getValidMoves(
      GetValidPawnMovesParams(
        currentPosition: state.currentPlayerPosition,
        opponentPosition: state.opponentPosition,
        walls: state.placedWalls,
      ),
    );

    return PawnMoveAction(to: moves[_random.nextInt(moves.length)]);
  }
}
