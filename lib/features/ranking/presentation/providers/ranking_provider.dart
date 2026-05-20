import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/core/providers/core_providers.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';
import 'package:quoridor/features/ranking/data/datasources/ranking_remote_datasource.dart';
import 'package:quoridor/features/ranking/data/repositories/ranking_repository_impl.dart';
import 'package:quoridor/features/ranking/domain/repositories/ranking_repository.dart';
import 'package:quoridor/features/ranking/domain/usecases/get_leaderboard.dart';
import 'package:quoridor/features/ranking/domain/usecases/get_match_history.dart';
import 'package:quoridor/features/ranking/domain/usecases/get_my_rank.dart';
import 'package:quoridor/features/ranking/domain/usecases/get_player_profile.dart';
import 'package:quoridor/features/ranking/presentation/providers/ranking_notifier.dart';

// ---------------------------------------------------------------------------
// Infraestrutura
// ---------------------------------------------------------------------------

final Provider<RankingRemoteDataSource>
    rankingRemoteDataSourceProvider =
    Provider<RankingRemoteDataSource>(
  (ref) => RankingRemoteDataSourceImpl(
    ref.watch(supabaseClientProvider),
  ),
);

final Provider<RankingRepository> rankingRepositoryProvider =
    Provider<RankingRepository>(
  (ref) => RankingRepositoryImpl(
    remote: ref.watch(rankingRemoteDataSourceProvider),
    network: ref.watch(networkInfoProvider),
  ),
);

// ---------------------------------------------------------------------------
// Use cases
// ---------------------------------------------------------------------------

final Provider<GetLeaderboard> getLeaderboardProvider =
    Provider<GetLeaderboard>(
  (ref) => GetLeaderboard(ref.watch(rankingRepositoryProvider)),
);

final Provider<GetPlayerProfile> getPlayerProfileProvider =
    Provider<GetPlayerProfile>(
  (ref) =>
      GetPlayerProfile(ref.watch(rankingRepositoryProvider)),
);

final Provider<GetMatchHistory> getMatchHistoryProvider =
    Provider<GetMatchHistory>(
  (ref) =>
      GetMatchHistory(ref.watch(rankingRepositoryProvider)),
);

final Provider<GetMyRank> getMyRankProvider =
    Provider<GetMyRank>(
  (ref) => GetMyRank(ref.watch(rankingRepositoryProvider)),
);

// ---------------------------------------------------------------------------
// Notifier exposto à UI
// ---------------------------------------------------------------------------

final AutoDisposeStateNotifierProvider<RankingNotifier, RankingState>
    rankingNotifierProvider = StateNotifierProvider.autoDispose<
        RankingNotifier, RankingState>(
  (ref) {
    final userId =
        ref.watch(currentUserProvider).valueOrNull?.id;

    return RankingNotifier(
      getLeaderboard: ref.watch(getLeaderboardProvider),
      getMyRank: ref.watch(getMyRankProvider),
      currentUserId: userId,
    );
  },
);
