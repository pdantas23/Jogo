import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/widgets/app_loading.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_notifier.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';

/// Botão padronizado de login com Google.
///
/// Exibe loading enquanto a operação está em progresso.
/// Chama [onSuccess] ao concluir, ou [onError] em caso de falha.
class GoogleSignInButton extends ConsumerWidget {
  const GoogleSignInButton({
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
      child: OutlinedButton(
        onPressed: isLoading
            ? null
            : () => ref
                .read(authNotifierProvider.notifier)
                .signInWithGoogle(),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.boardLine),
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.sm),
          ),
        ),
        child: isLoading
            ? const AppLoading(size: 20)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _GoogleIcon(),
                  const SizedBox(width: AppSpacing.sm),
                  const Text(
                    'Continuar com Google',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 20,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

/// Pintor simplificado do logo Google (4 cores).
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas
      ..drawArc(
        rect,
        -0.25,
        1.57,
        true,
        Paint()..color = const Color(0xFF4285F4),
      )
      ..drawArc(
        rect,
        3.40,
        1.57,
        true,
        Paint()..color = const Color(0xFFEA4335),
      )
      ..drawArc(
        rect,
        1.82,
        1.57,
        true,
        Paint()..color = const Color(0xFFFBBC05),
      )
      ..drawArc(
        rect,
        0.25,
        1.57,
        true,
        Paint()..color = const Color(0xFF34A853),
      )
      ..drawCircle(
        center,
        radius * 0.55,
        Paint()..color = AppColors.surface,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
