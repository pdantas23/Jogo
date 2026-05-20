import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/ranking/domain/entities/match_history_entry_entity.dart';
import 'package:quoridor/features/ranking/domain/entities/ranking_entry_entity.dart';

/// Contrato do repositório de ranking.
abstract interface class RankingRepository {
  /// Leaderboard paginado (apenas não-anônimos, ordenado por ELO desc).
  Future<Either<Failure, List<RankingEntryEntity>>> getLeaderboard({
    int page,
    int pageSize,
  });

  /// Perfil de um jogador no ranking.
  Future<Either<Failure, RankingEntryEntity>> getPlayerProfile(
    String userId,
  );

  /// Posição do jogador no ranking global.
  Future<Either<Failure, int>> getMyRank(String userId);

  /// Histórico de partidas finalizadas de um jogador.
  Future<Either<Failure, List<MatchHistoryEntryEntity>>>
      getMatchHistory(
    String userId, {
    int limit,
  });

  /// Invoca Edge Function elo-update após ranked.
  Future<Either<Failure, ({int p1Change, int p2Change})>>
      updateElo(String matchId);
}
