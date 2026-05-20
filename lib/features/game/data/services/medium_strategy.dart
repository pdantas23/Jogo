import 'dart:math';

import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/services/game_action.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';
import 'package:quoridor/features/game/domain/usecases/'
    'validate_wall_placement.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

/// Estratégia média: Minimax com profundidade configurável
/// e heurística Manhattan.
///
/// Coloca parede apenas se oponente está a ≤ 3 casas Manhattan da vitória
/// e o bot ainda tem paredes disponíveis.
class MediumStrategy {
  MediumStrategy({int maxDepth = 2, Random? random})
      : _maxDepth = maxDepth,
        _random = random ?? Random();

  final int _maxDepth;
  final Random _random;
  static const _getValidMoves = GetValidPawnMoves();
  static const _validateWall = ValidateWallPlacement();

  /// Calcula a melhor ação via Minimax depth [_maxDepth].
  GameAction computeMove(GameStateEntity state) {
    final botId = state.currentTurnPlayerId;
    final moves = _generateRootMoves(state, botId)..shuffle(_random);

    var bestScore = double.negativeInfinity;
    var bestMove = moves.first;

    for (final move in moves) {
      final newState = applyAction(state, move);
      if (newState == null) continue;

      final score = _minimax(newState, _maxDepth - 1, false, botId);
      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }

  double _minimax(
    GameStateEntity state,
    int depth,
    bool isMaximizing,
    String botId,
  ) {
    if (depth == 0 || state.isFinished) return _evaluate(state, botId);

    final moves = _generatePawnMoves(state);
    if (moves.isEmpty) return _evaluate(state, botId);

    if (isMaximizing) {
      var best = double.negativeInfinity;
      for (final move in moves) {
        final s = applyAction(state, move);
        if (s == null) continue;
        final v = _minimax(s, depth - 1, false, botId);
        if (v > best) best = v;
      }
      return best;
    } else {
      var best = double.infinity;
      for (final move in moves) {
        final s = applyAction(state, move);
        if (s == null) continue;
        final v = _minimax(s, depth - 1, true, botId);
        if (v < best) best = v;
      }
      return best;
    }
  }

  List<GameAction> _generateRootMoves(GameStateEntity state, String botId) {
    final pawnMoves = _generatePawnMoves(state);

    final opponentId =
        botId == state.player1Id ? state.player2Id : state.player1Id;
    final opponentPos = state.playerPosition(opponentId);
    final opponentTarget = state.targetRow(opponentId);
    final opponentDist = (opponentPos.row - opponentTarget).abs();

    if (opponentDist <= 3 && state.wallsLeft(botId) > 0) {
      return [...pawnMoves, ..._generateWallMoves(state, opponentPos)];
    }

    return pawnMoves;
  }

  List<GameAction> _generatePawnMoves(GameStateEntity state) {
    return _getValidMoves(
      GetValidPawnMovesParams(
        currentPosition: state.currentPlayerPosition,
        opponentPosition: state.opponentPosition,
        walls: state.placedWalls,
      ),
    ).map((p) => PawnMoveAction(to: p)).toList();
  }

  List<GameAction> _generateWallMoves(
    GameStateEntity state,
    Position target,
  ) {
    final walls = <GameAction>[];
    final minC = max(0, target.col - 2);
    final maxC = min(7, target.col + 1);
    final minR = max(0, target.row - 2);
    final maxR = min(7, target.row + 1);

    for (var c = minC; c <= maxC; c++) {
      for (var r = minR; r <= maxR; r++) {
        for (final orient in WallOrientation.values) {
          final wp = WallPlacement(
            position: Position(col: c, row: r),
            orientation: orient,
          );
          if (_validateWall(
            ValidateWallPlacementParams(
              placement: wp,
              existingWalls: state.placedWalls,
              player1Position: state.player1Position,
              player2Position: state.player2Position,
              player1Id: state.player1Id,
              player2Id: state.player2Id,
            ),
          ).isRight()) {
            walls.add(WallPlaceAction(placement: wp));
          }
        }
      }
    }
    return walls;
  }

  double _evaluate(GameStateEntity state, String botId) {
    if (state.isFinished) {
      return state.winnerId == botId ? 10000 : -10000;
    }

    final opponentId =
        botId == state.player1Id ? state.player2Id : state.player1Id;
    final botDist =
        (state.playerPosition(botId).row - state.targetRow(botId)).abs();
    final oppDist = (state.playerPosition(opponentId).row -
            state.targetRow(opponentId))
        .abs();

    return oppDist.toDouble() - botDist.toDouble();
  }
}
