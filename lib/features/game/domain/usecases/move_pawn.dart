import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/usecases/check_victory.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

/// Parâmetros para [MovePawn].
class MovePawnParams {
  const MovePawnParams({
    required this.state,
    required this.playerId,
    required this.targetPosition,
  });

  /// Estado atual da partida.
  final GameStateEntity state;

  /// ID do jogador que está movendo.
  final String playerId;

  /// Posição de destino.
  final Position targetPosition;
}

/// Move o peão de um jogador para uma posição válida.
///
/// Validações:
///   1. Partida ativa
///   2. É o turno do jogador
///   3. Posição de destino está na lista de movimentos válidos
///
/// Após mover, verifica vitória via [CheckVictory].
///
/// Pré-condições: [MovePawnParams.state] é um estado válido.
/// Pós-condições:
///   - [Right(GameStateEntity)] com nova posição, turno alternado e moveCount+1
///   - [Left(GameNotActiveFailure)] se partida não está ativa
///   - [Left(NotYourTurnFailure)] se não é o turno do jogador
///   - [Left(InvalidMovementFailure)] se posição inválida
class MovePawn {
  const MovePawn(this._getValidMoves, this._checkVictory);

  final GetValidPawnMoves _getValidMoves;
  final CheckVictory _checkVictory;

  /// Executa o movimento.
  Either<Failure, GameStateEntity> call(MovePawnParams params) {
    final state = params.state;

    // 1. Partida ativa
    if (!state.isActive) {
      return const Left(GameNotActiveFailure());
    }

    // 2. Turno correto
    if (state.currentTurnPlayerId != params.playerId) {
      return const Left(NotYourTurnFailure());
    }

    // 3. Movimento válido
    final validMoves = _getValidMoves(
      GetValidPawnMovesParams(
        currentPosition: state.playerPosition(params.playerId),
        opponentPosition: _opponentPosition(state, params.playerId),
        walls: state.placedWalls,
      ),
    );

    if (!validMoves.contains(params.targetPosition)) {
      return const Left(InvalidMovementFailure());
    }

    // 4. Aplicar movimento
    final isPlayer1 = params.playerId == state.player1Id;
    var newState = state.copyWith(
      player1Position:
          isPlayer1 ? params.targetPosition : state.player1Position,
      player2Position:
          isPlayer1 ? state.player2Position : params.targetPosition,
      currentTurnPlayerId:
          isPlayer1 ? state.player2Id : state.player1Id,
      moveCount: state.moveCount + 1,
    );

    // 5. Checar vitória
    final winnerId = _checkVictory(newState);
    if (winnerId != null) {
      newState = newState.copyWith(
        status: GameStatus.finished,
        winnerId: winnerId,
      );
    }

    return Right(newState);
  }

  Position _opponentPosition(GameStateEntity state, String playerId) =>
      playerId == state.player1Id
          ? state.player2Position
          : state.player1Position;
}
