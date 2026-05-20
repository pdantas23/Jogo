import 'package:dartz/dartz.dart';

import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

/// Parâmetros para [InitializeGame].
class InitializeGameParams {
  const InitializeGameParams({
    required this.matchId,
    required this.mode,
    required this.player1Id,
    required this.player2Id,
    this.botDifficulty,
    this.timeControlSeconds = GameConstants.defaultTimerSeconds,
  });

  /// ID da partida (gerado externamente — UUID).
  final String matchId;

  /// Modo de jogo.
  final GameMode mode;

  /// ID do jogador 1 (humano).
  final String player1Id;

  /// ID do jogador 2 (humano ou bot).
  final String player2Id;

  /// Dificuldade do bot (obrigatório se [mode] == [GameMode.offline]).
  final BotDifficulty? botDifficulty;

  /// Tempo por jogador em segundos.
  final int timeControlSeconds;
}

/// Cria o estado inicial de uma partida para qualquer modo.
///
/// Pré-condições:
///   - [InitializeGameParams.matchId] é um UUID válido
///   - Se modo offline, `botDifficulty` deve ser não-nulo
///
/// Pós-condições:
///   - Jogador 1 na posição (4, 0)
///   - Jogador 2 na posição (4, 8)
///   - 10 paredes por jogador
///   - Turno do jogador 1
///   - Status: active (offline) ou waiting (online)
class InitializeGame {
  const InitializeGame();

  /// Cria o [GameStateEntity] inicial.
  Either<Failure, GameStateEntity> call(InitializeGameParams params) {
    // Offline exige botDifficulty
    if (params.mode == GameMode.offline && params.botDifficulty == null) {
      return const Left(
        ServerFailure('Modo offline requer dificuldade do bot'),
      );
    }

    final timeMsLeft = params.timeControlSeconds * 1000;

    return Right(
      GameStateEntity(
        matchId: params.matchId,
        mode: params.mode,
        player1Id: params.player1Id,
        player2Id: params.player2Id,
        player1Position: const Position(col: 4, row: 0),
        player2Position: const Position(col: 4, row: 8),
        placedWalls: const [],
        player1WallsLeft: GameConstants.wallsPerPlayer2P,
        player2WallsLeft: GameConstants.wallsPerPlayer2P,
        currentTurnPlayerId: params.player1Id,
        status: params.mode == GameMode.offline
            ? GameStatus.active
            : GameStatus.waiting,
        botDifficulty: params.botDifficulty,
        player1TimeMsLeft: timeMsLeft,
        player2TimeMsLeft: timeMsLeft,
        moveCount: 0,
      ),
    );
  }
}
