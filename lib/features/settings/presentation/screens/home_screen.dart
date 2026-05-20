import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:quoridor/core/constants/route_constants.dart';
import 'package:quoridor/core/providers/core_providers.dart';
import 'package:quoridor/core/services/analytics_service.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/widgets/app_button.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';

/// Tela principal após splash.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref
            .read(analyticsServiceProvider)
            .track(AnalyticsEvent.appOpen),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final isAnonymous = user?.isAnonymous ?? true;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const Spacer(),
              // Logo / Title
              const Text(
                'QUORIDOR',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // User info
              Text(
                isAnonymous
                    ? 'Jogador Anônimo'
                    : (user?.username ?? 'Jogador'),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                ),
              ),
              if (!isAnonymous && user != null)
                Text(
                  'ELO ${user.elo}',
                  style: const TextStyle(
                    fontFamily: 'JetBrainsMono',
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              const Spacer(),
              // Buttons
              AppButton(
                label: 'Jogar',
                icon: const Icon(Icons.play_arrow, size: 24),
                // → LobbyScreen via matchmaking
                onPressed: () =>
                    context.go(RouteConstants.matchmaking),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Ranking',
                icon: const Icon(
                  Icons.leaderboard,
                  size: 20,
                ),
                onPressed: () =>
                    context.go(RouteConstants.ranking),
                variant: AppButtonVariant.secondary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Configurações',
                icon: const Icon(Icons.settings, size: 20),
                onPressed: () =>
                    context.go(RouteConstants.settings),
                variant: AppButtonVariant.ghost,
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
