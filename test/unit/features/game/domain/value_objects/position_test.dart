import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

void main() {
  group('Position', () {
    group('create', () {
      test('deve retornar Right para posição válida (0,0)', () {
        final result = Position.create(0, 0);
        expect(result, const Right<Failure, Position>(Position(col: 0, row: 0)));
      });

      test('deve retornar Right para posição válida (8,8)', () {
        final result = Position.create(8, 8);
        expect(result, const Right<Failure, Position>(Position(col: 8, row: 8)));
      });

      test('deve retornar Right para posição central (4,4)', () {
        final result = Position.create(4, 4);
        expect(result, const Right<Failure, Position>(Position(col: 4, row: 4)));
      });

      test('deve retornar Left para col negativa', () {
        final result = Position.create(-1, 4);
        expect(result, isA<Left<Failure, Position>>());
        result.fold(
          (f) => expect(f, isA<InvalidPositionFailure>()),
          (_) => fail('Esperava Left'),
        );
      });

      test('deve retornar Left para row negativa', () {
        final result = Position.create(4, -1);
        expect(result, isA<Left<Failure, Position>>());
      });

      test('deve retornar Left para col > 8', () {
        final result = Position.create(9, 4);
        expect(result, isA<Left<Failure, Position>>());
      });

      test('deve retornar Left para row > 8', () {
        final result = Position.create(4, 9);
        expect(result, isA<Left<Failure, Position>>());
      });
    });

    group('isValid', () {
      test('deve retornar true para posição dentro do tabuleiro', () {
        expect(const Position(col: 4, row: 4).isValid, isTrue);
      });

      test('deve retornar true para cantos', () {
        expect(const Position(col: 0, row: 0).isValid, isTrue);
        expect(const Position(col: 8, row: 8).isValid, isTrue);
      });
    });

    group('distanceTo', () {
      test('deve retornar 0 para mesma posição', () {
        const pos = Position(col: 4, row: 4);
        expect(pos.distanceTo(pos), 0.0);
      });

      test('deve retornar 1 para posição adjacente', () {
        const a = Position(col: 4, row: 4);
        const b = Position(col: 4, row: 5);
        expect(a.distanceTo(b), 1.0);
      });

      test('deve calcular distância diagonal corretamente', () {
        const a = Position(col: 0, row: 0);
        const b = Position(col: 3, row: 4);
        expect(a.distanceTo(b), 5.0); // 3-4-5 triangle
      });
    });

    group('manhattanTo', () {
      test('deve retornar 0 para mesma posição', () {
        const pos = Position(col: 4, row: 4);
        expect(pos.manhattanTo(pos), 0);
      });

      test('deve retornar 1 para adjacente', () {
        const a = Position(col: 4, row: 4);
        const b = Position(col: 5, row: 4);
        expect(a.manhattanTo(b), 1);
      });

      test('deve retornar soma dos deltas', () {
        const a = Position(col: 0, row: 0);
        const b = Position(col: 3, row: 4);
        expect(a.manhattanTo(b), 7);
      });
    });

    group('equality', () {
      test('deve ser igual para mesmas coordenadas', () {
        expect(
          const Position(col: 4, row: 4),
          const Position(col: 4, row: 4),
        );
      });

      test('deve ser diferente para coordenadas diferentes', () {
        expect(
          const Position(col: 4, row: 4),
          isNot(const Position(col: 4, row: 5)),
        );
      });
    });
  });
}
