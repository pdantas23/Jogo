import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/usecases/validate_wall_placement.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

/// Parâmetros para [PlaceWall].
class PlaceWallParams {
  const PlaceWallParams({
    required this.state,
    required this.playerId,
    required this.placement,
  });

  /// Estado atual da partida.
  final GameStateEntity state;

  /// ID do jogador que está colocando a parede.
  final String playerId;

  /// Posição e orientação da parede.
  final WallPlacement placement;
}

/// Coloca uma parede no tabuleiro.
///
/// Validações:
///   1. Partida ativa
///   2. É o turno do jogador
///   3. Jogador tem paredes restantes
///   4. [ValidateWallPlacement] — posição válida, sem sobreposição, BFS ok
///
/// Pré-condições: [PlaceWallParams.state] é um estado válido.
/// Pós-condições:
///   - [Right(GameStateEntity)] com parede adicionada, walls-1, turno alternado
///   - [Left(GameNotActiveFailure)] se partida não está ativa
///   - [Left(NotYourTurnFailure)] se não é o turno do jogador
///   - [Left(NoWallsLeftFailure)] se jogador não tem paredes
///   - [Left(InvalidWallPlacementFailure)] se posição inválida ou sobreposição
///   - [Left(WallBlocksPathFailure)] se BFS falha
class PlaceWall {
  const PlaceWall(this._validatePlacement);

  final ValidateWallPlacement _validatePlacement;

  /// Executa a colocação.
  Either<Failure, GameStateEntity> call(PlaceWallParams params) {
    final state = params.state;

    // 1. Partida ativa
    if (!state.isActive) {
      return const Left(GameNotActiveFailure());
    }

    // 2. Turno correto
    if (state.currentTurnPlayerId != params.playerId) {
      return const Left(NotYourTurnFailure());
    }

    // 3. Paredes restantes
    if (state.wallsLeft(params.playerId) <= 0) {
      return const Left(NoWallsLeftFailure());
    }

    // 4. Validação completa (posição, sobreposição, BFS)
    final validation = _validatePlacement(
      ValidateWallPlacementParams(
        placement: params.placement,
        existingWalls: state.placedWalls,
        player1Position: state.player1Position,
        player2Position: state.player2Position,
        player1Id: state.player1Id,
        player2Id: state.player2Id,
      ),
    );

    return validation.fold(
      Left.new,
      (_) {
        // 5. Aplicar parede
        final newWall = WallEntity(
          position: params.placement.position,
          orientation: params.placement.orientation,
          ownerId: params.playerId,
        );

        final isPlayer1 = params.playerId == state.player1Id;
        return Right(
          state.copyWith(
            placedWalls: [...state.placedWalls, newWall],
            player1WallsLeft: isPlayer1
                ? state.player1WallsLeft - 1
                : state.player1WallsLeft,
            player2WallsLeft: isPlayer1
                ? state.player2WallsLeft
                : state.player2WallsLeft - 1,
            currentTurnPlayerId:
                isPlayer1 ? state.player2Id : state.player1Id,
            moveCount: state.moveCount + 1,
          ),
        );
      },
    );
  }
}
