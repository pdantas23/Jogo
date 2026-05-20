import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/widgets/app_loading.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_notifier.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';

/// Botão padronizado de login com Apple.
///
/// Exibido apenas em plataformas iOS/macOS (Apple exige para App Store).
/// Chama [onSuccess] ao concluir, ou [onError] em caso de falha.
class AppleSignInButton extends ConsumerWidget {
  const AppleSignInButton({
    super.key,
    this.onSuccess,
    this.onError,
  });

  final VoidCallback? onSuccess;
  final void Function(String message)? onError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(authNotifierProvider).maybeWhen(
          loading: () => true,
          orElse: () => false,
        );

    ref.listen<AuthState>(authNotifierProvider, (_, next) {
      next.maybeWhen(
        success: (_) => onSuccess?.call(),
        error: (failure) => onError?.call(failure.message),
        orElse: () {},
      );
    });

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: isLoading
            ? null
            : () => ref
                .read(authNotifierProvider.notifier)
                .signInWithApple(),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.textPrimary,
          foregroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.sm),
          ),
        ),
        child: isLoading
            ? const AppLoading(size: 20)
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.apple, size: 20),
                  SizedBox(width: AppSpacing.sm),
                  Text('Continuar com Apple'),
                ],
              ),
      ),
    );
  }
}
