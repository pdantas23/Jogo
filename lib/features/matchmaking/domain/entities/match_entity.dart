import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';

part 'match_entity.freezed.dart';

/// Metadados de uma partida (pré-jogo / matchmaking).
///
/// Distinto de `GameStateEntity` — não contém board_state.
/// Usado durante matchmaking e listagem de partidas.
@freezed
abstract class MatchEntity with _$MatchEntity {
  const factory MatchEntity({
    required String id,
    required String player1Id,
    required GameStatus status,
    required GameMode mode,
    required DateTime createdAt,
    String? player2Id,
    String? roomCode,
  }) = _MatchEntity;
}
