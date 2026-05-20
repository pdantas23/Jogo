import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';

part 'wall_placement.freezed.dart';

/// Representa a posição e orientação de uma parede a ser colocada.
///
/// A [position] indica o canto superior-esquerdo do slot de parede (0–7).
/// Cada parede cobre 2 células adjacentes.
///
/// Invariantes:
///   - `position.col` e `position.row` devem estar entre 0 e 7
///   - Uma parede horizontal em (c, r) bloqueia:
///     (c,r)↔(c,r+1) e (c+1,r)↔(c+1,r+1)
///   - Uma parede vertical em (c, r) bloqueia:
///     (c,r)↔(c+1,r) e (c,r+1)↔(c+1,r+1)
@freezed
abstract class WallPlacement with _$WallPlacement {
  const factory WallPlacement({
    required Position position,
    required WallOrientation orientation,
  }) = _WallPlacement;

  const WallPlacement._();

  /// Verifica se a posição do slot de parede é válida (0–7).
  bool get isValid =>
      position.col >= 0 &&
      position.col <= 7 &&
      position.row >= 0 &&
      position.row <= 7;

  /// Retorna as 2 arestas (pares de posições) bloqueadas por esta parede.
  ///
  /// Cada aresta é um par `(a, b)` indicando que o movimento entre
  /// as duas posições está bloqueado.
  List<(Position, Position)> get blockedEdges {
    final c = position.col;
    final r = position.row;

    return switch (orientation) {
      WallOrientation.horizontal => [
          (Position(col: c, row: r), Position(col: c, row: r + 1)),
          (Position(col: c + 1, row: r), Position(col: c + 1, row: r + 1)),
        ],
      WallOrientation.vertical => [
          (Position(col: c, row: r), Position(col: c + 1, row: r)),
          (Position(col: c, row: r + 1), Position(col: c + 1, row: r + 1)),
        ],
    };
  }

  /// Verifica se esta parede se sobrepõe a [other].
  ///
  /// Duas paredes se sobrepõem se:
  ///   - Mesma orientação e posições se sobrepõem fisicamente
  ///   - Orientações opostas e se cruzam no centro
  bool overlapsWith(WallPlacement other) {
    if (orientation == other.orientation) {
      // Mesma orientação: sobrepõem se distância no eixo principal < 2
      return switch (orientation) {
        WallOrientation.horizontal =>
          position.row == other.position.row &&
              (position.col - other.position.col).abs() < 2,
        WallOrientation.vertical =>
          position.col == other.position.col &&
              (position.row - other.position.row).abs() < 2,
      };
    }
    // Orientações opostas: cruzam se na mesma posição
    return position == other.position;
  }
}
