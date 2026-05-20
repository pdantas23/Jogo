import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/ranking/domain/repositories/ranking_repository.dart';

/// Retorna a posição do jogador no ranking global.
class GetMyRank {
  const GetMyRank(this._repository);

  final RankingRepository _repository;

  Future<Either<Failure, int>> call(String userId) =>
      _repository.getMyRank(userId);
}
