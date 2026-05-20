import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';

part 'bot_entity.freezed.dart';

/// Configuração de bot para partidas offline.
///
/// Invariantes:
///   - [playerId] é um ID sintético (ex: 'bot-easy', 'bot-hard')
///   - [difficulty] determina o algoritmo de decisão (T08)
@freezed
abstract class BotEntity with _$BotEntity {
  const factory BotEntity({
    required BotDifficulty difficulty,
    required String playerId,
  }) = _BotEntity;
}
