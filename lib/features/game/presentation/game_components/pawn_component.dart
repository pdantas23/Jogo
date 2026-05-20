import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

/// Peão visual no tabuleiro Flame.
///
/// Forma elíptica com gradiente radial, sombra projetada e brilho.
/// Animação de movimento via [MoveEffect] — nunca recriado, apenas
/// reposicionado com [moveTo].
class PawnComponent extends PositionComponent {
  PawnComponent({
    required this.color,
    required double cellSize,
    required double gap,
  })  : _cellSize = cellSize,
        _gap = gap {
    final w = cellSize * 0.7;
    final h = cellSize * 0.8;
    size = Vector2(w, h);
    anchor = Anchor.center;
  }

  /// Cor do jogador (player1Color ou player2Color).
  final Color color;
  double _cellSize;
  double _gap;

  // Paints cacheados
  late final Paint _shadowPaint = Paint()
    ..color = Colors.black.withValues(alpha: 0.4)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
  late final Paint _glowPaint = Paint()..color = Colors.white24;

  /// Move o peão para a posição do tabuleiro com animação.
  void moveTo(int col, int row, {bool animate = true}) {
    final target = _cellCenter(col, row);

    if (!animate || position == Vector2.zero()) {
      position = target;
      return;
    }

    // Remove efeitos anteriores
    children.whereType<MoveEffect>().forEach(remove);

    // ignore: discarded_futures, Flame add is fire-and-forget
    add(
      MoveEffect.to(
        target,
        EffectController(
          duration: 0.15,
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  /// Atualiza dimensões quando o tabuleiro redimensiona.
  void updateLayout(double cellSize, double gap) {
    _cellSize = cellSize;
    _gap = gap;
    final w = cellSize * 0.7;
    final h = cellSize * 0.8;
    size = Vector2(w, h);
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final rx = size.x / 2;
    final ry = size.y / 2;

    final gradient = ui.Gradient.radial(
      Offset(cx - rx * 0.3, cy - ry * 0.3),
      rx * 1.5,
      [
        Color.lerp(Colors.white, color, 0.5)!,
        color,
        Color.lerp(Colors.black, color, 0.5)!,
      ],
      [0.0, 0.5, 1.0],
    );

    canvas
      // Sombra
      ..drawOval(
        Rect.fromCenter(
          center: Offset(cx + 2, cy + 4),
          width: rx * 2,
          height: ry * 2,
        ),
        _shadowPaint,
      )
      // Gradiente radial
      ..drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: rx * 2,
          height: ry * 2,
        ),
        Paint()..shader = gradient,
      )
      // Brilho
      ..drawOval(
        Rect.fromCenter(
          center: Offset(cx - rx * 0.2, cy - ry * 0.25),
          width: rx * 0.6,
          height: ry * 0.5,
        ),
        _glowPaint,
      );
  }

  Vector2 _cellCenter(int col, int row) {
    final unit = _cellSize + _gap;
    return Vector2(col * unit + _cellSize / 2, row * unit + _cellSize / 2);
  }
}
