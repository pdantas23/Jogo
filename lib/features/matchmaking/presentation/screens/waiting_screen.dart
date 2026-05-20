import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:quoridor/core/constants/route_constants.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/widgets/app_button.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/matchmaking/presentation/providers/matchmaking_notifier.dart';
import 'package:quoridor/features/matchmaking/presentation/providers/matchmaking_provider.dart';

/// Tela de espera — buscando oponente na fila.
class WaitingScreen extends ConsumerWidget {
  const WaitingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mmState = ref.watch(matchmakingNotifierProvider);

    // Navegar ao encontrar match
    ref.listen<MatchmakingState>(matchmakingNotifierProvider,
        (_, next) {
      next.maybeWhen(
        found: (match) {
          final route = match.mode == GameMode.ranked
              ? RouteConstants.gameRanked
              : RouteConstants.gameCasual;
          context.go(route);
        },
        orElse: () {},
      );
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: mmState.maybeWhen(
            searching: (mode, elapsed) => _SearchingView(
              mode: mode,
              elapsed: elapsed,
              onCancel: () {
                unawaited(
                  ref
                      .read(matchmakingNotifierProvider.notifier)
                      .leaveQueue(),
                );
                context.go(RouteConstants.home);
              },
            ),
            roomCreated: (match, roomCode) => _RoomView(
              roomCode: roomCode,
              onCancel: () => context.go(RouteConstants.home),
            ),
            error: (f) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  f.message,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Voltar',
                  onPressed: () =>
                      context.go(RouteConstants.home),
                ),
              ],
            ),
            orElse: () => const CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }
}

class _SearchingView extends StatelessWidget {
  const _SearchingView({
    required this.mode,
    required this.elapsed,
    required this.onCancel,
  });

  final GameMode mode;
  final Duration elapsed;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final minutes =
        elapsed.inMinutes.toString().padLeft(2, '0');
    final seconds =
        (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    final modeLabel = mode == GameMode.ranked ? 'Ranked' : 'Casual';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pulsing indicator
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.8, end: 1.2),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
          builder: (_, value, child) => Transform.scale(
            scale: value,
            child: child,
          ),
          onEnd: () {},
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.2),
              border: Border.all(
                color: AppColors.primary,
                width: 3,
              ),
            ),
            child: const Icon(
              Icons.search,
              color: AppColors.primary,
              size: 36,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Buscando partida $modeLabel...',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '$minutes:$seconds',
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            color: AppColors.textSecondary,
            fontSize: 24,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'Cancelar',
          onPressed: onCancel,
          variant: AppButtonVariant.ghost,
        ),
      ],
    );
  }
}

class _RoomView extends StatelessWidget {
  const _RoomView({
    required this.roomCode,
    required this.onCancel,
  });

  final String roomCode;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.meeting_room,
          color: AppColors.primary,
          size: 48,
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text(
          'Sala criada!',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Compartilhe o código:',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          roomCode,
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            color: AppColors.primary,
            fontSize: 36,
            fontWeight: FontWeight.bold,
            letterSpacing: 8,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Expira em 10 minutos',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const CircularProgressIndicator(
          color: AppColors.primary,
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Aguardando oponente...',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'Cancelar',
          onPressed: onCancel,
          variant: AppButtonVariant.ghost,
        ),
      ],
    );
  }
}
