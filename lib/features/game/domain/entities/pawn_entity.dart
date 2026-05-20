import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/features/game/domain/value_objects/position.dart';

part 'pawn_entity.freezed.dart';

/// Peão de um jogador no tabuleiro.
///
/// Invariantes:
///   - [position] deve ser válida (col/row 0–8)
///   - [playerId] identifica o dono do peão
@freezed
abstract class PawnEntity with _$PawnEntity {
  const factory PawnEntity({
    required Position position,
    required String playerId,
  }) = _PawnEntity;
}
