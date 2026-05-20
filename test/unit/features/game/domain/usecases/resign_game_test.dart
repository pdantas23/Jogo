import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/usecases/resign_game.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

void main() {
  late ResignGame sut;

  setUp(() => sut = const ResignGame());

  GameStateEntity baseState({
    GameStatus status = GameStatus.active,
  }) =>
      GameStateEntity(
        matchId: 'm1',
        mode: GameMode.offline,
        player1Id: 'p1',
        player2Id: 'p2',
        player1Position: const Position(col: 4, row: 0),
        player2Position: const Position(col: 4, row: 8),
        placedWalls: const [],
        player1WallsLeft: GameConstants.wallsPerPlayer2P,
        player2WallsLeft: GameConstants.wallsPerPlayer2P,
        currentTurnPlayerId: 'p1',
        status: status,
        player1TimeMsLeft: 300000,
        player2TimeMsLeft: 300000,
        moveCount: 0,
      );

  group('ResignGame', () {
    test('P1 desiste — P2 vence', () {
      final result = sut(
        ResignGameParams(state: baseState(), resigningPlayerId: 'p1'),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.status, GameStatus.finished);
          expect(state.winnerId, 'p2');
        },
      );
    });

    test('P2 desiste — P1 vence', () {
      final result = sut(
        ResignGameParams(state: baseState(), resigningPlayerId: 'p2'),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.status, GameStatus.finished);
          expect(state.winnerId, 'p1');
        },
      );
    });

    test('deve retornar GameNotActiveFailure se partida já finalizada', () {
      final result = sut(
        ResignGameParams(
          state: baseState(status: GameStatus.finished),
          resigningPlayerId: 'p1',
        ),
      );
      result.fold(
        (f) => expect(f, isA<GameNotActiveFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve retornar InvalidMovementFailure se jogador não é participante',
        () {
      final result = sut(
        ResignGameParams(
          state: baseState(),
          resigningPlayerId: 'stranger',
        ),
      );
      result.fold(
        (f) => expect(f, isA<InvalidMovementFailure>()),
        (_) => fail('Esperava Left'),
      );
    });
  });
}
