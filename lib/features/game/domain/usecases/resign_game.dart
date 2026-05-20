import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';

/// Parâmetros para [ResignGame].
class ResignGameParams {
  const ResignGameParams({
    required this.state,
    required this.resigningPlayerId,
  });

  /// Estado atual da partida.
  final GameStateEntity state;

  /// ID do jogador que está desistindo.
  final String resigningPlayerId;
}

/// Marca derrota por desistência.
///
/// Pré-condições: partida ativa, jogador é participante.
/// Pós-condições:
///   - Status → finished
///   - Vencedor → oponente do resignante
///   - [Left(GameNotActiveFailure)] se partida não está ativa
///   - [Left(InvalidMovementFailure)] se jogador não é participante
class ResignGame {
  const ResignGame();

  /// Executa a desistência.
  Either<Failure, GameStateEntity> call(ResignGameParams params) {
    final state = params.state;

    if (!state.isActive) {
      return const Left(GameNotActiveFailure());
    }

    final isPlayer1 = params.resigningPlayerId == state.player1Id;
    final isPlayer2 = params.resigningPlayerId == state.player2Id;

    if (!isPlayer1 && !isPlayer2) {
      return const Left(InvalidMovementFailure());
    }

    final winnerId = isPlayer1 ? state.player2Id : state.player1Id;

    return Right(
      state.copyWith(
        status: GameStatus.finished,
        winnerId: winnerId,
      ),
    );
  }
}
