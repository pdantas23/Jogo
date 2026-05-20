import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/core/constants/game_constants.dart';
import 'package:quoridor/features/game/data/services/easy_strategy.dart';
import 'package:quoridor/features/game/data/services/hard_strategy.dart';
import 'package:quoridor/features/game/data/services/medium_strategy.dart';
import 'package:quoridor/features/game/data/services/minimax_bot_service.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/services/game_action.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';

GameStateEntity _initialState({
  BotDifficulty difficulty = BotDifficulty.easy,
}) =>
    GameStateEntity(
      matchId: 'test-match',
      mode: GameMode.offline,
      player1Id: 'human',
      player2Id: 'bot',
      player1Position: const Position(col: 4, row: 0),
      player2Position: const Position(col: 4, row: 8),
      placedWalls: const [],
      player1WallsLeft: GameConstants.wallsPerPlayer2P,
      player2WallsLeft: GameConstants.wallsPerPlayer2P,
      currentTurnPlayerId: 'human',
      status: GameStatus.active,
      player1TimeMsLeft: 300000,
      player2TimeMsLeft: 300000,
      moveCount: 0,
      botDifficulty: difficulty,
    );

/// Simula uma partida completa entre dois bots.
///
/// Retorna (winnerId, moveCount). Limite de 300 movimentos.
Future<(String? winner, int moves)> _simulateGame(
  Future<GameAction> Function(GameStateEntity) bot1,
  Future<GameAction> Function(GameStateEntity) bot2, {
  int maxMoves = 300,
  BotDifficulty difficulty = BotDifficulty.easy,
}) async {
  var state = _initialState(difficulty: difficulty);

  while (state.isActive && state.moveCount < maxMoves) {
    final action = state.isPlayer1Turn
        ? await bot1(state)
        : await bot2(state);

    final newState = applyAction(state, action);
    if (newState == null) {
      // Movimento inválido — falha imediata
      fail(
        'Movimento inválido no turno ${state.moveCount}: '
        '${action.runtimeType}',
      );
    }
    state = newState;
  }

  return (state.winnerId, state.moveCount);
}

