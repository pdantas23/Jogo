import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';

void main() {
  late GetValidPawnMoves sut;

  setUp(() => sut = const GetValidPawnMoves());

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

  group('GetValidPawnMoves', () {
    group('movimento básico (sem adversário, sem paredes)', () {
      test('deve retornar 4 movimentos no centro do tabuleiro', () {
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 4, row: 4),
            opponentPosition: Position(col: 0, row: 0),
            walls: [],
          ),
        );
        expect(moves.length, 4);
        expect(moves, contains(const Position(col: 4, row: 3)));
        expect(moves, contains(const Position(col: 4, row: 5)));
        expect(moves, contains(const Position(col: 3, row: 4)));
        expect(moves, contains(const Position(col: 5, row: 4)));
      });

      test('deve retornar 2 movimentos no canto (0,0)', () {
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 0, row: 0),
            opponentPosition: Position(col: 8, row: 8),
            walls: [],
          ),
        );
        expect(moves.length, 2);
        expect(moves, contains(const Position(col: 1, row: 0)));
        expect(moves, contains(const Position(col: 0, row: 1)));
      });

      test('deve retornar 3 movimentos na borda (4,0)', () {
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 4, row: 0),
            opponentPosition: Position(col: 4, row: 8),
            walls: [],
          ),
        );
        expect(moves.length, 3);
        expect(moves, contains(const Position(col: 3, row: 0)));
        expect(moves, contains(const Position(col: 5, row: 0)));
        expect(moves, contains(const Position(col: 4, row: 1)));
      });
    });

    group('paredes bloqueiam movimento básico', () {
      test('parede horizontal acima bloqueia movimento para baixo', () {
        // hWall(3,4) blocks (3,4)↔(3,5) and (4,4)↔(4,5)
        // Player at (4,4): can't go to (4,5)
        final moves = sut(
          GetValidPawnMovesParams(
            currentPosition: const Position(col: 4, row: 4),
            opponentPosition: const Position(col: 0, row: 0),
            walls: [hWall(3, 4)],
          ),
        );
        expect(moves, isNot(contains(const Position(col: 4, row: 5))));
        expect(moves, contains(const Position(col: 4, row: 3)));
      });

      test('parede vertical bloqueia movimento lateral', () {
        // vWall(4,3) blocks (4,3)↔(5,3) and (4,4)↔(5,4)
        // Player at (4,4): can't go to (5,4)
        final moves = sut(
          GetValidPawnMovesParams(
            currentPosition: const Position(col: 4, row: 4),
            opponentPosition: const Position(col: 0, row: 0),
            walls: [vWall(4, 3)],
          ),
        );
        expect(moves, isNot(contains(const Position(col: 5, row: 4))));
        expect(moves, contains(const Position(col: 3, row: 4)));
      });
    });

    group('salto direto sobre adversário', () {
      test('deve saltar diretamente sobre adversário — direção baixo', () {
        // Player at (4,4), opponent at (4,5), no walls
        // Can jump to (4,6)
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 4, row: 4),
            opponentPosition: Position(col: 4, row: 5),
            walls: [],
          ),
        );
        expect(moves, contains(const Position(col: 4, row: 6)));
        expect(moves, isNot(contains(const Position(col: 4, row: 5))));
      });

      test('deve saltar diretamente sobre adversário — direção cima', () {
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 4, row: 4),
            opponentPosition: Position(col: 4, row: 3),
            walls: [],
          ),
        );
        expect(moves, contains(const Position(col: 4, row: 2)));
        expect(moves, isNot(contains(const Position(col: 4, row: 3))));
      });

      test('deve saltar diretamente sobre adversário — direção direita', () {
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 4, row: 4),
            opponentPosition: Position(col: 5, row: 4),
            walls: [],
          ),
        );
        expect(moves, contains(const Position(col: 6, row: 4)));
        expect(moves, isNot(contains(const Position(col: 5, row: 4))));
      });

      test('deve saltar diretamente sobre adversário — direção esquerda', () {
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 4, row: 4),
            opponentPosition: Position(col: 3, row: 4),
            walls: [],
          ),
        );
        expect(moves, contains(const Position(col: 2, row: 4)));
        expect(moves, isNot(contains(const Position(col: 3, row: 4))));
      });
    });

    group('salto lateral — parede atrás do adversário', () {
      test('deve saltar lateral quando parede atrás do adversário — vertical',
          () {
        // Player at (4,4), opponent at (4,5)
        // Wall blocking (4,5)↔(4,6): hWall(3,5) or hWall(4,5)
        // hWall(3,5) blocks (3,5)↔(3,6) and (4,5)↔(4,6) ✓
        // Can't jump straight → lateral to (3,5) and (5,5)
        final moves = sut(
          GetValidPawnMovesParams(
            currentPosition: const Position(col: 4, row: 4),
            opponentPosition: const Position(col: 4, row: 5),
            walls: [hWall(3, 5)],
          ),
        );
        expect(moves, isNot(contains(const Position(col: 4, row: 6))));
        expect(moves, contains(const Position(col: 3, row: 5)));
        expect(moves, contains(const Position(col: 5, row: 5)));
      });

      test(
          'deve saltar lateral quando parede atrás — bloqueia um lateral também',
          () {
        // Player at (4,4), opponent at (4,5)
        // Wall behind: hWall(3,5) blocks straight jump
        // Wall lateral: vWall(4,4) blocks (4,4)↔(5,4) and (4,5)↔(5,5)
        // Can only jump to (3,5), not (5,5)
        final moves = sut(
          GetValidPawnMovesParams(
            currentPosition: const Position(col: 4, row: 4),
            opponentPosition: const Position(col: 4, row: 5),
            walls: [hWall(3, 5), vWall(4, 4)],
          ),
        );
        expect(moves, contains(const Position(col: 3, row: 5)));
        expect(moves, isNot(contains(const Position(col: 5, row: 5))));
      });

      test('deve saltar lateral quando parede atrás — horizontal', () {
        // Player at (4,4), opponent at (5,4)
        // Wall blocking (5,4)↔(6,4): vWall(5,3) blocks (5,3)↔(6,3) and
        //   (5,4)↔(6,4) ✓
        // Lateral: (5,3) and (5,5)
        final moves = sut(
          GetValidPawnMovesParams(
            currentPosition: const Position(col: 4, row: 4),
            opponentPosition: const Position(col: 5, row: 4),
            walls: [vWall(5, 3)],
          ),
        );
        expect(moves, isNot(contains(const Position(col: 6, row: 4))));
        expect(moves, contains(const Position(col: 5, row: 3)));
        expect(moves, contains(const Position(col: 5, row: 5)));
      });
    });

    group('salto lateral — borda atrás do adversário', () {
      test('deve saltar lateral quando adversário na borda inferior', () {
        // Player at (4,7), opponent at (4,8)
        // Beyond (4,9) is out of bounds
        // Lateral: (3,8) and (5,8)
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 4, row: 7),
            opponentPosition: Position(col: 4, row: 8),
            walls: [],
          ),
        );
        expect(moves, contains(const Position(col: 3, row: 8)));
        expect(moves, contains(const Position(col: 5, row: 8)));
        expect(moves, isNot(contains(const Position(col: 4, row: 8))));
      });

      test('deve saltar lateral quando adversário na borda superior', () {
        // Player at (4,1), opponent at (4,0)
        // Beyond (4,-1) is out of bounds
        // Lateral: (3,0) and (5,0)
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 4, row: 1),
            opponentPosition: Position(col: 4, row: 0),
            walls: [],
          ),
        );
        expect(moves, contains(const Position(col: 3, row: 0)));
        expect(moves, contains(const Position(col: 5, row: 0)));
      });

      test('deve saltar lateral quando adversário na borda direita', () {
        // Player at (7,4), opponent at (8,4)
        // Beyond (9,4) is out of bounds
        // Lateral: (8,3) and (8,5)
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 7, row: 4),
            opponentPosition: Position(col: 8, row: 4),
            walls: [],
          ),
        );
        expect(moves, contains(const Position(col: 8, row: 3)));
        expect(moves, contains(const Position(col: 8, row: 5)));
      });

      test('deve saltar lateral quando adversário na borda esquerda', () {
        // Player at (1,4), opponent at (0,4)
        // Beyond (-1,4) is out of bounds
        // Lateral: (0,3) and (0,5)
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 1, row: 4),
            opponentPosition: Position(col: 0, row: 4),
            walls: [],
          ),
        );
        expect(moves, contains(const Position(col: 0, row: 3)));
        expect(moves, contains(const Position(col: 0, row: 5)));
      });

      test('adversário no canto — lateral limitado por borda', () {
        // Player at (1,0), opponent at (0,0)
        // Beyond (-1,0) out of bounds → lateral
        // Lateral (0,-1) out of bounds, (0,1) valid
        final moves = sut(
          const GetValidPawnMovesParams(
            currentPosition: Position(col: 1, row: 0),
            opponentPosition: Position(col: 0, row: 0),
            walls: [],
          ),
        );
        expect(moves, contains(const Position(col: 0, row: 1)));
        // (0,-1) is out of bounds, so only one lateral
        expect(
          moves.where((p) => p.col == 0).length,
          1,
        );
      });
    });

    group('caso combinado — paredes + salto', () {
      test('parede entre jogador e adjacente impede qualquer salto', () {
        // Player at (4,4), opponent at (4,5)
        // Wall between (4,4) and (4,5): hWall(3,4)
        // Can't reach opponent → no jump possible
        final moves = sut(
          GetValidPawnMovesParams(
            currentPosition: const Position(col: 4, row: 4),
            opponentPosition: const Position(col: 4, row: 5),
            walls: [hWall(3, 4)],
          ),
        );
        expect(moves, isNot(contains(const Position(col: 4, row: 5))));
        expect(moves, isNot(contains(const Position(col: 4, row: 6))));
        expect(moves, isNot(contains(const Position(col: 3, row: 5))));
        expect(moves, isNot(contains(const Position(col: 5, row: 5))));
      });
    });
  });
}
