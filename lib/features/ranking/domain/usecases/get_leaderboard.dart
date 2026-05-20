import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/ranking/domain/entities/ranking_entry_entity.dart';
import 'package:quoridor/features/ranking/domain/repositories/ranking_repository.dart';

/// Busca leaderboard paginado (apenas não-anônimos).
class GetLeaderboard {
  const GetLeaderboard(this._repository);

  final RankingRepository _repository;

  Future<Either<Failure, List<RankingEntryEntity>>> call({
    int page = 0,
    int pageSize = 20,
  }) =>
      _repository.getLeaderboard(page: page, pageSize: pageSize);
}
