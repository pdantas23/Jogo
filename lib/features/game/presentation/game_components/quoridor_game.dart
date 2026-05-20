import 'dart:async';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/features/game/domain/value_objects/interaction_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/presentation/game_components/board_component.dart';
import 'package:quoridor/features/game/presentation/providers/game_notifier.dart';
import 'package:quoridor/features/game/presentation/providers/game_provider.dart';

/// FlameGame raiz do Quoridor.
///
/// Recebe [WidgetRef] via construtor. Usa `ref.listen` para reagir
/// a mudanças de estado sem rebuild do game loop.
/// Distribui estado para [BoardComponent] — único ponto de contato
/// entre providers e componentes visuais.
class QuoridorGame extends FlameGame with TapCallbacks {
  QuoridorGame(this.ref);

  final WidgetRef ref;

  double _cellSize = GameConstants.cellSizeBase;
  double _gap = GameConstants.gapSize;
  double _boardOffset = 0;

  late BoardComponent _board;
  InteractionMode _interactionMode = InteractionMode.movePawn;
  List<Position> _validMoves = [];
  bool _isMyTurn = false;

  @override
  Color backgroundColor() => AppColors.background;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _board = BoardComponent(cellSize: _cellSize, gap: _gap)
      ..position = Vector2.all(_boardOffset);
    await add(_board);

    ref.listen<GameState>(gameNotifierProvider, (_, next) {
      _onStateChanged(next);
    });
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final shortest = size.x < size.y ? size.x : size.y;
    final boardLen = shortest * 0.85;
    _cellSize =
        (boardLen - _gap * (GameConstants.boardSize - 1)) /
            GameConstants.boardSize;
    _gap = _cellSize * 0.14;
    _boardOffset = (shortest - boardLen) / 2;

    if (isMounted) {
      _board
        ..updateLayout(_cellSize, _gap)
        ..position = Vector2.all(_boardOffset);
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    super.onTapUp(event);
    if (!_isMyTurn) return;

    final local = event.localPosition - Vector2.all(_boardOffset);

    if (_interactionMode == InteractionMode.movePawn) {
      final pos = _board.screenToPosition(local);
      if (pos != null && _validMoves.contains(pos)) {
        unawaited(HapticFeedback.lightImpact());
        unawaited(
          ref
              .read(gameNotifierProvider.notifier)
              .onCellTapped(pos),
        );
      }
    } else {
      final wall = _board.screenToWallSlot(local);
      if (wall != null) {
        unawaited(HapticFeedback.mediumImpact());
        unawaited(
          ref
              .read(gameNotifierProvider.notifier)
              .onWallSlotTapped(wall),
        );
      }
    }
  }

  void _onStateChanged(GameState state) {
    state.maybeWhen(
      active: (
        game,
        isMyTurn,
        mode,
        validMoves,
        wallPreviewPos,
        wallPreviewOrient,
      ) {
        _interactionMode = mode;
        _validMoves = validMoves;
        _isMyTurn = isMyTurn;

        _board.updateState(
          game: game,
          validMoves: validMoves,
          interactionMode: mode,
          wallPreviewPos: wallPreviewPos,
          wallPreviewOrient: wallPreviewOrient,
          isMyTurn: isMyTurn,
        );
      },
      finished: (game, _, iWon, _) {
        _validMoves = [];
        _isMyTurn = false;

        _board.updateState(
          game: game,
          validMoves: const [],
          interactionMode: InteractionMode.movePawn,
        );

        if (iWon) {
          unawaited(HapticFeedback.heavyImpact());
        }
      },
      orElse: () {
        _validMoves = [];
        _isMyTurn = false;
      },
    );
  }
}

/// Provider do QuoridorGame — placeholder; instanciado na GameScreen.
final AutoDisposeProvider<QuoridorGame> quoridorGameProvider =
    Provider.autoDispose<QuoridorGame>(
  (ref) => throw UnimplementedError(
    'QuoridorGame deve ser criado na GameScreen com WidgetRef',
  ),
);
