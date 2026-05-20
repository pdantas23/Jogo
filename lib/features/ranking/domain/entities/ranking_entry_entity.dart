import 'package:freezed_annotation/freezed_annotation.dart';

part 'ranking_entry_entity.freezed.dart';

/// Entrada no leaderboard global.
@freezed
abstract class RankingEntryEntity with _$RankingEntryEntity {
  const factory RankingEntryEntity({
    required String userId,
    required int elo,
    required int wins,
    required int losses,
    required int rank,
    String? username,
    String? avatarUrl,
  }) = _RankingEntryEntity;

  const RankingEntryEntity._();

  /// Taxa de vitória (0.0–1.0). Retorna 0 se sem partidas.
  double get winRate =>
      (wins + losses) > 0 ? wins / (wins + losses) : 0;
}
