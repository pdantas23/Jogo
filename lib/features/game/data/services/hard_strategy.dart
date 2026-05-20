import 'dart:isolate';
import 'dart:math';

import 'package:quoridor/core/utils/pathfinding.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/services/game_action.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';
import 'package:quoridor/features/game/domain/usecases/validate_wall_placement.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

/// Estratégia difícil: Minimax com alpha-beta pruning e heurística BFS.
///
/// Roda em `Isolate.run` para não bloquear a UI.
/// Tempo máximo: 500ms (margin interna de 50ms).
/// Usa iterative deepening até `maxDepth` ou timeout.
class HardStrategy {
  HardStrategy({int maxDepth = 4}) : _maxDepth = maxDepth;

  final int _maxDepth;

  /// Calcula a melhor ação via Minimax + alpha-beta em Isolate.
  Future<GameAction> computeMove(GameStateEntity state) async {
    final depth = _maxDepth;
    try {
      return await Isolate.run(() => _compute(state, depth));
    } on Object {
      return _greedyFallback(state);
    }
  }

  // ---- Métodos estáticos — executados no Isolate ----

  static GameAction _compute(GameStateEntity state, int maxDepth) {
    final botId = state.currentTurnPlayerId;
    final stopwatch = Stopwatch()..start();
    const maxTime = Duration(milliseconds: 450);

    var bestMove = _greedyFallback(state);

    for (var depth = 1; depth <= maxDepth; depth++) {
      if (stopwatch.elapsed >= maxTime) break;

      final result = _minimaxRoot(state, depth, botId, stopwatch, maxTime);
      if (result != null) bestMove = result;
    }

    return bestMove;
  }

  static GameAction? _minimaxRoot(
    GameStateEntity state,
    int depth,
    String botId,
    Stopwatch stopwatch,
    Duration maxTime,
  ) {
    final moves = _generateMoves(state, depth);

    var bestScore = double.negativeInfinity;
    GameAction? bestMove;
    var alpha = double.negativeInfinity;

    for (final move in moves) {
      if (stopwatch.elapsed >= maxTime) break;

      final newState = applyAction(state, move);
      if (newState == null) continue;

      final score = _minimax(
        newState,
        depth - 1,
        false,
        alpha,
        double.infinity,
        botId,
        stopwatch,
        maxTime,
      );

      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
      alpha = max(alpha, score);
    }

    return bestMove;
  }

  static double _minimax(
    GameStateEntity state,
    int depth,
    bool isMaximizing,
    double alpha,
    double beta,
    String botId,
    Stopwatch stopwatch,
    Duration maxTime,
  ) {
    if (depth == 0 || state.isFinished || stopwatch.elapsed >= maxTime) {
      return _evaluate(state, botId);
    }

    final moves = _generateMoves(state, depth);
    if (moves.isEmpty) return _evaluate(state, botId);

    var a = alpha;
    var b = beta;

    if (isMaximizing) {
      var best = double.negativeInfinity;
      for (final move in moves) {
        if (stopwatch.elapsed >= maxTime) break;
        final s = applyAction(state, move);
        if (s == null) continue;
        best = max(
          best,
          _minimax(s, depth - 1, false, a, b, botId, stopwatch, maxTime),
        );
        a = max(a, best);
        if (b <= a) break;
      }
      return best;
    } else {
      var best = double.infinity;
      for (final move in moves) {
        if (stopwatch.elapsed >= maxTime) break;
        final s = applyAction(state, move);
        if (s == null) continue;
        best = min(
          best,
          _minimax(s, depth - 1, true, a, b, botId, stopwatch, maxTime),
        );
        b = min(b, best);
        if (b <= a) break;
      }
      return best;
    }
  }

  static List<GameAction> _generateMoves(GameStateEntity state, int depth) {
    const getValidMoves = GetValidPawnMoves();

    final pawnMoves = getValidMoves(
      GetValidPawnMovesParams(
        currentPosition: state.currentPlayerPosition,
        opponentPosition: state.opponentPosition,
        walls: state.placedWalls,
      ),
    ).map((p) => PawnMoveAction(to: p)).toList();

    // Paredes apenas em profundidades > 1 e com paredes disponíveis
    if (depth > 1 && state.currentPlayerWallsLeft > 0) {
      final opponent = state.opponentPosition;
      return [...pawnMoves, ..._generateWallMoves(state, opponent)];
    }

    return pawnMoves;
  }

  static List<GameAction> _generateWallMoves(
    GameStateEntity state,
    Position target,
  ) {
    const validateWall = ValidateWallPlacement();
    final walls = <GameAction>[];

    final minC = max(0, target.col - 1);
    final maxC = min(7, target.col + 1);
    final minR = max(0, target.row - 1);
    final maxR = min(7, target.row + 1);

    for (var c = minC; c <= maxC; c++) {
      for (var r = minR; r <= maxR; r++) {
        for (final orient in WallOrientation.values) {
          final wp = WallPlacement(
            position: Position(col: c, row: r),
            orientation: orient,
          );
          if (validateWall(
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

  static double _evaluate(GameStateEntity state, String botId) {
    if (state.isFinished) {
      return state.winnerId == botId ? 10000 : -10000;
    }

    final opponentId =
        botId == state.player1Id ? state.player2Id : state.player1Id;

    final botDist = Pathfinding.shortestPathLength(
          state.playerPosition(botId),
          state.targetRow(botId),
          state.placedWalls,
        ) ??
        100;

    final oppDist = Pathfinding.shortestPathLength(
          state.playerPosition(opponentId),
          state.targetRow(opponentId),
          state.placedWalls,
        ) ??
        100;

    final wallBonus =
        (state.wallsLeft(botId) - state.wallsLeft(opponentId)) * 0.3;

    return oppDist.toDouble() - botDist.toDouble() + wallBonus;
  }

  static GameAction _greedyFallback(GameStateEntity state) {
    const getValidMoves = GetValidPawnMoves();
    final targetRow = state.targetRow(state.currentTurnPlayerId);

    final moves = getValidMoves(
      GetValidPawnMovesParams(
        currentPosition: state.currentPlayerPosition,
        opponentPosition: state.opponentPosition,
        walls: state.placedWalls,
      ),
    )..sort(
        (a, b) =>
            (a.row - targetRow).abs().compareTo((b.row - targetRow).abs()),
      );

    return PawnMoveAction(to: moves.first);
  }
}
