import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:quoridor/core/constants/route_constants.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/widgets/app_button.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/matchmaking/presentation/providers/matchmaking_notifier.dart';
import 'package:quoridor/features/matchmaking/presentation/providers/matchmaking_provider.dart';

/// Tela de lobby — escolha de modo de jogo e salas privadas.
class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({super.key});

  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  final _roomCodeController = TextEditingController();

  @override
  void dispose() {
    _roomCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<MatchmakingState>(matchmakingNotifierProvider,
        (_, next) {
      next.maybeWhen(
        found: (match) {
          final route = match.mode == GameMode.ranked
              ? RouteConstants.gameRanked
              : RouteConstants.gameCasual;
          context.go(route);
        },
        error: (f) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(f.message)),
          );
        },
        orElse: () {},
      );
    });

    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quoridor'),
        backgroundColor: AppColors.surface,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              // Modos de jogo
              AppButton(
                label: 'Offline vs Bot',
                icon: const Icon(Icons.smart_toy, size: 20),
                onPressed: () =>
                    context.go(RouteConstants.gameOffline),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Casual',
                icon: const Icon(Icons.people, size: 20),
                onPressed: () => _joinQueue(GameMode.casual),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Ranked',
                icon: const Icon(Icons.emoji_events, size: 20),
                onPressed: () {
                  if (user?.canPlayRanked ?? false) {
                    _joinQueue(GameMode.ranked);
                  } else {
                    _showUpgradeDialog();
                  }
                },
                variant: AppButtonVariant.secondary,
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Sala privada
              Text(
                'Sala Privada',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _roomCodeController,
                      textCapitalization:
                          TextCapitalization.characters,
                      maxLength: 6,
                      decoration: InputDecoration(
                        hintText: 'Código',
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        letterSpacing: 4,
                        fontFamily: 'JetBrainsMono',
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppButton(
                    label: 'Entrar',
                    onPressed: _joinRoom,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Criar Sala',
                onPressed: _createRoom,
                variant: AppButtonVariant.ghost,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _joinQueue(GameMode mode) {
    unawaited(
      ref
          .read(matchmakingNotifierProvider.notifier)
          .joinQueue(mode),
    );
    context.go(RouteConstants.matchmaking);
  }

  void _joinRoom() {
    final code = _roomCodeController.text.trim();
    if (code.length < 6) return;
    unawaited(
      ref
          .read(matchmakingNotifierProvider.notifier)
          .joinPrivateRoom(code),
    );
  }

  void _createRoom() {
    unawaited(
      ref
          .read(matchmakingNotifierProvider.notifier)
          .createPrivateRoom(),
    );
  }

  void _showUpgradeDialog() {
    unawaited(showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Conta necessária'),
        content: const Text(
          'Para jogar ranked você precisa de uma conta registrada.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go(RouteConstants.authUpgrade);
            },
            child: const Text('Criar conta'),
          ),
        ],
      ),
    ));
  }
}
