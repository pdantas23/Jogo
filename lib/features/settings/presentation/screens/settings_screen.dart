import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:quoridor/core/constants/route_constants.dart';
import 'package:quoridor/core/providers/core_providers.dart';
import 'package:quoridor/core/services/analytics_service.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';
import 'package:quoridor/features/settings/presentation/providers/settings_notifier.dart';

/// Tela de configurações.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Configurações'),
        backgroundColor: AppColors.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Preferências
          const _SectionHeader(title: 'Preferências'),
          _ToggleTile(
            title: 'Som',
            icon: Icons.volume_up,
            value: settings.soundEnabled,
            onChanged: (_) {
              unawaited(
                ref
                    .read(settingsNotifierProvider.notifier)
                    .toggleSound(),
              );
              _trackChange(ref, 'sound');
            },
          ),
          _ToggleTile(
            title: 'Vibração',
            icon: Icons.vibration,
            value: settings.hapticEnabled,
            onChanged: (_) {
              unawaited(
                ref
                    .read(settingsNotifierProvider.notifier)
                    .toggleHaptic(),
              );
              _trackChange(ref, 'haptic');
            },
          ),
          _ToggleTile(
            title: 'Tema escuro',
            icon: Icons.dark_mode,
            value: settings.darkTheme,
            onChanged: (_) {
              unawaited(
                ref
                    .read(settingsNotifierProvider.notifier)
                    .toggleTheme(),
              );
              _trackChange(ref, 'theme');
            },
          ),

          const SizedBox(height: AppSpacing.lg),

          // Conta
          const _SectionHeader(title: 'Conta'),
          if (user?.isAnonymous ?? true)
            ListTile(
              leading: const Icon(
                Icons.person_add,
                color: AppColors.primary,
              ),
              title: const Text(
                'Criar conta',
                style: TextStyle(color: AppColors.textPrimary),
              ),
              subtitle: const Text(
                'Salve seu progresso e jogue ranked',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              onTap: () =>
                  context.go(RouteConstants.authUpgrade),
            )
          else ...[
            ListTile(
              leading: const Icon(
                Icons.person,
                color: AppColors.primary,
              ),
              title: Text(
                user?.username ?? 'Jogador',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                user?.email ?? '',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: AppColors.error,
              ),
              title: const Text(
                'Sair',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                unawaited(
                  ref
                      .read(authNotifierProvider.notifier)
                      .signOut(),
                );
                context.go(RouteConstants.splash);
              },
            ),
          ],

          const SizedBox(height: AppSpacing.lg),

          // Sobre
          const _SectionHeader(title: 'Sobre'),
          const ListTile(
            leading: Icon(
              Icons.info_outline,
              color: AppColors.textSecondary,
            ),
            title: Text(
              'Quoridor Mobile v1.0.0',
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  void _trackChange(WidgetRef ref, String setting) {
    unawaited(
      ref.read(analyticsServiceProvider).track(
        AnalyticsEvent.settingsChanged,
        properties: {'setting': setting},
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.sm,
        bottom: AppSpacing.xs,
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.title,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.textSecondary),
      title: Text(
        title,
        style: const TextStyle(color: AppColors.textPrimary),
      ),
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppColors.primary,
    );
  }
}
