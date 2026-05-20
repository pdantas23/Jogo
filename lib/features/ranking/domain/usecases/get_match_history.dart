import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/ranking/domain/entities/match_history_entry_entity.dart';
import 'package:quoridor/features/ranking/domain/repositories/ranking_repository.dart';

/// Busca histórico de partidas de um jogador.
class GetMatchHistory {
  const GetMatchHistory(this._repository);

  final RankingRepository _repository;

  Future<Either<Failure, List<MatchHistoryEntryEntity>>> call(
    String userId, {
    int limit = 20,
  }) =>
      _repository.getMatchHistory(userId, limit: limit);
}
