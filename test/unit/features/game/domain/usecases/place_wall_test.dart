import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/usecases/place_wall.dart';
import 'package:quoridor/features/game/domain/usecases/validate_wall_placement.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

void main() {
  late PlaceWall sut;

  setUp(() {
    sut = const PlaceWall(ValidateWallPlacement());
  });

  GameStateEntity baseState({
    String currentTurn = 'p1',
    int p1Walls = GameConstants.wallsPerPlayer2P,
    int p2Walls = GameConstants.wallsPerPlayer2P,
    List<WallEntity> walls = const [],
    GameStatus status = GameStatus.active,
  }) =>
      GameStateEntity(
        matchId: 'match-1',
        mode: GameMode.offline,
        player1Id: 'p1',
        player2Id: 'p2',
        player1Position: const Position(col: 4, row: 0),
        player2Position: const Position(col: 4, row: 8),
        placedWalls: walls,
        player1WallsLeft: p1Walls,
        player2WallsLeft: p2Walls,
        currentTurnPlayerId: currentTurn,
        status: status,
        player1TimeMsLeft: 300000,
        player2TimeMsLeft: 300000,
        moveCount: 0,
      );

  group('PlaceWall', () {
    test('deve colocar parede válida e decrementar contador', () {
      final result = sut(
        PlaceWallParams(
          state: baseState(),
          playerId: 'p1',
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.horizontal,
          ),
        ),
      );
      expect(result, isA<Right<Failure, GameStateEntity>>());
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.placedWalls.length, 1);
          expect(state.player1WallsLeft, GameConstants.wallsPerPlayer2P - 1);
          expect(state.currentTurnPlayerId, 'p2');
          expect(state.moveCount, 1);
        },
      );
    });

    test('deve retornar GameNotActiveFailure se partida não ativa', () {
      final result = sut(
        PlaceWallParams(
          state: baseState(status: GameStatus.finished),
          playerId: 'p1',
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.horizontal,
          ),
        ),
      );
      result.fold(
        (f) => expect(f, isA<GameNotActiveFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve retornar NotYourTurnFailure se não é o turno', () {
      final result = sut(
        PlaceWallParams(
          state: baseState(currentTurn: 'p1'),
          playerId: 'p2',
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.horizontal,
          ),
        ),
      );
      result.fold(
        (f) => expect(f, isA<NotYourTurnFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve retornar NoWallsLeftFailure se sem paredes', () {
      final result = sut(
        PlaceWallParams(
          state: baseState(p1Walls: 0),
          playerId: 'p1',
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.horizontal,
          ),
        ),
      );
      result.fold(
        (f) => expect(f, isA<NoWallsLeftFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve rejeitar parede sobreposta', () {
      final existing = WallEntity(
        position: const Position(col: 4, row: 4),
        orientation: WallOrientation.horizontal,
        ownerId: 'p1',
      );
      final result = sut(
        PlaceWallParams(
          state: baseState(walls: [existing]),
          playerId: 'p1',
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.horizontal,
          ),
        ),
      );
      result.fold(
        (f) => expect(f, isA<InvalidWallPlacementFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve rejeitar parede que bloqueia caminho', () {
      // Trap P1 at (4,4) with 3 existing walls + proposed vWall(4,3)
      final existing = [
        WallEntity(
          position: const Position(col: 3, row: 3),
          orientation: WallOrientation.horizontal,
          ownerId: 'p1',
        ),
        WallEntity(
          position: const Position(col: 3, row: 4),
          orientation: WallOrientation.horizontal,
          ownerId: 'p1',
        ),
        WallEntity(
          position: const Position(col: 3, row: 3),
          orientation: WallOrientation.vertical,
          ownerId: 'p1',
        ),
      ];
      final result = sut(
        PlaceWallParams(
          state: baseState(
            walls: existing,
            currentTurn: 'p2',
          ).copyWith(
            player1Position: const Position(col: 4, row: 4),
          ),
          playerId: 'p2',
          placement: const WallPlacement(
            position: Position(col: 4, row: 3),
            orientation: WallOrientation.vertical,
          ),
        ),
      );
      result.fold(
        (f) => expect(f, isA<WallBlocksPathFailure>()),
        (_) => fail('Esperava Left'),
      );
    });

    test('deve decrementar paredes do P2 quando é turno de P2', () {
      final result = sut(
        PlaceWallParams(
          state: baseState(currentTurn: 'p2'),
          playerId: 'p2',
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.horizontal,
          ),
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.player2WallsLeft, GameConstants.wallsPerPlayer2P - 1);
          expect(state.player1WallsLeft, GameConstants.wallsPerPlayer2P);
        },
      );
    });

    test('deve registrar ownerId correto na parede', () {
      final result = sut(
        PlaceWallParams(
          state: baseState(),
          playerId: 'p1',
          placement: const WallPlacement(
            position: Position(col: 4, row: 4),
            orientation: WallOrientation.horizontal,
          ),
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) => expect(state.placedWalls.first.ownerId, 'p1'),
      );
    });
  });
}
