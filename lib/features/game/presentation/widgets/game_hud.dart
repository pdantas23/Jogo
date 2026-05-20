import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/widgets/app_button.dart';
import 'package:quoridor/features/game/domain/value_objects/interaction_mode.dart';
import 'package:quoridor/features/game/presentation/providers/game_notifier.dart';
import 'package:quoridor/features/game/presentation/providers/game_provider.dart';
import 'package:quoridor/features/game/presentation/providers/timer_provider.dart';

/// HUD do jogo: timer, paredes restantes, turno, controles.
class GameHud extends ConsumerWidget {
  const GameHud({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);

    // Assina o timer para mantê-lo ativo
    ref.watch(timerProvider);

    return gameState.maybeWhen(
      active: (game, isMyTurn, mode, _, _, _) {
        return SafeArea(
          child: Column(
            children: [
              // Barra superior — oponente
              _PlayerBar(
                label: 'Oponente',
                wallsLeft: game.isPlayer1Turn
                    ? game.player2WallsLeft
                    : game.player1WallsLeft,
                timeMs: game.isPlayer1Turn
                    ? game.player2TimeMsLeft
                    : game.player1TimeMsLeft,
                color: AppColors.player2Color,
                isActive: !isMyTurn,
              ),
              const Spacer(),
              // Barra inferior — jogador
              _PlayerBar(
                label: 'Você',
                wallsLeft: game.isPlayer1Turn
                    ? game.player1WallsLeft
                    : game.player2WallsLeft,
                timeMs: game.isPlayer1Turn
                    ? game.player1TimeMsLeft
                    : game.player2TimeMsLeft,
                color: AppColors.player1Color,
                isActive: isMyTurn,
              ),
              const SizedBox(height: AppSpacing.sm),
              // Controles
              _ControlsBar(
                interactionMode: mode,
                isMyTurn: isMyTurn,
                hasWalls: game.currentPlayerWallsLeft > 0,
                onToggleMode: () => ref
                    .read(gameNotifierProvider.notifier)
                    .toggleInteractionMode(),
                onResign: () => _confirmResign(context, ref),
              ),
            ],
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }

  void _confirmResign(BuildContext context, WidgetRef ref) {
    unawaited(showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Desistir?'),
        content: const Text('Deseja realmente abandonar a partida?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              unawaited(
                ref.read(gameNotifierProvider.notifier).resign(),
              );
            },
            child: const Text(
              'Desistir',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    ));
  }
}

class _PlayerBar extends StatelessWidget {
  const _PlayerBar({
    required this.label,
    required this.wallsLeft,
    required this.timeMs,
    required this.color,
    required this.isActive,
  });

  final String label;
  final int wallsLeft;
  final int timeMs;
  final Color color;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final minutes = (timeMs ~/ 60000).toString().padLeft(2, '0');
    final seconds =
        ((timeMs % 60000) ~/ 1000).toString().padLeft(2, '0');
    final isLow = timeMs < 10000;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isActive
            ? color.withValues(alpha: 0.15)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: isActive ? Border.all(color: color, width: 2) : null,
      ),
      child: Row(
        children: [
          // Indicador de turno
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? color : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight:
                  isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          const Spacer(),
          // Paredes
          Icon(Icons.crop_square, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            '$wallsLeft',
            style: const TextStyle(color: AppColors.textPrimary),
          ),
          const SizedBox(width: AppSpacing.md),
          // Timer
          Text(
            '$minutes:$seconds',
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isLow ? AppColors.error : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlsBar extends StatelessWidget {
  const _ControlsBar({
    required this.interactionMode,
    required this.isMyTurn,
    required this.hasWalls,
    required this.onToggleMode,
    required this.onResign,
  });

  final InteractionMode interactionMode;
  final bool isMyTurn;
  final bool hasWalls;
  final VoidCallback onToggleMode;
  final VoidCallback onResign;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: AppButton(
              label: interactionMode == InteractionMode.movePawn
                  ? 'Mover'
                  : 'Parede',
              onPressed: isMyTurn && hasWalls ? onToggleMode : null,
              variant: AppButtonVariant.secondary,
              icon: Icon(
                interactionMode == InteractionMode.movePawn
                    ? Icons.open_with
                    : Icons.border_inner,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppButton(
            label: 'Desistir',
            onPressed: onResign,
            variant: AppButtonVariant.ghost,
          ),
        ],
      ),
    );
  }
}
