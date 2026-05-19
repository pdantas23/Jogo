import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/core/widgets/app_loading.dart';

/// Avatar circular com fallback para inicial do usuário.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.size,
    super.key,
    this.imageUrl,
    this.initial,
  });

  final double size;

  /// URL da imagem remota. Se null, exibe [initial].
  final String? imageUrl;

  /// Letra de fallback quando não há imagem.
  final String? initial;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: imageUrl != null
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => const AppLoading(size: 24),
                errorWidget: (context, url, error) =>
                    _Fallback(size, initial),
              )
            : _Fallback(size, initial),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback(this.size, this.initial);
  final double size;
  final String? initial;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: Text(
          initial?.substring(0, 1).toUpperCase() ?? '?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
