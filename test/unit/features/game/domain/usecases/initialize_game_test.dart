import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/usecases/initialize_game.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

void main() {
  late InitializeGame sut;

  setUp(() => sut = const InitializeGame());

  group('InitializeGame', () {
    test('deve criar estado offline com posições iniciais corretas', () {
      final result = sut(
        const InitializeGameParams(
          matchId: 'm1',
          mode: GameMode.offline,
          player1Id: 'p1',
          player2Id: 'bot',
          botDifficulty: BotDifficulty.easy,
        ),
      );
      expect(result, isA<Right<Failure, GameStateEntity>>());
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.player1Position, const Position(col: 4, row: 0));
          expect(state.player2Position, const Position(col: 4, row: 8));
          expect(state.player1WallsLeft, GameConstants.wallsPerPlayer2P);
          expect(state.player2WallsLeft, GameConstants.wallsPerPlayer2P);
          expect(state.currentTurnPlayerId, 'p1');
          expect(state.status, GameStatus.active);
          expect(state.placedWalls, isEmpty);
          expect(state.moveCount, 0);
          expect(state.botDifficulty, BotDifficulty.easy);
        },
      );
    });

    test('deve criar estado casual com status waiting', () {
      final result = sut(
        const InitializeGameParams(
          matchId: 'm2',
          mode: GameMode.casual,
          player1Id: 'p1',
          player2Id: 'p2',
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.status, GameStatus.waiting);
          expect(state.mode, GameMode.casual);
          expect(state.botDifficulty, isNull);
        },
      );
    });

    test('deve criar estado ranked com status waiting', () {
      final result = sut(
        const InitializeGameParams(
          matchId: 'm3',
          mode: GameMode.ranked,
          player1Id: 'p1',
          player2Id: 'p2',
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) => expect(state.status, GameStatus.waiting),
      );
    });

    test('deve retornar Failure se offline sem botDifficulty', () {
      final result = sut(
        const InitializeGameParams(
          matchId: 'm4',
          mode: GameMode.offline,
          player1Id: 'p1',
          player2Id: 'bot',
        ),
      );
      expect(result, isA<Left<Failure, GameStateEntity>>());
    });

    test('deve respeitar timeControlSeconds customizado', () {
      final result = sut(
        const InitializeGameParams(
          matchId: 'm5',
          mode: GameMode.offline,
          player1Id: 'p1',
          player2Id: 'bot',
          botDifficulty: BotDifficulty.hard,
          timeControlSeconds: 600,
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.player1TimeMsLeft, 600000);
          expect(state.player2TimeMsLeft, 600000);
        },
      );
    });

    test('deve usar tempo default de 300 segundos', () {
      final result = sut(
        const InitializeGameParams(
          matchId: 'm6',
          mode: GameMode.offline,
          player1Id: 'p1',
          player2Id: 'bot',
          botDifficulty: BotDifficulty.medium,
        ),
      );
      result.fold(
        (_) => fail('Esperava Right'),
        (state) {
          expect(state.player1TimeMsLeft, 300000);
          expect(state.player2TimeMsLeft, 300000);
        },
      );
    });
  });
}
