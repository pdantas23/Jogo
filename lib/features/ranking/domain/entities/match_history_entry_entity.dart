import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';

part 'match_history_entry_entity.freezed.dart';

/// Entrada no histórico de partidas de um jogador.
@freezed
abstract class MatchHistoryEntryEntity with _$MatchHistoryEntryEntity {
  const factory MatchHistoryEntryEntity({
    required String matchId,
    required String opponentId,
    required bool iWon,
    required int eloBefore,
    required int eloAfter,
    required int eloChange,
    required GameMode mode,
    required DateTime playedAt,
    required int movesCount,
    String? opponentUsername,
  }) = _MatchHistoryEntryEntity;
}
