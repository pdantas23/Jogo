import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/widgets/app_error_view.dart';
import 'package:quoridor/core/widgets/app_loading.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';
import 'package:quoridor/features/ranking/domain/entities/ranking_entry_entity.dart';
import 'package:quoridor/features/ranking/presentation/providers/ranking_notifier.dart';
import 'package:quoridor/features/ranking/presentation/providers/ranking_provider.dart';

/// Tela de ranking / leaderboard.
class RankingScreen extends ConsumerStatefulWidget {
  const RankingScreen({super.key});

  @override
  ConsumerState<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends ConsumerState<RankingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref.read(rankingNotifierProvider.notifier).load(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final rankingState = ref.watch(rankingNotifierProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ranking'),
        backgroundColor: AppColors.surface,
      ),
      body: rankingState.when(
        initial: () => const AppLoading(),
        loading: () => const AppLoading(),
        error: (f) => AppErrorView(
          failure: f,
          onRetry: () =>
              ref.read(rankingNotifierProvider.notifier).load(),
        ),
        loaded: (entries, hasMore, myRank) {
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(rankingNotifierProvider.notifier).load(),
            child: CustomScrollView(
              slivers: [
                // Banner para anônimos
                if (user?.isAnonymous ?? true)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.all(AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.primary
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Faça login para aparecer no ranking',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                // Minha posição
                if (myRank != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Text(
                        'Sua posição: #$myRank',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),

                // Lista
                SliverList.builder(
                  itemCount: entries.length + (hasMore ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i >= entries.length) {
                      unawaited(
                        ref
                            .read(rankingNotifierProvider.notifier)
                            .loadMore(),
                      );
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    final entry = entries[i];
                    final isMe = entry.userId == user?.id;
                    return _RankingTile(
                      entry: entry,
                      isMe: isMe,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RankingTile extends StatelessWidget {
  const _RankingTile({
    required this.entry,
    required this.isMe,
  });

  final RankingEntryEntity entry;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isMe
            ? AppColors.primary.withValues(alpha: 0.1)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: isMe
            ? Border.all(color: AppColors.primary, width: 2)
            : null,
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(
            width: 40,
            child: Text(
              '#${entry.rank}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: entry.rank <= 3
                    ? AppColors.secondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          // Avatar placeholder
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            child: Text(
              (entry.username ?? '?')[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Username + record
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.username ?? 'Jogador',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${entry.wins}V ${entry.losses}D'
                  ' · ${(entry.winRate * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // ELO
          Text(
            '${entry.elo}',
            style: const TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
