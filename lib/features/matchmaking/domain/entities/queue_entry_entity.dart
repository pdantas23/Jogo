import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';

part 'queue_entry_entity.freezed.dart';

/// Entrada na fila de matchmaking.
@freezed
abstract class QueueEntryEntity with _$QueueEntryEntity {
  const factory QueueEntryEntity({
    required String id,
    required String playerId,
    required int elo,
    required GameMode mode,
    required DateTime joinedAt,
  }) = _QueueEntryEntity;
}
