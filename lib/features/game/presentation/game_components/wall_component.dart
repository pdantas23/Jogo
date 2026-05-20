import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';

/// Parede colocada no tabuleiro Flame.
///
/// Animação de colocação: scale 0→1 em 120ms com easeOutBack.
/// Borda iluminada (glow blur).
class WallComponent extends PositionComponent {
  WallComponent({
    required this.wallColor,
    required WallOrientation orientation,
    required int col,
    required int row,
    required double cellSize,
    required double gap,
  }) {
    _setup(orientation, col, row, cellSize, gap);
  }

  /// Cor da parede (wallPlayer1 ou wallPlayer2).
  final Color wallColor;

  late final Paint _fillPaint = Paint()
    ..color = wallColor.withValues(alpha: 0.85);
  late final Paint _glowPaint = Paint()
    ..color = wallColor.withValues(alpha: 0.5)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

  void _setup(
    WallOrientation orientation,
    int col,
    int row,
    double cellSize,
    double gap,
  ) {
    final unit = cellSize + gap;
    final wallLen = cellSize * 2 + gap;

    if (orientation == WallOrientation.horizontal) {
      size = Vector2(wallLen, gap);
      position = Vector2(col * unit, row * unit + cellSize);
    } else {
      size = Vector2(gap, wallLen);
      position = Vector2(col * unit + cellSize, row * unit);
    }

    // Animação de entrada
    scale = Vector2.zero();
    anchor = Anchor.center;
    // Ajusta posição para centro (já que anchor é center)
    position += size / 2;

    // ignore: discarded_futures, Flame add is fire-and-forget
    add(
      ScaleEffect.to(
        Vector2.all(1),
        EffectController(
          duration: 0.12,
          curve: Curves.easeOutBack,
        ),
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(
      -size.x / 2,
      -size.y / 2,
      size.x,
      size.y,
    );
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));

    canvas
      ..drawRRect(rrect, _glowPaint) // Glow
      ..drawRRect(rrect, _fillPaint); // Fill
  }
}

/// Partícula individual para efeito de colocação de parede.
class WallParticle extends PositionComponent {
  WallParticle({
    required this.color,
    required this.velocity,
  }) : super(size: Vector2.all(4)) {
    _lifetime = 0;
  }

  final Color color;
  final Vector2 velocity;
  static const _maxLifetime = 0.4; // 400ms
  double _lifetime = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _lifetime += dt;
    position += velocity * dt;
    if (_lifetime >= _maxLifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final opacity = (1 - _lifetime / _maxLifetime).clamp(0.0, 1.0);
    canvas.drawCircle(
      Offset.zero,
      2,
      Paint()..color = color.withValues(alpha: opacity),
    );
  }
}

/// Cria partículas de parede ao redor de uma posição.
List<WallParticle> createWallParticles(
  Vector2 center,
  Color color,
) {
  final rng = Random();
  return List.generate(6, (_) {
    final angle = rng.nextDouble() * 2 * pi;
    final speed = 50 + rng.nextDouble() * 80;
    return WallParticle(
      color: color,
      velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
    )..position = center.clone();
  });
}
