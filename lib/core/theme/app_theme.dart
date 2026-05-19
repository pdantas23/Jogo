import 'package:flutter/material.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/theme/app_typography.dart';

/// Tema global do aplicativo.
abstract final class AppTheme {
  /// Tema escuro (padrão do Quoridor).
  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surface,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        error: AppColors.error,
      ),
      textTheme: const TextTheme(
        displayLarge: AppTypography.heading1,
        displayMedium: AppTypography.heading2,
        bodyMedium: AppTypography.body,
        labelMedium: AppTypography.label,
      ),
      useMaterial3: true,
    );
  }

  /// Tema claro — versão acessível.
  static ThemeData light() {
    return ThemeData(
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
      ),
      textTheme: const TextTheme(
        displayLarge: AppTypography.heading1,
        displayMedium: AppTypography.heading2,
        bodyMedium: AppTypography.body,
        labelMedium: AppTypography.label,
      ),
      useMaterial3: true,
    );
  }
}
