import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/game/data/mappers/game_mapper.dart';
import 'package:quoridor/features/game/data/models/game_state_model.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';

import '../fixtures.dart';

void main() {
  group('GameMapper', () {
    group('toEntity', () {
      test('deve converter model para entity corretamente', () {
        final entity = GameMapper.toEntity(tGameStateModel);

        expect(entity.matchId, 'match-abc-123');
        expect(entity.mode, GameMode.casual);
        expect(entity.player1Id, 'player-1');
        expect(entity.player2Id, 'player-2');
        expect(entity.status, GameStatus.active);
        expect(entity.currentTurnPlayerId, 'player-1');
        expect(entity.player1TimeMsLeft, 290000);
        expect(entity.player2TimeMsLeft, 285000);
        expect(entity.winnerId, isNull);
        expect(entity.botDifficulty, isNull);
      });

      test('deve converter posições dos jogadores', () {
        final entity = GameMapper.toEntity(tGameStateModel);

        expect(
          entity.player1Position,
          const Position(col: 4, row: 2),
        );
        expect(
          entity.player2Position,
          const Position(col: 4, row: 6),
        );
      });

      test('deve converter paredes', () {
        final entity = GameMapper.toEntity(tGameStateModel);

        expect(entity.placedWalls.length, 2);
        expect(
          entity.placedWalls[0].position,
          const Position(col: 3, row: 3),
        );
        expect(
          entity.placedWalls[0].orientation,
          WallOrientation.horizontal,
        );
        expect(entity.placedWalls[0].ownerId, 'player-1');
        expect(
          entity.placedWalls[1].orientation,
          WallOrientation.vertical,
        );
      });

      test('deve converter contadores', () {
        final entity = GameMapper.toEntity(tGameStateModel);

        expect(entity.player1WallsLeft, 9);
        expect(entity.player2WallsLeft, 9);
        expect(entity.moveCount, 6);
      });

      test('deve converter partida offline com bot', () {
        final entity = GameMapper.toEntity(tOfflineGameStateModel);

        expect(entity.mode, GameMode.offline);
        expect(entity.botDifficulty, BotDifficulty.easy);
        expect(entity.player2Id, 'bot-easy');
      });

      test('deve usar fallback para board_state vazio', () {
        final model = GameStateModel(
          id: 'test',
          player1Id: 'p1',
          status: 'waiting',
          mode: 'casual',
          boardState: const {},
          timeControlS: 300,
          p1TimeMsLeft: 300000,
          p2TimeMsLeft: 300000,
        );
        final entity = GameMapper.toEntity(model);

        expect(
          entity.player1Position,
          const Position(col: 4, row: 0),
        );
        expect(
          entity.player2Position,
          const Position(col: 4, row: 8),
        );
        expect(entity.player1WallsLeft, 10);
        expect(entity.player2WallsLeft, 10);
        expect(entity.moveCount, 0);
      });
    });

    group('toModel', () {
      test('deve converter entity para model', () {
        final entity = GameMapper.toEntity(tGameStateModel);
        final model = GameMapper.toModel(entity);

        expect(model.id, entity.matchId);
        expect(model.player1Id, entity.player1Id);
        expect(model.player2Id, entity.player2Id);
        expect(model.status, 'active');
        expect(model.mode, 'casual');
        expect(model.currentTurn, entity.currentTurnPlayerId);
      });
    });

    group('boardStateToJson', () {
      test('deve serializar estado do tabuleiro', () {
        final entity = GameMapper.toEntity(tGameStateModel);
        final bs = GameMapper.boardStateToJson(entity);

        expect(bs['p1'], {'col': 4, 'row': 2});
        expect(bs['p2'], {'col': 4, 'row': 6});
        expect(bs['walls'], isA<List<dynamic>>());
        expect((bs['walls'] as List).length, 2);
        expect(bs['p1_walls_left'], 9);
        expect(bs['p2_walls_left'], 9);
        expect(bs['move_count'], 6);
      });
    });

    group('boardStateFromJson', () {
      test('deve reconstruir estado parcial', () {
        final result =
            GameMapper.boardStateFromJson(tBoardStateJson);

        expect(result.p1, const Position(col: 4, row: 2));
        expect(result.p2, const Position(col: 4, row: 6));
        expect(result.walls.length, 2);
        expect(result.p1WallsLeft, 9);
        expect(result.p2WallsLeft, 9);
        expect(result.moveCount, 6);
      });
    });

    group('round-trip entity → model → entity', () {
      test('deve preservar todos os dados', () {
        final original = GameMapper.toEntity(tGameStateModel);
        final model = GameMapper.toModel(original);
        final restored = GameMapper.toEntity(model);

        expect(restored.matchId, original.matchId);
        expect(restored.mode, original.mode);
        expect(restored.player1Id, original.player1Id);
        expect(restored.player2Id, original.player2Id);
        expect(
          restored.player1Position,
          original.player1Position,
        );
        expect(
          restored.player2Position,
          original.player2Position,
        );
        expect(
          restored.placedWalls.length,
          original.placedWalls.length,
        );
        expect(
          restored.player1WallsLeft,
          original.player1WallsLeft,
        );
        expect(
          restored.player2WallsLeft,
          original.player2WallsLeft,
        );
        expect(
          restored.currentTurnPlayerId,
          original.currentTurnPlayerId,
        );
        expect(restored.status, original.status);
        expect(restored.moveCount, original.moveCount);
      });
    });
  });
}
