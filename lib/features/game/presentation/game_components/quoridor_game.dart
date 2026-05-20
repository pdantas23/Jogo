import 'dart:async';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/interaction_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';
import 'package:quoridor/features/game/presentation/providers/game_notifier.dart';
import 'package:quoridor/features/game/presentation/providers/game_provider.dart';

/// FlameGame raiz do Quoridor.
///
/// Recebe [WidgetRef] via construtor. Usa `ref.listen` (não `ref.watch`)
/// para reagir a mudanças de estado sem rebuild do game loop.
class QuoridorGame extends FlameGame with TapCallbacks {
  QuoridorGame(this.ref);

  final WidgetRef ref;

  double _cellSize = GameConstants.cellSizeBase;
  double _gap = GameConstants.gapSize;
  double _boardOffset = 0;

  // Estado cacheado para rendering
  GameStateEntity? _gameState;
  List<Position> _validMoves = [];
  InteractionMode _interactionMode = InteractionMode.movePawn;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Listener — reage a mudanças sem rebuild
    ref.listen<GameState>(gameNotifierProvider, (_, next) {
      next.maybeWhen(
        active: (game, _, mode, validMoves, _, _) {
          _gameState = game;
          _validMoves = validMoves;
          _interactionMode = mode;
        },
        finished: (game, _, _, _) {
          _gameState = game;
          _validMoves = [];
        },
        orElse: () {
          _gameState = null;
          _validMoves = [];
        },
      );
    });
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final shortest = size.x < size.y ? size.x : size.y;
    final boardSize = shortest * 0.85;
    _cellSize =
        (boardSize - _gap * (GameConstants.boardSize - 1)) /
            GameConstants.boardSize;
    _gap = _cellSize * 0.14;
    _boardOffset = (shortest - boardSize) / 2;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    _drawBoard(canvas);

    final game = _gameState;
    if (game == null) return;

    _drawValidMoves(canvas);
    _drawWalls(canvas, game.placedWalls);
    _drawPawn(canvas, game.player1Position, AppColors.player1Color);
    _drawPawn(canvas, game.player2Position, AppColors.player2Color);
  }

  @override
  void onTapUp(TapUpEvent event) {
    super.onTapUp(event);
    final game = _gameState;
    if (game == null) return;

    final local = event.localPosition;
    final x = local.x - _boardOffset;
    final y = local.y - _boardOffset;

    if (_interactionMode == InteractionMode.movePawn) {
      final pos = _screenToCell(x, y);
      if (pos != null && _validMoves.contains(pos)) {
        unawaited(
          ref.read(gameNotifierProvider.notifier).onCellTapped(pos),
        );
      }
    } else {
      final wall = _screenToWallSlot(x, y);
      if (wall != null) {
        unawaited(
          ref
              .read(gameNotifierProvider.notifier)
              .onWallSlotTapped(wall),
        );
      }
    }
  }

  // ---- Drawing ----

  void _drawBoard(Canvas canvas) {
    final cellPaint = Paint()..color = AppColors.boardCell;
    final linePaint = Paint()
      ..color = AppColors.boardLine
      ..strokeWidth = 1;

    for (var col = 0; col < GameConstants.boardSize; col++) {
      for (var row = 0; row < GameConstants.boardSize; row++) {
        final rect = _cellRect(col, row);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          cellPaint,
        );

        if (col < GameConstants.boardSize - 1) {
          canvas.drawLine(
            Offset(rect.right + _gap / 2, rect.top),
            Offset(rect.right + _gap / 2, rect.bottom),
            linePaint,
          );
        }
        if (row < GameConstants.boardSize - 1) {
          canvas.drawLine(
            Offset(rect.left, rect.bottom + _gap / 2),
            Offset(rect.right, rect.bottom + _gap / 2),
            linePaint,
          );
        }
      }
    }
  }

  void _drawValidMoves(Canvas canvas) {
    final paint = Paint()
      ..color = AppColors.success.withValues(alpha: 0.35);
    for (final pos in _validMoves) {
      final rect = _cellRect(pos.col, pos.row);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        paint,
      );
    }
  }

  void _drawPawn(Canvas canvas, Position pos, Color color) {
    final rect = _cellRect(pos.col, pos.row);
    final center = rect.center;
    final radius = _cellSize * 0.35;

    canvas
      // Sombra
      ..drawCircle(
        center + const Offset(2, 2),
        radius,
        Paint()..color = Colors.black26,
      )
      // Peão
      ..drawCircle(center, radius, Paint()..color = color)
      // Brilho
      ..drawCircle(
        center - Offset(radius * 0.2, radius * 0.2),
        radius * 0.3,
        Paint()..color = Colors.white24,
      );
  }

  void _drawWalls(Canvas canvas, List<WallEntity> walls) {
    for (final wall in walls) {
      final color = wall.ownerId == _gameState?.player1Id
          ? AppColors.wallPlayer1
          : AppColors.wallPlayer2;
      _drawSingleWall(
        canvas,
        wall.position.col,
        wall.position.row,
        wall.orientation,
        color,
      );
    }
  }

  void _drawSingleWall(
    Canvas canvas,
    int col,
    int row,
    WallOrientation orientation,
    Color color,
  ) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final cell1 = _cellRect(col, row);

    if (orientation == WallOrientation.horizontal) {
      final rect = Rect.fromLTWH(
        cell1.left,
        cell1.bottom,
        _cellSize * 2 + _gap,
        _gap,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        paint,
      );
    } else {
      final rect = Rect.fromLTWH(
        cell1.right,
        cell1.top,
        _gap,
        _cellSize * 2 + _gap,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        paint,
      );
    }
  }

  // ---- Coordinate conversion ----

  Rect _cellRect(int col, int row) {
    final x = _boardOffset + col * (_cellSize + _gap);
    final y = _boardOffset + row * (_cellSize + _gap);
    return Rect.fromLTWH(x, y, _cellSize, _cellSize);
  }

  Position? _screenToCell(double x, double y) {
    final col = (x / (_cellSize + _gap)).floor();
    final row = (y / (_cellSize + _gap)).floor();
    if (col < 0 ||
        col >= GameConstants.boardSize ||
        row < 0 ||
        row >= GameConstants.boardSize) {
      return null;
    }
    return Position(col: col, row: row);
  }

  WallPlacement? _screenToWallSlot(double x, double y) {
    // Detecta toque nos gaps entre células
    final colF = x / (_cellSize + _gap);
    final rowF = y / (_cellSize + _gap);
    final col = colF.floor();
    final row = rowF.floor();

    final fracX = colF - col;
    final fracY = rowF - row;
    final gapFrac = _gap / (_cellSize + _gap);

    // Gap horizontal (entre linhas)
    if (fracY > 1 - gapFrac && row >= 0 && row < 8 && col >= 0 && col < 8) {
      return WallPlacement(
        position: Position(col: col, row: row),
        orientation: WallOrientation.horizontal,
      );
    }

    // Gap vertical (entre colunas)
    if (fracX > 1 - gapFrac && col >= 0 && col < 8 && row >= 0 && row < 8) {
      return WallPlacement(
        position: Position(col: col, row: row),
        orientation: WallOrientation.vertical,
      );
    }

    return null;
  }
}

/// Provider do QuoridorGame.
final AutoDisposeProvider<QuoridorGame> quoridorGameProvider =
    Provider.autoDispose<QuoridorGame>(
  (ref) => throw UnimplementedError(
    'QuoridorGame deve ser criado na GameScreen com WidgetRef',
  ),
);
