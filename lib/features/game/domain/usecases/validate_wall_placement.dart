import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/core/utils/pathfinding.dart';
import 'package:quoridor/features/game/domain/entities/board_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

/// Parâmetros para [ValidateWallPlacement].
class ValidateWallPlacementParams {
  const ValidateWallPlacementParams({
    required this.placement,
    required this.existingWalls,
    required this.player1Position,
    required this.player2Position,
    required this.player1Id,
    required this.player2Id,
  });

  /// Parede proposta.
  final WallPlacement placement;

  /// Paredes já existentes no tabuleiro.
  final List<WallEntity> existingWalls;

  /// Posição atual do jogador 1.
  final Position player1Position;

  /// Posição atual do jogador 2.
  final Position player2Position;

  /// ID do jogador 1 (para construção do WallEntity temporário).
  final String player1Id;

  /// ID do jogador 2.
  final String player2Id;
}

/// Valida se uma parede pode ser colocada sem bloquear o caminho.
///
/// Verificações (em ordem):
///   1. Posição do slot dentro dos limites (0–7)
///   2. Sem sobreposição com paredes existentes
///   3. BFS: ambos os jogadores mantêm caminho até sua linha-alvo
///
/// Pré-condições: posições de jogadores são válidas.
/// Pós-condições:
///   - [Right(unit)] se a parede é válida
///   - [Left(InvalidWallPlacementFailure)] se posição inválida ou sobreposição
///   - [Left(WallBlocksPathFailure)] se BFS falha para algum jogador
class ValidateWallPlacement {
  const ValidateWallPlacement();

  /// Executa a validação completa.
  Either<Failure, Unit> call(ValidateWallPlacementParams params) {
    // 1. Posição do slot válida
    if (!params.placement.isValid) {
      return const Left(InvalidWallPlacementFailure());
    }

    // 2. Sem sobreposição
    final board = BoardEntity(walls: params.existingWalls);
    if (board.wouldOverlap(params.placement)) {
      return const Left(InvalidWallPlacementFailure());
    }

    // 3. BFS — adiciona parede temporária e verifica caminho para ambos
    final temporaryWall = WallEntity(
      position: params.placement.position,
      orientation: params.placement.orientation,
      ownerId: '', // dono irrelevante para validação
    );
    final wallsWithNew = [...params.existingWalls, temporaryWall];

    // Jogador 1 precisa alcançar linha 8
    final p1HasPath = Pathfinding.hasPath(
      params.player1Position,
      8,
      wallsWithNew,
    );
    if (!p1HasPath) return const Left(WallBlocksPathFailure());

    // Jogador 2 precisa alcançar linha 0
    final p2HasPath = Pathfinding.hasPath(
      params.player2Position,
      0,
      wallsWithNew,
    );
    if (!p2HasPath) return const Left(WallBlocksPathFailure());

    return const Right(unit);
  }
}
