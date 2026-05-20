import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

void main() {
  group('WallPlacement', () {
    group('isValid', () {
      test('deve ser válido para (0,0)', () {
        const wp = WallPlacement(
          position: Position(col: 0, row: 0),
          orientation: WallOrientation.horizontal,
        );
        expect(wp.isValid, isTrue);
      });

      test('deve ser válido para (7,7)', () {
        const wp = WallPlacement(
          position: Position(col: 7, row: 7),
          orientation: WallOrientation.vertical,
        );
        expect(wp.isValid, isTrue);
      });

      test('deve ser inválido para col 8', () {
        const wp = WallPlacement(
          position: Position(col: 8, row: 0),
          orientation: WallOrientation.horizontal,
        );
        expect(wp.isValid, isFalse);
      });

      test('deve ser inválido para row 8', () {
        const wp = WallPlacement(
          position: Position(col: 0, row: 8),
          orientation: WallOrientation.horizontal,
        );
        expect(wp.isValid, isFalse);
      });
    });

    group('blockedEdges', () {
      test('parede horizontal em (3,4) bloqueia 2 arestas verticais', () {
        const wp = WallPlacement(
          position: Position(col: 3, row: 4),
          orientation: WallOrientation.horizontal,
        );
        final edges = wp.blockedEdges;
        expect(edges.length, 2);
        expect(
          edges[0],
          (const Position(col: 3, row: 4), const Position(col: 3, row: 5)),
        );
        expect(
          edges[1],
          (const Position(col: 4, row: 4), const Position(col: 4, row: 5)),
        );
      });

      test('parede vertical em (3,4) bloqueia 2 arestas horizontais', () {
        const wp = WallPlacement(
          position: Position(col: 3, row: 4),
          orientation: WallOrientation.vertical,
        );
        final edges = wp.blockedEdges;
        expect(edges.length, 2);
        expect(
          edges[0],
          (const Position(col: 3, row: 4), const Position(col: 4, row: 4)),
        );
        expect(
          edges[1],
          (const Position(col: 3, row: 5), const Position(col: 4, row: 5)),
        );
      });

      test('parede horizontal em (0,0) bloqueia canto', () {
        const wp = WallPlacement(
          position: Position(col: 0, row: 0),
          orientation: WallOrientation.horizontal,
        );
        final edges = wp.blockedEdges;
        expect(
          edges[0],
          (const Position(col: 0, row: 0), const Position(col: 0, row: 1)),
        );
        expect(
          edges[1],
          (const Position(col: 1, row: 0), const Position(col: 1, row: 1)),
        );
      });
    });

    group('overlapsWith', () {
      test('mesma posição e orientação — sobrepõe', () {
        const a = WallPlacement(
          position: Position(col: 3, row: 4),
          orientation: WallOrientation.horizontal,
        );
        expect(a.overlapsWith(a), isTrue);
      });

      test('horizontal adjacente col+1 — sobrepõe', () {
        const a = WallPlacement(
          position: Position(col: 3, row: 4),
          orientation: WallOrientation.horizontal,
        );
        const b = WallPlacement(
          position: Position(col: 4, row: 4),
          orientation: WallOrientation.horizontal,
        );
        expect(a.overlapsWith(b), isTrue);
      });

      test('horizontal distância 2 — não sobrepõe', () {
        const a = WallPlacement(
          position: Position(col: 3, row: 4),
          orientation: WallOrientation.horizontal,
        );
        const b = WallPlacement(
          position: Position(col: 5, row: 4),
          orientation: WallOrientation.horizontal,
        );
        expect(a.overlapsWith(b), isFalse);
      });

      test('vertical adjacente row+1 — sobrepõe', () {
        const a = WallPlacement(
          position: Position(col: 3, row: 4),
          orientation: WallOrientation.vertical,
        );
        const b = WallPlacement(
          position: Position(col: 3, row: 5),
          orientation: WallOrientation.vertical,
        );
        expect(a.overlapsWith(b), isTrue);
      });

      test('cruzamento no mesmo ponto — sobrepõe', () {
        const h = WallPlacement(
          position: Position(col: 3, row: 4),
          orientation: WallOrientation.horizontal,
        );
        const v = WallPlacement(
          position: Position(col: 3, row: 4),
          orientation: WallOrientation.vertical,
        );
        expect(h.overlapsWith(v), isTrue);
      });

      test('orientações opostas em posições diferentes — não sobrepõe', () {
        const h = WallPlacement(
          position: Position(col: 3, row: 4),
          orientation: WallOrientation.horizontal,
        );
        const v = WallPlacement(
          position: Position(col: 5, row: 4),
          orientation: WallOrientation.vertical,
        );
        expect(h.overlapsWith(v), isFalse);
      });
    });
  });
}