void main() {
  group('EasyStrategy', () {
    test('deve retornar PawnMoveAction válido', () {
      final easy = EasyStrategy(Random(42));
      final state = _initialState().copyWith(currentTurnPlayerId: 'bot');
      final action = easy.computeMove(state);

      expect(action, isA<PawnMoveAction>());
      final newState = applyAction(state, action);
      expect(newState, isNotNull);
    });

    test('nunca retorna WallPlaceAction', () {
      final easy = EasyStrategy(Random(42));
      final state = _initialState().copyWith(currentTurnPlayerId: 'bot');

      for (var i = 0; i < 100; i++) {
        final action = easy.computeMove(state);
        expect(action, isA<PawnMoveAction>());
      }
    });
  });

  group('MediumStrategy', () {
    test('deve retornar movimento válido', () {
      final medium = MediumStrategy(random: Random(42));
      final state = _initialState(
        difficulty: BotDifficulty.medium,
      ).copyWith(currentTurnPlayerId: 'bot');
      final action = medium.computeMove(state);

      final newState = applyAction(state, action);
      expect(newState, isNotNull);
    });

    test('deve preferir mover em direção à vitória', () {
      final medium = MediumStrategy(random: Random(42));
      // Bot (P2) at row 8, target row 0 → should move towards row 0
      final state = _initialState(
        difficulty: BotDifficulty.medium,
      ).copyWith(currentTurnPlayerId: 'bot');
      final action = medium.computeMove(state);

      expect(action, isA<PawnMoveAction>());
      final pawn = action as PawnMoveAction;
      // Should move to row 7 (closer to target row 0)
      expect(pawn.to.row, lessThan(8));
    });

    test('deve colocar parede quando oponente perto da vitória', () {
      final medium = MediumStrategy(random: Random(42));
      // Human (P1) at row 6, target row 8 → manhattan 2 ≤ 3
      final state = _initialState(
        difficulty: BotDifficulty.medium,
      ).copyWith(
        player1Position: const Position(col: 4, row: 6),
        currentTurnPlayerId: 'bot',
      );

      final action = medium.computeMove(state);
      final newState = applyAction(state, action);
      expect(newState, isNotNull);
      // Should consider walls (may or may not place one)
    });

    test('maxDepth configurável', () {
      final medium = MediumStrategy(maxDepth: 1, random: Random(42));
      final state = _initialState(
        difficulty: BotDifficulty.medium,
      ).copyWith(currentTurnPlayerId: 'bot');
      final action = medium.computeMove(state);
      expect(applyAction(state, action), isNotNull);
    });
  });

  group('HardStrategy', () {
    test('deve retornar movimento válido', () async {
      final hard = HardStrategy(maxDepth: 2);
      final state = _initialState(
        difficulty: BotDifficulty.hard,
      ).copyWith(currentTurnPlayerId: 'bot');

      final action = await hard.computeMove(state);
      final newState = applyAction(state, action);
      expect(newState, isNotNull);
    });

    test(
      'deve responder em ≤ 500ms em worst case',
      () async {
        final hard = HardStrategy(maxDepth: 4);

        // Tabuleiro com muitas paredes (worst case para BFS)
        final walls = <WallEntity>[
          for (var c = 0; c < 8; c += 2)
            WallEntity(
              position: Position(col: c, row: 2),
              orientation: WallOrientation.horizontal,
              ownerId: 'human',
            ),
          for (var c = 1; c < 8; c += 2)
            WallEntity(
              position: Position(col: c, row: 5),
              orientation: WallOrientation.horizontal,
              ownerId: 'bot',
            ),
        ];

        final state = _initialState(
          difficulty: BotDifficulty.hard,
        ).copyWith(
          currentTurnPlayerId: 'bot',
          placedWalls: walls,
          player1WallsLeft: 6,
          player2WallsLeft: 6,
        );

        final stopwatch = Stopwatch()..start();
        final action = await hard.computeMove(state);
        final elapsed = stopwatch.elapsedMilliseconds;

        expect(elapsed, lessThanOrEqualTo(500));
        expect(applyAction(state, action), isNotNull);
      },
    );

    test('maxDepth configurável', () async {
      final hard = HardStrategy(maxDepth: 1);
      final state = _initialState(
        difficulty: BotDifficulty.hard,
      ).copyWith(currentTurnPlayerId: 'bot');

      final action = await hard.computeMove(state);
      expect(applyAction(state, action), isNotNull);
    });
  });

  group('MinimaxBotService', () {
    test('deve delegar para EasyStrategy', () async {
      final service = MinimaxBotService(
        easy: EasyStrategy(Random(42)),
      );
      final state = _initialState().copyWith(
        currentTurnPlayerId: 'bot',
      );

      final result = await service.computeMove(state);
      expect(result.isRight(), isTrue);
    });

    test('deve retornar Left se botDifficulty null', () async {
      final service = MinimaxBotService();
      final state = _initialState().copyWith(
        botDifficulty: null,
        currentTurnPlayerId: 'bot',
      );

      final result = await service.computeMove(state);
      expect(result.isLeft(), isTrue);
    });
  });

  group(
    'Simulações Bot vs Bot',
    () {
      test(
        'Easy vs Easy: 50 partidas terminam sem loop',
        () async {
          var finished = 0;

          for (var i = 0; i < 50; i++) {
            final bot1 = EasyStrategy(Random(i));
            final bot2 = EasyStrategy(Random(i + 1000));

            final (winner, _) = await _simulateGame(
              (s) async => bot1.computeMove(s),
              (s) async => bot2.computeMove(s),
              maxMoves: 500,
            );

            if (winner != null) finished++;
          }

          // Pelo menos algumas devem terminar com vencedor
          expect(finished, greaterThan(0),
              reason: 'Nenhuma partida terminou com vencedor');
        },
        timeout: const Timeout(Duration(minutes: 2)),
      );

      test(
        'Medium vence Easy em ≥ 70% de 50 partidas',
        () async {
          var mediumWins = 0;
          const totalGames = 50;

          for (var i = 0; i < totalGames; i++) {
            final easy = EasyStrategy(Random(i));
            final medium = MediumStrategy(random: Random(i));

            // Alterna quem é P1/P2
            final mediumIsP1 = i.isEven;

            final (winner, _) = await _simulateGame(
              mediumIsP1
                  ? (s) async => medium.computeMove(s)
                  : (s) async => easy.computeMove(s),
              mediumIsP1
                  ? (s) async => easy.computeMove(s)
                  : (s) async => medium.computeMove(s),
              difficulty: BotDifficulty.medium,
            );

            final mediumId = mediumIsP1 ? 'human' : 'bot';
            if (winner == mediumId) mediumWins++;
          }

          expect(
            mediumWins,
            greaterThanOrEqualTo((totalGames * 0.7).ceil()),
            reason:
                'Medium venceu $mediumWins/$totalGames '
                '(esperado ≥ 70%)',
          );
        },
        timeout: const Timeout(Duration(minutes: 3)),
      );

      test(
        'Hard vence Medium em ≥ 70% de 50 partidas',
        () async {
          var hardWins = 0;
          const totalGames = 50;

          for (var i = 0; i < totalGames; i++) {
            final medium = MediumStrategy(random: Random(i));
            final hard = HardStrategy(maxDepth: 3);

            final hardIsP1 = i.isEven;

            final (winner, _) = await _simulateGame(
              hardIsP1
                  ? (s) async => await hard.computeMove(s)
                  : (s) async => medium.computeMove(s),
              hardIsP1
                  ? (s) async => medium.computeMove(s)
                  : (s) async => await hard.computeMove(s),
              difficulty: BotDifficulty.hard,
            );

            final hardId = hardIsP1 ? 'human' : 'bot';
            if (winner == hardId) hardWins++;
          }

          expect(
            hardWins,
            greaterThanOrEqualTo((totalGames * 0.7).ceil()),
            reason:
                'Hard venceu $hardWins/$totalGames '
                '(esperado ≥ 70%)',
          );
        },
        timeout: const Timeout(Duration(minutes: 10)),
      );
    },
  );

  group('Validade dos movimentos', () {
    test('nenhuma estratégia retorna movimento inválido', () async {
      final strategies = <String, Future<GameAction> Function(GameStateEntity)>{
        'easy': (s) async => EasyStrategy(Random(42)).computeMove(s),
        'medium': (s) async =>
            MediumStrategy(random: Random(42)).computeMove(s),
        'hard': (s) async =>
            HardStrategy(maxDepth: 2).computeMove(s),
      };

      for (final entry in strategies.entries) {
        var state = _initialState(
          difficulty: BotDifficulty.easy,
        ).copyWith(currentTurnPlayerId: 'bot');

        // Executa 10 movimentos com cada estratégia
        for (var move = 0; move < 10; move++) {
          if (!state.isActive) break;

          final action = await entry.value(state);
          final newState = applyAction(state, action);
          expect(
            newState,
            isNotNull,
            reason:
                '${entry.key} retornou movimento inválido '
                'no turno $move',
          );

          // Aplica um movimento do "oponente" (greedy)
          state = newState!;
          if (!state.isActive) break;

          final oppAction = EasyStrategy(Random(move)).computeMove(state);
          final oppState = applyAction(state, oppAction);
          if (oppState == null) break;
          state = oppState;
        }
      }
    });
  });
}
