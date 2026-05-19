import 'package:flutter/material.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/widgets/app_button.dart';

/// Tela/widget de erro padronizado.
///
/// Nunca exibe tela em branco — sempre um estado ilustrado com opção de retry.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    required this.failure,
    super.key,
    this.onRetry,
  });

  /// Cria um [AppErrorView] para erros desconhecidos.
  const AppErrorView.unknown({super.key})
      : failure = const ServerFailure('Algo deu errado'),
        onRetry = null;

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 56),
            const SizedBox(height: AppSpacing.md),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: 'Tentar novamente', onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
