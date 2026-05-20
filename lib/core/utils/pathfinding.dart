import 'dart:collection';

import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

/// BFS para validação anti-bloqueio de parede.
///
/// Grafo: 9×9 nós (posições do tabuleiro).
/// Arestas: 4 direções cardinais, bloqueadas por paredes.
/// Complexidade: O(81) por chamada — aceitável no client.
abstract final class Pathfinding {
  /// Direções cardinais: (dcol, drow).
  static const _directions = [
    (0, -1), // cima
    (0, 1), // baixo
    (-1, 0), // esquerda
    (1, 0), // direita
  ];

  /// Verifica se existe caminho de [start] até qualquer posição em [targetRow].
  ///
  /// [walls] inclui todas as paredes existentes (e opcionalmente a proposta).
  /// Retorna `true` se existe pelo menos um caminho válido.
  static bool hasPath(
    Position start,
    int targetRow,
    List<WallEntity> walls,
  ) {
    final blocked = _buildBlockedEdges(walls);
    final visited = <int>{};
    final queue = Queue<Position>()..add(start);
    visited.add(_posKey(start.col, start.row));

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();

      if (current.row == targetRow) return true;

      for (final (dc, dr) in _directions) {
        final nc = current.col + dc;
        final nr = current.row + dr;

        if (nc < 0 ||
            nc >= GameConstants.boardSize ||
            nr < 0 ||
            nr >= GameConstants.boardSize) {
          continue;
        }

        final key = _posKey(nc, nr);
        if (visited.contains(key)) continue;

        final edgeKey = _canonicalEdge(current.col, current.row, nc, nr);
        if (blocked.contains(edgeKey)) continue;

        visited.add(key);
        queue.add(Position(col: nc, row: nr));
      }
    }

    return false;
  }

  /// Retorna o comprimento do caminho mais curto de [start] até [targetRow].
  ///
  /// Retorna `null` se não existe caminho.
  static int? shortestPathLength(
    Position start,
    int targetRow,
    List<WallEntity> walls,
  ) {
    if (start.row == targetRow) return 0;

    final blocked = _buildBlockedEdges(walls);
    final visited = <int>{};
    final queue = Queue<(int, int, int)>() // col, row, distance
      ..add((start.col, start.row, 0));
    visited.add(_posKey(start.col, start.row));

    while (queue.isNotEmpty) {
      final (col, row, dist) = queue.removeFirst();

      for (final (dc, dr) in _directions) {
        final nc = col + dc;
        final nr = row + dr;

        if (nc < 0 ||
            nc >= GameConstants.boardSize ||
            nr < 0 ||
            nr >= GameConstants.boardSize) {
          continue;
        }

        final key = _posKey(nc, nr);
        if (visited.contains(key)) continue;

        final edgeKey = _canonicalEdge(col, row, nc, nr);
        if (blocked.contains(edgeKey)) continue;

        if (nr == targetRow) return dist + 1;

        visited.add(key);
        queue.add((nc, nr, dist + 1));
      }
    }

    return null;
  }

  /// Constrói o conjunto de arestas bloqueadas a partir da lista de paredes.
  static Set<int> _buildBlockedEdges(List<WallEntity> walls) {
    final blocked = <int>{};
    for (final wall in walls) {
      final edges = wall.placement.blockedEdges;
      for (final (a, b) in edges) {
        blocked.add(_canonicalEdge(a.col, a.row, b.col, b.row));
      }
    }
    return blocked;
  }

  /// Codifica uma aresta como int único (independente da ordem dos vértices).
  ///
  /// Cada coordenada ocupa 4 bits → 16 bits por aresta.
  /// Normaliza para que o vértice "menor" venha primeiro.
  static int _canonicalEdge(int c1, int r1, int c2, int r2) {
    if (c1 < c2 || (c1 == c2 && r1 < r2)) {
      return (c1 << 12) | (r1 << 8) | (c2 << 4) | r2;
    }
    return (c2 << 12) | (r2 << 8) | (c1 << 4) | r1;
  }

  /// Codifica uma posição como int único.
  static int _posKey(int col, int row) => col * GameConstants.boardSize + row;
}
