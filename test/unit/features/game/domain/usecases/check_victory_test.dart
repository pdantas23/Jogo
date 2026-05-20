import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/usecases/check_victory.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

void main() {
  late CheckVictory sut;

  setUp(() => sut = const CheckVictory());

  GameStateEntity stateWith({
    Position p1 = const Position(col: 4, row: 0),
    Position p2 = const Position(col: 4, row: 8),
  }) =>
      GameStateEntity(
        matchId: 'm1',
        mode: GameMode.offline,
        player1Id: 'p1',
        player2Id: 'p2',
        player1Position: p1,
        player2Position: p2,
        placedWalls: const [],
        player1WallsLeft: GameConstants.wallsPerPlayer2P,
        player2WallsLeft: GameConstants.wallsPerPlayer2P,
        currentTurnPlayerId: 'p1',
        status: GameStatus.active,
        player1TimeMsLeft: 300000,
        player2TimeMsLeft: 300000,
        moveCount: 0,
      );

  group('CheckVictory', () {
    test('deve retornar null quando ninguém venceu', () {
      expect(sut(stateWith()), isNull);
    });

    test('deve retornar P1 quando P1 está na linha 8', () {
      expect(
        sut(stateWith(p1: const Position(col: 4, row: 8))),
        'p1',
      );
    });

    test('deve retornar P1 quando P1 está na linha 8 col 0', () {
      expect(
        sut(stateWith(p1: const Position(col: 0, row: 8))),
        'p1',
      );
    });

    test('deve retornar P1 quando P1 está na linha 8 col 8', () {
      expect(
        sut(stateWith(p1: const Position(col: 8, row: 8))),
        'p1',
      );
    });

    test('deve retornar P2 quando P2 está na linha 0', () {
      expect(
        sut(stateWith(p2: const Position(col: 4, row: 0))),
        'p2',
      );
    });

    test('deve retornar P2 quando P2 está na linha 0 col 0', () {
      expect(
        sut(stateWith(p2: const Position(col: 0, row: 0))),
        'p2',
      );
    });

    test('deve retornar null para P1 na linha 7 (quase lá)', () {
      expect(
        sut(stateWith(p1: const Position(col: 4, row: 7))),
        isNull,
      );
    });

    test('deve retornar null para P2 na linha 1 (quase lá)', () {
      expect(
        sut(stateWith(p2: const Position(col: 4, row: 1))),
        isNull,
      );
    });
  });
}
