import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/utils/pathfinding.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';

void main() {
  group('Pathfinding.hasPath', () {
    // Helpers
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

    test('deve retornar true em tabuleiro vazio — P1 para linha 8', () {
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 0), 8, []),
        isTrue,
      );
    });

    test('deve retornar true em tabuleiro vazio — P2 para linha 0', () {
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 8), 0, []),
        isTrue,
      );
    });

    test('deve retornar true quando já está na linha-alvo', () {
      expect(
        Pathfinding.hasPath(const Position(col: 3, row: 8), 8, []),
        isTrue,
      );
    });

    test('deve retornar true com parede que não bloqueia caminho', () {
      final walls = [hWall(0, 0)];
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar true forçando desvio longo por parede horizontal', () {
      // Linha de paredes horizontais de col 0 a 6 na linha 4
      // Deixa gap em col 7
      final walls = List.generate(7, (i) => hWall(i, 4));
      expect(
        Pathfinding.hasPath(const Position(col: 0, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar true com parede em L', () {
      final walls = [
        hWall(3, 3),
        hWall(4, 3),
        vWall(5, 3),
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar true com paredes em zigzag', () {
      final walls = [
        hWall(0, 1),
        hWall(1, 1),
        hWall(2, 1),
        hWall(5, 2),
        hWall(6, 2),
        hWall(7, 2),
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar false — preso no canto superior esquerdo', () {
      // hWall(0,0) blocks down, vWall(0,0) blocks right → (0,0) trapped
      final walls = [
        hWall(0, 0),
        vWall(0, 0),
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 0, row: 0), 8, walls),
        isFalse,
      );
    });

    test('deve retornar false — preso no canto inferior direito', () {
      // hWall(7,7) blocks up from (8,8), vWall(7,7) blocks left from (8,8)
      final walls = [
        hWall(7, 7),
        vWall(7, 7),
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 8, row: 8), 0, walls),
        isFalse,
      );
    });

    test('deve retornar true com gap de 1 célula na linha completa', () {
      // Paredes horizontais na linha 4, colunas 0-6, gap em col 7
      final walls = List.generate(7, (i) => hWall(i, 4));
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar true — caminho existe por borda esquerda', () {
      // Bloqueia centro mas deixa borda livre
      final walls = [
        hWall(1, 2),
        hWall(2, 2),
        hWall(3, 2),
        hWall(4, 2),
        hWall(5, 2),
        hWall(6, 2),
        hWall(7, 2),
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 0, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar true — caminho existe por borda direita', () {
      final walls = [
        hWall(0, 2),
        hWall(1, 2),
        hWall(2, 2),
        hWall(3, 2),
        hWall(4, 2),
        hWall(5, 2),
        hWall(6, 2),
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 8, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar true — linha quase completa com gap no meio', () {
      // Horizontal walls block cols 0-3 and 5-7 at row 4
      // Gap at col 4 allows passage
      final walls = [
        hWall(0, 4),
        hWall(2, 4),
        hWall(5, 4),
        hWall(7, 4),
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar false — jogador encurralado por paredes', () {
      // Player at (0, 0), surrounded by walls
      // Wall blocking (0,0)→(0,1) and (1,0)→(1,1): horizontal at (0,0)
      // Wall blocking (0,0)→(1,0) and (0,1)→(1,1): vertical at (0,0)
      final walls = [
        hWall(0, 0), // blocks (0,0)→(0,1) and (1,0)→(1,1)
        vWall(0, 0), // blocks (0,0)→(1,0) and (0,1)→(1,1)
      ];
      // Player at (0,0): can't go right (vWall), can't go down (hWall)
      // Can't go left or up (board edge)
      // So player is trapped
      expect(
        Pathfinding.hasPath(const Position(col: 0, row: 0), 8, walls),
        isFalse,
      );
    });

    test('deve retornar false — jogador encurralado no canto direito', () {
      // Player at (8, 0), surrounded
      final walls = [
        hWall(7, 0), // blocks (7,0)→(7,1) and (8,0)→(8,1)
        vWall(7, 0), // blocks (7,0)→(8,0) and (7,1)→(8,1)
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 8, row: 0), 8, walls),
        isFalse,
      );
    });

    test('deve retornar false — jogador preso no meio com 4 paredes', () {
      // Player at (4, 4), trapped by 4 walls forming a box
      final walls = [
        hWall(3, 3), // blocks (3,3)→(3,4) and (4,3)→(4,4) — above
        hWall(3, 4), // blocks (3,4)→(3,5) and (4,4)→(4,5) — below
        vWall(3, 3), // blocks (3,3)→(4,3) and (3,4)→(4,4) — left
        vWall(4, 3), // blocks (4,3)→(5,3) and (4,4)→(5,4) — right
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 4), 8, walls),
        isFalse,
      );
    });

    test('deve retornar true com muitas paredes mas caminho existe', () {
      // Complex maze-like configuration
      final walls = [
        hWall(0, 1),
        hWall(2, 1),
        hWall(4, 1),
        hWall(6, 1),
        hWall(1, 3),
        hWall(3, 3),
        hWall(5, 3),
        hWall(7, 3),
        hWall(0, 5),
        hWall(2, 5),
        hWall(4, 5),
        hWall(6, 5),
        hWall(1, 7),
        hWall(3, 7),
        hWall(5, 7),
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar true com paredes verticais paralelas', () {
      final walls = [
        vWall(2, 0),
        vWall(2, 1),
        vWall(2, 2),
        vWall(2, 3),
        vWall(2, 4),
        vWall(2, 5),
        vWall(2, 6),
      ];
      // Path goes around via row 7-8 or row 0 at col 0-2
      expect(
        Pathfinding.hasPath(const Position(col: 0, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve lidar com paredes cruzadas (mesma posição, orientações opostas)',
        () {
      final walls = [
        hWall(4, 4),
        vWall(4, 4),
      ];
      expect(
        Pathfinding.hasPath(const Position(col: 4, row: 0), 8, walls),
        isTrue,
      );
    });

    test('deve retornar true — início na borda com paredes próximas', () {
      final walls = [
        hWall(0, 0),
        hWall(1, 0),
      ];
      // Start at (0, 0) can't go down, but can go right
      expect(
        Pathfinding.hasPath(const Position(col: 0, row: 0), 8, walls),
        isTrue,
      );
    });
  });
}
