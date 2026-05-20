import 'package:flutter/material.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_spacing.dart';

/// Campo de formulário padronizado para telas de autenticação.
///
/// Inclui rótulo, ícone, validação e suporte a senha obscura.
class AuthFormField extends StatefulWidget {
  const AuthFormField({
    required this.label,
    required this.controller,
    super.key,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.prefixIcon,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;

  /// Se true, o campo esconde o texto e exibe botão de visibilidade.
  final bool isPassword;

  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final IconData? prefixIcon;

  @override
  State<AuthFormField> createState() => _AuthFormFieldState();
}

class _AuthFormFieldState extends State<AuthFormField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: widget.isPassword && _obscure,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle:
            const TextStyle(color: AppColors.textSecondary),
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, color: AppColors.textSecondary)
            : null,
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  _obscure ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          borderSide: const BorderSide(
            color: AppColors.boardLine,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Validadores reutilizáveis
// ---------------------------------------------------------------------------

/// Valida formato de email.
String? validateEmail(String? value) {
  if (value == null || value.isEmpty) return 'Email obrigatório';
  final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!emailRegex.hasMatch(value)) return 'Email inválido';
  return null;
}

/// Valida senha com mínimo de 8 caracteres.
String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Senha obrigatória';
  if (value.length < 8) return 'Mínimo de 8 caracteres';
  return null;
}

/// Valida username (não vazio, mínimo 3 chars).
String? validateUsername(String? value) {
  if (value == null || value.isEmpty) return 'Nome de usuário obrigatório';
  if (value.length < 3) return 'Mínimo de 3 caracteres';
  return null;
}
