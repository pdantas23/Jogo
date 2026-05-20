import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/matchmaking/domain/entities/match_entity.dart';
import 'package:quoridor/features/matchmaking/domain/repositories/matchmaking_repository.dart';

/// Entra numa sala privada pelo código.
///
/// Valida que a sala existe, está com status waiting,
/// e não expirou (created_at + 10min).
class JoinPrivateRoom {
  const JoinPrivateRoom(this._repository);

  final MatchmakingRepository _repository;

  Future<Either<Failure, MatchEntity>> call({
    required String roomCode,
    required String playerId,
  }) =>
      _repository.joinPrivateRoom(
        roomCode: roomCode,
        playerId: playerId,
      );
}
