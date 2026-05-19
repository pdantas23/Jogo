import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/constants/game_constants.dart';

void main() {
  group('GameConstants', () {
    test('boardSize deve ser 9', () {
      expect(GameConstants.boardSize, 9);
    });

    test('wallsPerPlayer2P deve ser 10', () {
      expect(GameConstants.wallsPerPlayer2P, 10);
    });

    test('wallsPerPlayer4P deve ser 5', () {
      expect(GameConstants.wallsPerPlayer4P, 5);
    });

    test('defaultTimerSeconds deve ser 300', () {
      expect(GameConstants.defaultTimerSeconds, 300);
    });

    test('abandonTimeoutSeconds deve ser 60', () {
      expect(GameConstants.abandonTimeoutSeconds, 60);
    });

    test('cellSizeBase deve ser 56', () {
      expect(GameConstants.cellSizeBase, 56);
    });

    test('wallThickness deve ser 8', () {
      expect(GameConstants.wallThickness, 8);
    });

    test('gapSize deve ser igual a wallThickness', () {
      expect(GameConstants.gapSize, GameConstants.wallThickness);
    });

    test('wallLength deve ser cellSizeBase * 2 + wallThickness', () {
      expect(
        GameConstants.wallLength,
        GameConstants.cellSizeBase * 2 + GameConstants.wallThickness,
      );
    });

    test('boardSizeBase deve ser 568px (9×56 + 8×8)', () {
      const expected =
          GameConstants.cellSizeBase * GameConstants.boardSize +
          GameConstants.gapSize * (GameConstants.boardSize - 1);
      expect(GameConstants.boardSizeBase, expected);
      expect(GameConstants.boardSizeBase, 568);
    });
  });
}
