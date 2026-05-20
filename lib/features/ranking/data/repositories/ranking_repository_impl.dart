import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/core/services/logger_service.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/ranking/data/datasources/ranking_remote_datasource.dart';
import 'package:quoridor/features/ranking/domain/entities/match_history_entry_entity.dart';
import 'package:quoridor/features/ranking/domain/entities/ranking_entry_entity.dart';
import 'package:quoridor/features/ranking/domain/repositories/ranking_repository.dart';

/// Implementação do [RankingRepository].
final class RankingRepositoryImpl implements RankingRepository {
  const RankingRepositoryImpl({
    required RankingRemoteDataSource remote,
    required NetworkInfo network,
  })  : _remote = remote,
        _network = network;

  final RankingRemoteDataSource _remote;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, List<RankingEntryEntity>>> getLeaderboard({
    int page = 0,
    int pageSize = 20,
  }) =>
      _run(() async {
        final from = page * pageSize;
        final to = from + pageSize - 1;
        final rows =
            await _remote.getLeaderboard(from: from, to: to);
        return rows.asMap().entries.map((e) {
          final rank = from + e.key + 1;
          return _rowToRankingEntry(e.value, rank);
        }).toList();
      });

  @override
  Future<Either<Failure, RankingEntryEntity>> getPlayerProfile(
    String userId,
  ) =>
      _run(() async {
        final row = await _remote.getPlayerProfile(userId);
        final rank = await _remote.getMyRank(userId);
        return _rowToRankingEntry(row, rank);
      });

  @override
  Future<Either<Failure, int>> getMyRank(String userId) =>
      _run(() => _remote.getMyRank(userId));

  @override
  Future<Either<Failure, List<MatchHistoryEntryEntity>>>
      getMatchHistory(
    String userId, {
    int limit = 20,
  }) =>
          _run(() async {
            final rows = await _remote.getMatchHistory(
              userId,
              limit: limit,
            );
            return rows
                .map((r) => _rowToHistoryEntry(r, userId))
                .toList();
          });

  @override
  Future<Either<Failure, ({int p1Change, int p2Change})>>
      updateElo(String matchId) =>
          _run(() async {
            final data = await _remote.updateElo(matchId);
            return (
              p1Change: (data['player1_elo_change'] as num).toInt(),
              p2Change: (data['player2_elo_change'] as num).toInt(),
            );
          });

  // ---- Helpers ----

  RankingEntryEntity _rowToRankingEntry(
    Map<String, dynamic> row,
    int rank,
  ) {
    return RankingEntryEntity(
      userId: row['id'] as String,
      username: row['username'] as String?,
      avatarUrl: row['avatar_url'] as String?,
      elo: (row['elo'] as num).toInt(),
      wins: (row['wins'] as num).toInt(),
      losses: (row['losses'] as num).toInt(),
      rank: rank,
    );
  }

  MatchHistoryEntryEntity _rowToHistoryEntry(
    Map<String, dynamic> row,
    String myUserId,
  ) {
    final isP1 = row['player1_id'] == myUserId;
    final opponentId =
        isP1 ? row['player2_id'] as String : row['player1_id'] as String;
    final opponentUsername = isP1
        ? row['p2_username'] as String?
        : row['p1_username'] as String?;
    final iWon = row['winner_id'] == myUserId;

    return MatchHistoryEntryEntity(
      matchId: row['match_id'] as String,
      opponentId: opponentId,
      opponentUsername: opponentUsername,
      iWon: iWon,
      eloBefore: 0, // Preenchido pela Edge Function no futuro
      eloAfter: 0,
      eloChange: 0,
      mode: (row['mode'] as String) == 'ranked'
          ? GameMode.ranked
          : GameMode.casual,
      playedAt: DateTime.parse(row['finished_at'] as String),
      movesCount: (row['moves_count'] as num?)?.toInt() ?? 0,
    );
  }

  Future<Either<Failure, T>> _run<T>(Future<T> Function() fn) async {
    if (!await _network.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      return Right(await fn());
    } on SupabaseException catch (e) {
      AppLogger.error(
        '[Ranking] SupabaseException: ${e.message}',
      );
      return Left(ServerFailure(e.message));
    } on Exception catch (e, st) {
      AppLogger.error(
        '[Ranking] Exception inesperada',
        extra: e,
        stackTrace: st,
      );
      return Left(ServerFailure(e.toString()));
    }
  }
}
