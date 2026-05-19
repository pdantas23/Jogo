import 'package:flutter/material.dart';
import 'package:quoridor/core/theme/app_colors.dart';

/// Indicador de carregamento centralizado.
///
/// Usar em qualquer operação assíncrona com duração > 200ms.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox.square(
        dimension: size,
        child: const CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 3,
        ),
      ),
    );
  }
}
