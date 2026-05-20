import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

part 'board_entity.freezed.dart';

/// Representação do tabuleiro 9×9 com paredes colocadas.
///
/// Encapsula consultas de adjacência e bloqueio por paredes.
/// O grid é implícito (sempre 9×9) — apenas paredes são armazenadas.
@freezed
abstract class BoardEntity with _$BoardEntity {
  const factory BoardEntity({
    @Default([]) List<WallEntity> walls,
  }) = _BoardEntity;

  const BoardEntity._();

  /// Verifica se existe parede bloqueando o movimento entre [a] e [b].
  ///
  /// [a] e [b] devem ser posições adjacentes no grid (distância Manhattan 1).
  bool hasWallBetween(Position a, Position b) {
    for (final wall in walls) {
      final edges = wall.placement.blockedEdges;
      for (final (p1, p2) in edges) {
        if ((p1 == a && p2 == b) || (p1 == b && p2 == a)) {
          return true;
        }
      }
    }
    return false;
  }

  /// Verifica se [placement] se sobrepõe a alguma parede existente.
  bool wouldOverlap(WallPlacement placement) {
    for (final wall in walls) {
      if (wall.placement.overlapsWith(placement)) {
        return true;
      }
    }
    return false;
  }
}
