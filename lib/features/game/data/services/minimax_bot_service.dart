import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/data/services/easy_strategy.dart';
import 'package:quoridor/features/game/data/services/hard_strategy.dart';
import 'package:quoridor/features/game/data/services/medium_strategy.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/services/bot_service.dart';
import 'package:quoridor/features/game/domain/services/game_action.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';

/// Implementação do [BotService] que delega para a estratégia correta.
///
/// Seleciona [EasyStrategy], [MediumStrategy] ou [HardStrategy]
/// com base em [GameStateEntity.botDifficulty].
class MinimaxBotService implements BotService {
  MinimaxBotService({
    EasyStrategy? easy,
    MediumStrategy? medium,
    HardStrategy? hard,
  })  : _easy = easy ?? EasyStrategy(),
        _medium = medium ?? MediumStrategy(),
        _hard = hard ?? HardStrategy();

  final EasyStrategy _easy;
  final MediumStrategy _medium;
  final HardStrategy _hard;

  @override
  Future<Either<Failure, GameAction>> computeMove(
    GameStateEntity state,
  ) async {
    try {
      final difficulty = state.botDifficulty;
      if (difficulty == null) {
        return const Left(
          ServerFailure('botDifficulty não configurado no estado'),
        );
      }

      final GameAction action;
      switch (difficulty) {
        case BotDifficulty.easy:
          action = _easy.computeMove(state);
        case BotDifficulty.medium:
          action = _medium.computeMove(state);
        case BotDifficulty.hard:
          action = await _hard.computeMove(state);
      }

      return Right(action);
    } on Object catch (e) {
      return Left(ServerFailure('Erro no bot: $e'));
    }
  }
}
