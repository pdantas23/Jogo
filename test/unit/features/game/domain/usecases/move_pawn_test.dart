import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/usecases/check_victory.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';
import 'package:quoridor/features/game/domain/usecases/move_pawn.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

void main() {
  late MovePawn sut;

  setUp(() {
    sut = const MovePawn(GetValidPawnMoves(), CheckVictory());
  });

  GameStateEntity baseState({
    Position p1Pos = const Position(col: 4, row: 0),
    Position p2Pos = const Position(col: 4, row: 8),
    String currentTurn = 'p1',
    GameStatus status = GameStatus.active,
  }) =>
      GameStateEntity(
        matchId: 'match-1',
        mode: GameMode.offline,
        player1Id: 'p1',
        player2Id: 'p2',
        player1Position: p1Pos,
        player2Position: p2Pos,
        placedWalls: const [],
        player1WallsLeft: GameConstants.wallsPerPlayer2P,
        player2WallsLeft: GameConstants.wallsPerPlayer2P,
        currentTurnPlayerId: currentTurn,
        status: status,
        player1TimeMsLeft: 300000,
        player2TimeMsLeft: 300000,
        moveCount: 0,
      );

  group('MovePawn', () {
    test('deve mover P1 para posição válida adjacente', () {
      final result = sut(
        MovePawnParams(
          state: baseState(),
          playerId: 'p1',
          targetPosition: const Position(col: 4, row: 1),
        ),
      );
      expect(result, isA<Right<Failure, GameStateEntity>>());
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.player1Position, const Position(col: 4, row: 1));
          expect(state.currentTurnPlayerId, 'p2');
          expect(state.moveCount, 1);
        },
      );
    });

    test('deve alternar turno para P2 após movimento de P1', () {
      final result = sut(
        MovePawnParams(
          state: baseState(),
          playerId: 'p1',
          targetPosition: const Position(col: 4, row: 1),
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) => expect(state.currentTurnPlayerId, 'p2'),
      );
    });

    test('deve retornar NotYourTurnFailure quando não é o turno', () {
      final result = sut(
        MovePawnParams(
          state: baseState(currentTurn: 'p1'),
          playerId: 'p2',
          targetPosition: const Position(col: 4, row: 7),
        ),
      );
      expect(result, isA<Left<Failure, GameStateEntity>>());
      result.fold(
        (f) => expect(f, isA<NotYourTurnFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve retornar GameNotActiveFailure quando partida finalizada', () {
      final result = sut(
        MovePawnParams(
          state: baseState(status: GameStatus.finished),
          playerId: 'p1',
          targetPosition: const Position(col: 4, row: 1),
        ),
      );
      expect(result, isA<Left<Failure, GameStateEntity>>());
      result.fold(
        (f) => expect(f, isA<GameNotActiveFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve retornar InvalidMovementFailure para posição inválida', () {
      final result = sut(
        MovePawnParams(
          state: baseState(),
          playerId: 'p1',
          targetPosition: const Position(col: 4, row: 4),
        ),
      );
      expect(result, isA<Left<Failure, GameStateEntity>>());
      result.fold(
        (f) => expect(f, isA<InvalidMovementFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve detectar vitória de P1 ao alcançar linha 8', () {
      final result = sut(
        MovePawnParams(
          state: baseState(
            p1Pos: const Position(col: 4, row: 7),
            p2Pos: const Position(col: 2, row: 5),
          ),
          playerId: 'p1',
          targetPosition: const Position(col: 4, row: 8),
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.status, GameStatus.finished);
          expect(state.winnerId, 'p1');
        },
      );
    });

    test('deve detectar vitória de P2 ao alcançar linha 0', () {
      final result = sut(
        MovePawnParams(
          state: baseState(
            p1Pos: const Position(col: 2, row: 3),
            p2Pos: const Position(col: 4, row: 1),
            currentTurn: 'p2',
          ),
          playerId: 'p2',
          targetPosition: const Position(col: 4, row: 0),
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.status, GameStatus.finished);
          expect(state.winnerId, 'p2');
        },
      );
    });

    test('deve mover P2 corretamente no seu turno', () {
      final result = sut(
        MovePawnParams(
          state: baseState(currentTurn: 'p2'),
          playerId: 'p2',
          targetPosition: const Position(col: 4, row: 7),
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.player2Position, const Position(col: 4, row: 7));
          expect(state.currentTurnPlayerId, 'p1');
        },
      );
    });

    test('deve incrementar moveCount', () {
      final result = sut(
        MovePawnParams(
          state: baseState(),
          playerId: 'p1',
          targetPosition: const Position(col: 4, row: 1),
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) => expect(state.moveCount, 1),
      );
    });
  });
}
