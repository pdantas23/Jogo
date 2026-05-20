import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/ranking/domain/entities/ranking_entry_entity.dart';
import 'package:quoridor/features/ranking/domain/repositories/ranking_repository.dart';

/// Busca perfil de um jogador no ranking.
class GetPlayerProfile {
  const GetPlayerProfile(this._repository);

  final RankingRepository _repository;

  Future<Either<Failure, RankingEntryEntity>> call(
    String userId,
  ) =>
      _repository.getPlayerProfile(userId);
}
