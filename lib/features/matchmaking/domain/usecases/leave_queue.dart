import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/matchmaking/domain/repositories/matchmaking_repository.dart';

/// Remove o jogador da fila de matchmaking.
class LeaveQueue {
  const LeaveQueue(this._repository);

  final MatchmakingRepository _repository;

  Future<Either<Failure, Unit>> call(String playerId) =>
      _repository.leaveQueue(playerId);
}
