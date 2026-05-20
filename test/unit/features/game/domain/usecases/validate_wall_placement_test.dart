import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/usecases/validate_wall_placement.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

void main() {
  late ValidateWallPlacement sut;

  setUp(() => sut = const ValidateWallPlacement());

  WallEntity hWall(int col, int row) => WallEntity(
        position: Position(col: col, row: row),
        orientation: WallOrientation.horizontal,
        ownerId: 'p1',
      );

  WallEntity vWall(int col, int row) => WallEntity(
        position: Position(col: col, row: row),
        orientation: WallOrientation.vertical,
        ownerId: 'p1',
      );

  ValidateWallPlacementParams params({
    required WallPlacement placement,
    List<WallEntity> walls = const [],
    Position p1 = const Position(col: 4, row: 0),
    Position p2 = const Position(col: 4, row: 8),
  }) =>
      ValidateWallPlacementParams(
        placement: placement,
        existingWalls: walls,
        player1Position: p1,
        player2Position: p2,
        player1Id: 'p1',
        player2Id: 'p2',
      );

  group('ValidateWallPlacement', () {
    test('deve aceitar parede válida em tabuleiro vazio', () {
      final result = sut(
        params(
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.horizontal,
          ),
        ),
      );
      expect(result, const Right<Failure, Unit>(unit));
    });

    test('deve rejeitar posição fora do tabuleiro (col 8)', () {
      final result = sut(
        params(
          placement: const WallPlacement(
            position: Position(col: 8, row: 4),
            orientation: WallOrientation.horizontal,
          ),
        ),
      );
      expect(result, isA<Left<Failure, Unit>>());
      result.fold(
        (f) => expect(f, isA<InvalidWallPlacementFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve rejeitar sobreposição com parede existente', () {
      final result = sut(
        params(
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.horizontal,
          ),
          walls: [hWall(4, 4)],
        ),
      );
      expect(result, isA<Left<Failure, Unit>>());
      result.fold(
        (f) => expect(f, isA<InvalidWallPlacementFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve rejeitar sobreposição parcial (adjacente mesma orientação)', () {
      final result = sut(
        params(
          placement: const WallPlacement(
            position: Position(col: 5, row: 4),
            orientation: WallOrientation.horizontal,
          ),
          walls: [hWall(4, 4)],
        ),
      );
      expect(result, isA<Left<Failure, Unit>>());
    });

    test('deve rejeitar cruzamento (mesma posição, orientação oposta)', () {
      final result = sut(
        params(
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.vertical,
          ),
          walls: [hWall(4, 4)],
        ),
      );
      expect(result, isA<Left<Failure, Unit>>());
    });

    test('deve aceitar paredes não-sobrepostas', () {
      final result = sut(
        params(
          placement: const WallPlacement(
            position: Position(col: 6, row: 4),
            orientation: WallOrientation.horizontal,
          ),
          walls: [hWall(4, 4)],
        ),
      );
      expect(result, const Right<Failure, Unit>(unit));
    });

    test('deve rejeitar parede que bloqueia P1 completamente', () {
      // P1 at (4,4), trapped by 3 existing walls + 1 proposed
      // hWall(3,3) blocks up, hWall(3,4) blocks down, vWall(3,3) blocks left
      // Proposed vWall(4,3) blocks right → P1 trapped
      final result = sut(
        params(
          placement: const WallPlacement(
            position: Position(col: 4, row: 3),
            orientation: WallOrientation.vertical,
          ),
          walls: [hWall(3, 3), hWall(3, 4), vWall(3, 3)],
          p1: const Position(col: 4, row: 4),
          p2: const Position(col: 4, row: 8),
        ),
      );
      expect(result, isA<Left<Failure, Unit>>());
      result.fold(
        (f) => expect(f, isA<WallBlocksPathFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve rejeitar parede que bloqueia P2 completamente', () {
      // P2 at (4,4), trapped by 3 existing walls + 1 proposed
      final result = sut(
        params(
          placement: const WallPlacement(
            position: Position(col: 4, row: 3),
            orientation: WallOrientation.vertical,
          ),
          walls: [hWall(3, 3), hWall(3, 4), vWall(3, 3)],
          p1: const Position(col: 4, row: 0),
          p2: const Position(col: 4, row: 4),
        ),
      );
      expect(result, isA<Left<Failure, Unit>>());
      result.fold(
        (f) => expect(f, isA<WallBlocksPathFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve aceitar parede que força desvio mas não bloqueia', () {
      // Non-overlapping walls at cols 0, 2, 4 + proposed at 6
      final walls = [hWall(0, 4), hWall(2, 4), hWall(4, 4)];
      final result = sut(
        params(
          placement: const WallPlacement(
            position: Position(col: 6, row: 4),
            orientation: WallOrientation.horizontal,
          ),
          walls: walls,
        ),
      );
      // Col 8 still open → path exists
      expect(result, const Right<Failure, Unit>(unit));
    });
  });
}
