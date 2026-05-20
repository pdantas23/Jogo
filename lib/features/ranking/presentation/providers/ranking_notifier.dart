import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/ranking/domain/entities/ranking_entry_entity.dart';
import 'package:quoridor/features/ranking/domain/usecases/get_leaderboard.dart';
import 'package:quoridor/features/ranking/domain/usecases/get_my_rank.dart';

part 'ranking_notifier.freezed.dart';

/// Estado do ranking/leaderboard.
@freezed
abstract class RankingState with _$RankingState {
  const factory RankingState.initial() = RankingInitial;
  const factory RankingState.loading() = RankingLoading;
  const factory RankingState.loaded({
    required List<RankingEntryEntity> entries,
    required bool hasMore,
    int? myRank,
  }) = RankingLoaded;
  const factory RankingState.error(Failure failure) = RankingError;
}

/// Notifier do ranking.
class RankingNotifier extends StateNotifier<RankingState> {
  RankingNotifier({
    required GetLeaderboard getLeaderboard,
    required GetMyRank getMyRank,
    required String? currentUserId,
  })  : _getLeaderboard = getLeaderboard,
        _getMyRank = getMyRank,
        _currentUserId = currentUserId,
        super(const RankingState.initial());

  final GetLeaderboard _getLeaderboard;
  final GetMyRank _getMyRank;
  final String? _currentUserId;

  static const _pageSize = 20;
  int _currentPage = 0;

  /// Carrega a primeira página do leaderboard.
  Future<void> load() async {
    state = const RankingState.loading();
    _currentPage = 0;

    final result = await _getLeaderboard();

    int? myRank;
    if (_currentUserId != null) {
      final rankResult = await _getMyRank(_currentUserId);
      myRank = rankResult.fold((_) => null, (r) => r);
    }

    state = result.fold(
      RankingState.error,
      (entries) => RankingState.loaded(
        entries: entries,
        hasMore: entries.length >= _pageSize,
        myRank: myRank,
      ),
    );
  }

  /// Carrega mais páginas (infinite scroll).
  Future<void> loadMore() async {
    final current = state;
    if (current is! RankingLoaded || !current.hasMore) return;

    _currentPage++;
    final result = await _getLeaderboard(
      page: _currentPage,
    );

    result.fold(
      (_) {}, // Ignora erro no loadMore — mantém dados existentes
      (newEntries) {
        state = current.copyWith(
          entries: [...current.entries, ...newEntries],
          hasMore: newEntries.length >= _pageSize,
        );
      },
    );
  }
}
