import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/usecases/check_victory.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';
import 'package:quoridor/features/game/domain/usecases/move_pawn.dart';
import 'package:quoridor/features/game/domain/usecases/place_wall.dart';
import 'package:quoridor/features/game/domain/usecases/validate_wall_placement.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

/// Ação que um jogador (ou bot) pode executar em seu turno.
sealed class GameAction {
  const GameAction();
}

/// Move o peão para [to].
class PawnMoveAction extends GameAction {
  const PawnMoveAction({required this.to});

  /// Posição de destino.
  final Position to;
}

/// Coloca uma parede em [placement].
class WallPlaceAction extends GameAction {
  const WallPlaceAction({required this.placement});

  /// Posição e orientação da parede.
  final WallPlacement placement;
}

/// Aplica uma [GameAction] ao estado atual e retorna o novo estado.
///
/// Retorna `null` se a ação for inválida. Usa os use cases do domain
/// para validação completa (turno, limites, BFS).
GameStateEntity? applyAction(GameStateEntity state, GameAction action) {
  return switch (action) {
    PawnMoveAction(:final to) =>
      const MovePawn(GetValidPawnMoves(), CheckVictory())
          .call(MovePawnParams(
            state: state,
            playerId: state.currentTurnPlayerId,
            targetPosition: to,
          ))
          .fold((_) => null, (s) => s),
    WallPlaceAction(:final placement) =>
      const PlaceWall(ValidateWallPlacement())
          .call(PlaceWallParams(
            state: state,
            playerId: state.currentTurnPlayerId,
            placement: placement,
          ))
          .fold((_) => null, (s) => s),
  };
}
