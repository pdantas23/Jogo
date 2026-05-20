import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/interaction_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';
import 'package:quoridor/features/game/presentation/game_components/pawn_component.dart';
import 'package:quoridor/features/game/presentation/game_components/wall_component.dart';
import 'package:quoridor/features/game/presentation/game_components/wall_preview_component.dart';

/// Componente principal do tabuleiro 9×9.
///
/// Contém: grid de células, peões, paredes colocadas, indicadores de
/// movimentos válidos e preview de parede.
/// Recebe dados via [updateState] — zero acesso a providers.
class BoardComponent extends PositionComponent {
  BoardComponent({
    required double cellSize,
    required double gap,
  })  : _cellSize = cellSize,
        _gap = gap {
    _boardLen = cellSize * _n + gap * (_n - 1);
    size = Vector2.all(_boardLen);
  }

  static const int _n = GameConstants.boardSize;

  double _cellSize;
  double _gap;
  double _boardLen = 0;

  // Cached paints
  final Paint _cellPaint = Paint()..color = AppColors.boardCell;
  final Paint _linePaint = Paint()
    ..color = AppColors.boardLine
    ..strokeWidth = 1;
  final Paint _validMovePaint = Paint()
    ..color = AppColors.success.withValues(alpha: 0.5);

  // Child components
  late final PawnComponent _pawn1;
  late final PawnComponent _pawn2;
  late final WallPreviewComponent _wallPreview;

  // Tracking state
  final List<WallComponent> _wallComponents = [];
  List<Position> _validMoves = [];
  String _player1Id = '';
  int _lastWallCount = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _pawn1 = PawnComponent(
      color: AppColors.player1Color,
      cellSize: _cellSize,
      gap: _gap,
    );
    _pawn2 = PawnComponent(
      color: AppColors.player2Color,
      cellSize: _cellSize,
      gap: _gap,
    );
    _wallPreview = WallPreviewComponent();

    await addAll([_pawn1, _pawn2, _wallPreview]);
  }

  /// Atualiza o visual do tabuleiro com o novo estado.
  void updateState({
    required GameStateEntity game,
    required List<Position> validMoves,
    required InteractionMode interactionMode,
    Position? wallPreviewPos,
    WallOrientation? wallPreviewOrient,
    bool isMyTurn = false,
  }) {
    _player1Id = game.player1Id;
    _validMoves = validMoves;

    // Peões — animação suave
    _pawn1.moveTo(game.player1Position.col, game.player1Position.row);
    _pawn2.moveTo(game.player2Position.col, game.player2Position.row);

    // Paredes — adiciona novas, não recria existentes
    _syncWalls(game.placedWalls);

    // Preview
    _wallPreview.updatePreview(
      visible: interactionMode == InteractionMode.placeWall &&
          wallPreviewPos != null &&
          isMyTurn,
      isValid: true, // validação real feita pelo notifier
      orientation: wallPreviewOrient ?? WallOrientation.horizontal,
      col: wallPreviewPos?.col ?? 0,
      row: wallPreviewPos?.row ?? 0,
      cellSize: _cellSize,
      gap: _gap,
    );
  }

  /// Atualiza dimensões quando o layout muda.
  void updateLayout(double cellSize, double gap) {
    _cellSize = cellSize;
    _gap = gap;
    _boardLen = cellSize * _n + gap * (_n - 1);
    size = Vector2.all(_boardLen);
    _pawn1.updateLayout(cellSize, gap);
    _pawn2.updateLayout(cellSize, gap);
  }

  // ---- Coordinate conversion ----

  /// Converte coordenada local do board para Position de célula.
  Position? screenToPosition(Vector2 local) {
    final unit = _cellSize + _gap;
    final col = (local.x / unit).floor();
    final row = (local.y / unit).floor();
    if (col < 0 || col >= _n || row < 0 || row >= _n) return null;
    return Position(col: col, row: row);
  }

  /// Converte coordenada local para slot de parede.
  WallPlacement? screenToWallSlot(Vector2 local) {
    final unit = _cellSize + _gap;
    final colF = local.x / unit;
    final rowF = local.y / unit;
    final col = colF.floor();
    final row = rowF.floor();
    final fracX = colF - col;
    final fracY = rowF - row;
    final gapFrac = _gap / unit;

    if (fracY > 1 - gapFrac && row >= 0 && row < 8 && col >= 0 && col < 8) {
      return WallPlacement(
        position: Position(col: col, row: row),
        orientation: WallOrientation.horizontal,
      );
    }
    if (fracX > 1 - gapFrac && col >= 0 && col < 8 && row >= 0 && row < 8) {
      return WallPlacement(
        position: Position(col: col, row: row),
        orientation: WallOrientation.vertical,
      );
    }
    return null;
  }

  // ---- Rendering ----

  @override
  void render(Canvas canvas) {
    _drawGrid(canvas);
    _drawValidMoves(canvas);
  }

  void _drawGrid(Canvas canvas) {
    final unit = _cellSize + _gap;

    for (var col = 0; col < _n; col++) {
      for (var row = 0; row < _n; row++) {
        final rect = Rect.fromLTWH(
          col * unit,
          row * unit,
          _cellSize,
          _cellSize,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          _cellPaint,
        );

        // Grid lines nos gaps
        if (col < _n - 1) {
          final lx = rect.right + _gap / 2;
          canvas.drawLine(
            Offset(lx, rect.top),
            Offset(lx, rect.bottom),
            _linePaint,
          );
        }
        if (row < _n - 1) {
          final ly = rect.bottom + _gap / 2;
          canvas.drawLine(
            Offset(rect.left, ly),
            Offset(rect.right, ly),
            _linePaint,
          );
        }
      }
    }
  }

  void _drawValidMoves(Canvas canvas) {
    final unit = _cellSize + _gap;
    final indicatorR = _cellSize * 0.1;

    for (final pos in _validMoves) {
      final cx = pos.col * unit + _cellSize / 2;
      final cy = pos.row * unit + _cellSize / 2;
      canvas.drawCircle(Offset(cx, cy), indicatorR, _validMovePaint);
    }
  }

  // ---- Wall sync ----

  void _syncWalls(List<WallEntity> walls) {
    if (walls.length == _lastWallCount) return;

    // Adiciona apenas novas paredes
    for (var i = _lastWallCount; i < walls.length; i++) {
      final wall = walls[i];
      final color = wall.ownerId == _player1Id
          ? AppColors.wallPlayer1
          : AppColors.wallPlayer2;

      final wc = WallComponent(
        wallColor: color,
        orientation: wall.orientation,
        col: wall.position.col,
        row: wall.position.row,
        cellSize: _cellSize,
        gap: _gap,
      );
      _wallComponents.add(wc);
      // Flame add() — fire-and-forget por design
      // ignore: discarded_futures, Flame add is fire-and-forget
      add(wc);

      // Partículas
      final particles = createWallParticles(wc.position, color);
      // ignore: discarded_futures, Flame addAll is fire-and-forget
      addAll(particles);
    }
    _lastWallCount = walls.length;
  }
}
