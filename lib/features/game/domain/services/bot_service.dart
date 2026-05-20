import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/services/game_action.dart';

/// Contrato do serviço de bot para partidas offline.
///
/// Recebe o estado atual e retorna a próxima ação do bot.
/// Nunca lança exceção — retorna fallback se sem ação válida.
/// Interface no domain; implementação concreta em data (`MinimaxBotService`).
abstract class BotService {
  /// Calcula a próxima ação do bot.
  ///
  /// O bot é sempre o jogador atual ([GameStateEntity.currentTurnPlayerId]).
  /// Retorna [Right] com a ação, ou [Left] em caso de erro irrecuperável.
  Future<Either<Failure, GameAction>> computeMove(GameStateEntity state);
}
