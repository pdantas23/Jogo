import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/features/game/domain/entities/board_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

/// Parâmetros para [GetValidPawnMoves].
class GetValidPawnMovesParams {
  const GetValidPawnMovesParams({
    required this.currentPosition,
    required this.opponentPosition,
    required this.walls,
  });

  /// Posição atual do peão que quer se mover.
  final Position currentPosition;

  /// Posição do peão adversário.
  final Position opponentPosition;

  /// Paredes colocadas no tabuleiro.
  final List<WallEntity> walls;
}

/// Retorna todas as posições válidas para onde o peão pode se mover.
///
/// Cobre todos os casos das regras do Quoridor:
///   - Movimento básico (4 direções cardinais)
///   - Salto direto sobre adversário (mesma direção, célula além livre)
///   - Salto lateral (parede ou borda atrás do adversário → diagonal)
///
/// Pré-condições: [GetValidPawnMovesParams.currentPosition] é válida.
/// Pós-condições: retorna lista de [Position] válidas (pode ser vazia).
class GetValidPawnMoves {
  const GetValidPawnMoves();

  /// Direções cardinais: (dcol, drow).
  static const _directions = [
    (0, -1), // cima
    (0, 1), // baixo
    (-1, 0), // esquerda
    (1, 0), // direita
  ];

  /// Calcula e retorna a lista de posições válidas.
  List<Position> call(GetValidPawnMovesParams params) {
    final current = params.currentPosition;
    final opponent = params.opponentPosition;
    final board = BoardEntity(walls: params.walls);
    final validMoves = <Position>[];

    for (final (dc, dr) in _directions) {
      final adjCol = current.col + dc;
      final adjRow = current.row + dr;

      // Adjacente fora do tabuleiro → pular
      if (!_inBounds(adjCol, adjRow)) continue;

      final adj = Position(col: adjCol, row: adjRow);

      // Parede entre atual e adjacente → pular
      if (board.hasWallBetween(current, adj)) continue;

      // Adjacente vazia (sem adversário) → movimento básico
      if (adj != opponent) {
        validMoves.add(adj);
        continue;
      }

      // Adjacente tem adversário → tentar salto
      final beyondCol = adjCol + dc;
      final beyondRow = adjRow + dr;

      // Salto direto: célula além do adversário
      if (_inBounds(beyondCol, beyondRow)) {
        final beyond = Position(col: beyondCol, row: beyondRow);
        if (!board.hasWallBetween(adj, beyond)) {
          // Caminho livre → salto direto
          validMoves.add(beyond);
          continue;
        }
      }

      // Salto lateral: parede ou borda atrás do adversário
      // Tenta as duas direções perpendiculares
      for (final (pc, pr) in _perpendicular(dc, dr)) {
        final diagCol = adjCol + pc;
        final diagRow = adjRow + pr;

        if (!_inBounds(diagCol, diagRow)) continue;

        final diag = Position(col: diagCol, row: diagRow);
        if (!board.hasWallBetween(adj, diag)) {
          validMoves.add(diag);
        }
      }
    }

    return validMoves;
  }

  /// Retorna as 2 direções perpendiculares a (dc, dr).
  static List<(int, int)> _perpendicular(int dc, int dr) {
    if (dc == 0) {
      // Vertical → perpendiculares são horizontais
      return [(-1, 0), (1, 0)];
    }
    // Horizontal → perpendiculares são verticais
    return [(0, -1), (0, 1)];
  }

  static bool _inBounds(int col, int row) =>
      col >= 0 &&
      col < GameConstants.boardSize &&
      row >= 0 &&
      row < GameConstants.boardSize;
}
