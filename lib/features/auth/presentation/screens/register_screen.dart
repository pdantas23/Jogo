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

/// Tela de cadastro via email + username + senha.
///
/// Converte a conta anônima existente em registrada via `upgradeWithEmail`.
/// O UUID é preservado — histórico de partidas mantido.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(authNotifierProvider.notifier).upgradeWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          username: _usernameController.text.trim(),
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
          'Criar conta',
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
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Crie sua conta para jogar ranked e salvar '
                  'seu progresso.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthFormField(
                  key: const Key('register_email_field'),
                  label: 'Email',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                  prefixIcon: Icons.email_outlined,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthFormField(
                  key: const Key('register_username_field'),
                  label: 'Nome de usuário',
                  controller: _usernameController,
                  validator: validateUsername,
                  prefixIcon: Icons.person_outline,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthFormField(
                  key: const Key('register_password_field'),
                  label: 'Senha',
                  controller: _passwordController,
                  isPassword: true,
                  validator: validatePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  prefixIcon: Icons.lock_outline,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Criar conta',
                  onPressed: isLoading ? null : _submit,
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
                  onPressed: () => context.pop(),
                  child: const Text(
                    'Já tem conta? Entrar',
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
