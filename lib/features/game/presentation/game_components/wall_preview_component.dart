import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'package:quoridor/core/theme/app_colors.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';

/// Preview fantasma de parede (visível em modo placeWall).
///
/// Opacidade 40% verde quando válida, 40% vermelho quando inválida.
/// Borda tracejada.
class WallPreviewComponent extends PositionComponent {
  WallPreviewComponent() {
    _visible = false;
  }

  bool _visible = false;
  bool _isValid = true;

  final Paint _validPaint = Paint()
    ..color = AppColors.success.withValues(alpha: 0.4);
  final Paint _invalidPaint = Paint()
    ..color = AppColors.error.withValues(alpha: 0.4);
  final Paint _borderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  /// Atualiza posição e visibilidade do preview.
  void updatePreview({
    required bool visible,
    required bool isValid,
    required double cellSize,
    required double gap,
    WallOrientation orientation = WallOrientation.horizontal,
    int col = 0,
    int row = 0,
  }) {
    _visible = visible;
    _isValid = isValid;

    if (!visible) return;

    final unit = cellSize + gap;
    final wallLen = cellSize * 2 + gap;

    if (orientation == WallOrientation.horizontal) {
      size = Vector2(wallLen, gap);
      position = Vector2(col * unit, row * unit + cellSize);
    } else {
      size = Vector2(gap, wallLen);
      position = Vector2(col * unit + cellSize, row * unit);
    }
  }

  @override
  void render(Canvas canvas) {
    if (!_visible) return;

    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));

    // Fill
    canvas.drawRRect(rrect, _isValid ? _validPaint : _invalidPaint);

    // Dashed border
    _borderPaint.color = (_isValid ? AppColors.success : AppColors.error)
        .withValues(alpha: 0.6);
    canvas.drawRRect(rrect, _borderPaint);
  }
}
