import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/widgets/app_error_view.dart';
import 'package:quoridor/core/widgets/app_loading.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/presentation/game_components/quoridor_game.dart';
import 'package:quoridor/features/game/presentation/providers/game_notifier.dart';
import 'package:quoridor/features/game/presentation/providers/game_provider.dart';
import 'package:quoridor/features/game/presentation/widgets/game_hud.dart';
import 'package:quoridor/features/game/presentation/widgets/game_result_overlay.dart';

/// Tela principal do jogo de Quoridor.
///
/// Recebe [mode] e [difficulty] opcionais via route params.
/// Monta: GameWidget (Flame) + GameHud (Flutter) + GameResultOverlay.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({
    required this.mode,
    super.key,
    this.difficulty,
  });

  final GameMode mode;
  final BotDifficulty? difficulty;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late QuoridorGame _game;

  @override
  void initState() {
    super.initState();
    _game = QuoridorGame(ref);

    // Inicia a partida após o primeiro frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref.read(gameNotifierProvider.notifier).startGame(
              widget.mode,
              difficulty: widget.difficulty,
            ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: gameState.when(
        initial: () => const AppLoading(),
        loading: () => const AppLoading(),
        active: (_, _, _, _, _, _) => _buildGameView(),
        finished: (_, _, _, _) => _buildGameView(),
        error: (failure) => AppErrorView(
          failure: failure,
          onRetry: () => ref
              .read(gameNotifierProvider.notifier)
              .startGame(
                widget.mode,
                difficulty: widget.difficulty,
              ),
        ),
      ),
    );
  }

  Widget _buildGameView() {
    return Stack(
      children: [
        // Tabuleiro Flame — RepaintBoundary isola repaints do Flame
        RepaintBoundary(child: GameWidget(game: _game)),
        // HUD Flutter
        const GameHud(),
        // Overlay de resultado
        const GameResultOverlay(),
      ],
    );
  }
}
