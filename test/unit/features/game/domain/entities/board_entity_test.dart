import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/game/domain/entities/board_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

void main() {
  group('BoardEntity', () {
    group('hasWallBetween', () {
      test('deve retornar false em tabuleiro vazio', () {
        const board = BoardEntity();
        expect(
          board.hasWallBetween(
            const Position(col: 4, row: 4),
            const Position(col: 4, row: 5),
          ),
          isFalse,
        );
      });

      test('deve retornar true quando parede horizontal bloqueia', () {
        final board = BoardEntity(
          walls: [
            const WallEntity(
              position: Position(col: 3, row: 4),
              orientation: WallOrientation.horizontal,
              ownerId: 'p1',
            ),
          ],
        );
        // hWall(3,4) blocks (3,4)↔(3,5) and (4,4)↔(4,5)
        expect(
          board.hasWallBetween(
            const Position(col: 4, row: 4),
            const Position(col: 4, row: 5),
          ),
          isTrue,
        );
      });

      test('deve retornar true quando parede vertical bloqueia', () {
        final board = BoardEntity(
          walls: [
            const WallEntity(
              position: Position(col: 4, row: 3),
              orientation: WallOrientation.vertical,
              ownerId: 'p1',
            ),
          ],
        );
        // vWall(4,3) blocks (4,3)↔(5,3) and (4,4)↔(5,4)
        expect(
          board.hasWallBetween(
            const Position(col: 4, row: 4),
            const Position(col: 5, row: 4),
          ),
          isTrue,
        );
      });

      test('deve funcionar em ambas as direções', () {
        final board = BoardEntity(
          walls: [
            const WallEntity(
              position: Position(col: 3, row: 4),
              orientation: WallOrientation.horizontal,
              ownerId: 'p1',
            ),
          ],
        );
        expect(
          board.hasWallBetween(
            const Position(col: 4, row: 5),
            const Position(col: 4, row: 4),
          ),
          isTrue,
        );
      });
    });

    group('wouldOverlap', () {
      test('deve retornar false em tabuleiro vazio', () {
        const board = BoardEntity();
        expect(
          board.wouldOverlap(
            const WallPlacement(
              position: Position(col: 4, row: 4),
              orientation: WallOrientation.horizontal,
            ),
          ),
          isFalse,
        );
      });

      test('deve retornar true para mesma posição e orientação', () {
        final board = BoardEntity(
          walls: [
            const WallEntity(
              position: Position(col: 4, row: 4),
              orientation: WallOrientation.horizontal,
              ownerId: 'p1',
            ),
          ],
        );
        expect(
          board.wouldOverlap(
            const WallPlacement(
              position: Position(col: 4, row: 4),
              orientation: WallOrientation.horizontal,
            ),
          ),
          isTrue,
        );
      });

      test('deve retornar true para cruzamento', () {
        final board = BoardEntity(
          walls: [
            const WallEntity(
              position: Position(col: 4, row: 4),
              orientation: WallOrientation.horizontal,
              ownerId: 'p1',
            ),
          ],
        );
        expect(
          board.wouldOverlap(
            const WallPlacement(
              position: Position(col: 4, row: 4),
              orientation: WallOrientation.vertical,
            ),
          ),
          isTrue,
        );
      });

      test('deve retornar false para paredes distantes', () {
        final board = BoardEntity(
          walls: [
            const WallEntity(
              position: Position(col: 0, row: 0),
              orientation: WallOrientation.horizontal,
              ownerId: 'p1',
            ),
          ],
        );
        expect(
          board.wouldOverlap(
            const WallPlacement(
              position: Position(col: 7, row: 7),
              orientation: WallOrientation.horizontal,
            ),
          ),
          isFalse,
        );
      });
    });
  });
}
