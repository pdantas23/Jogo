import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/matchmaking/domain/repositories/matchmaking_repository.dart';

/// Entra na fila de matchmaking.
///
/// Pré-condições:
///   - Ranked: [UserEntity.canPlayRanked] deve ser true
///   - Modo deve ser casual ou ranked (nunca offline)
/// Failures possíveis:
///   - [RankedNotAllowedFailure] se anônimo tenta ranked
class JoinQueue {
  const JoinQueue(this._repository);

  final MatchmakingRepository _repository;

  Future<Either<Failure, Unit>> call({
    required UserEntity user,
    required GameMode mode,
  }) async {
    if (mode == GameMode.ranked && !user.canPlayRanked) {
      return const Left(RankedNotAllowedFailure());
    }

    return _repository.joinQueue(
      playerId: user.id,
      elo: user.elo,
      mode: mode,
    );
  }
}
