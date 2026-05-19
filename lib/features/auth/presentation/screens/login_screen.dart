import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quoridor/core/constants/route_constants.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';
import 'package:quoridor/core/theme/app_typography.dart';
import 'package:quoridor/core/widgets/app_button.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_notifier.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';
import 'package:quoridor/features/auth/presentation/widgets/apple_sign_in_button.dart';
import 'package:quoridor/features/auth/presentation/widgets/auth_form_field.dart';
import 'package:quoridor/features/auth/presentation/widgets/google_sign_in_button.dart';

/// Tela de login para usuários que já possuem conta registrada.
///
/// Opções: email + senha, Google, Apple.
/// Não exibe opção anônima — anônimo é criado automaticamente na Splash.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitEmailPassword() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref
        .read(authNotifierProvider.notifier)
        .signInWithEmailPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  void _onSuccess() => context.go(RouteConstants.home);

  void _onError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authNotifierProvider, (_, next) {
      next.maybeWhen(
        success: (_) => _onSuccess(),
        error: (failure) => _onError(failure.message),
        orElse: () {},
      );
    });

    final isLoading = ref.watch(authNotifierProvider).maybeWhen(
          loading: () => true,
          orElse: () => false,
        );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          'Entrar',
          style: AppTypography.heading2.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.lg),
                AuthFormField(
                  key: const Key('login_email_field'),
                  label: 'Email',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                  prefixIcon: Icons.email_outlined,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthFormField(
                  key: const Key('login_password_field'),
                  label: 'Senha',
                  controller: _passwordController,
                  isPassword: true,
                  validator: validatePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submitEmailPassword(),
                  prefixIcon: Icons.lock_outline,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Entrar',
                  onPressed: isLoading ? null : _submitEmailPassword,
                  isLoading: isLoading,
                ),
                const SizedBox(height: AppSpacing.lg),
                _Divider(),
                const SizedBox(height: AppSpacing.lg),
                GoogleSignInButton(
                  onSuccess: _onSuccess,
                  onError: _onError,
                ),
                const SizedBox(height: AppSpacing.md),
                AppleSignInButton(
                  onSuccess: _onSuccess,
                  onError: _onError,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextButton(
                  onPressed: () =>
                      context.push(RouteConstants.authRegister),
                  child: const Text(
                    'Não tem conta? Cadastre-se',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: AppColors.boardLine),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
          ),
          child: Text(
            'ou',
            style: AppTypography.label.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const Expanded(
          child: Divider(color: AppColors.boardLine),
        ),
      ],
    );
  }
}
