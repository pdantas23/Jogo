import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/matchmaking/domain/entities/match_entity.dart';
import 'package:quoridor/features/matchmaking/domain/repositories/matchmaking_repository.dart';

/// Stream de status na fila — emite [MatchEntity] quando match encontrado.
class WatchQueueStatus {
  const WatchQueueStatus(this._repository);

  final MatchmakingRepository _repository;

  Stream<Either<Failure, MatchEntity?>> call(String playerId) =>
      _repository.watchForMatch(playerId);
}
