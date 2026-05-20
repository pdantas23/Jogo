import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/widgets/app_button.dart';
import 'package:quoridor/features/game/presentation/providers/game_notifier.dart';
import 'package:quoridor/features/game/presentation/providers/game_provider.dart';

/// Overlay exibido ao final da partida.
class GameResultOverlay extends ConsumerWidget {
  const GameResultOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameNotifierProvider);

    return gameState.maybeWhen(
      finished: (game, winnerId, iWon, eloChange) {
        return ColoredBox(
          color: Colors.black54,
          child: Center(
            child: Container(
              margin: const EdgeInsets.all(AppSpacing.xl),
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    iWon ? Icons.emoji_events : Icons.close,
                    size: 64,
                    color: iWon
                        ? AppColors.success
                        : AppColors.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    iWon ? 'Vitória!' : 'Derrota',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (eloChange != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'ELO ${eloChange >= 0 ? '+' : ''}'
                      '$eloChange',
                      style: TextStyle(
                        fontSize: 18,
                        color: eloChange >= 0
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppButton(
                        label: 'Menu',
                        onPressed: () => context.go('/home'),
                        variant: AppButtonVariant.secondary,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      AppButton(
                        label: 'Jogar novamente',
                        onPressed: () {
                          unawaited(
                            ref
                                .read(gameNotifierProvider.notifier)
                                .startGame(
                                  game.mode,
                                  difficulty: game.botDifficulty,
                                ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}
