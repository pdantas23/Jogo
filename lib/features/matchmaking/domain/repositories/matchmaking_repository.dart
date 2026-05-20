import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/matchmaking/domain/entities/match_entity.dart';

/// Contrato do repositório de matchmaking.
abstract interface class MatchmakingRepository {
  /// Insere o jogador na fila e invoca a Edge Function.
  Future<Either<Failure, Unit>> joinQueue({
    required String playerId,
    required int elo,
    required GameMode mode,
  });

  /// Remove o jogador da fila.
  Future<Either<Failure, Unit>> leaveQueue(String playerId);

  /// Stream de match encontrado via Realtime.
  Stream<Either<Failure, MatchEntity?>> watchForMatch(
    String playerId,
  );

  /// Cria sala privada com room_code.
  Future<Either<Failure, MatchEntity>> createPrivateRoom(
    String playerId,
  );

  /// Entra numa sala privada pelo código.
  Future<Either<Failure, MatchEntity>> joinPrivateRoom({
    required String roomCode,
    required String playerId,
  });
}
