import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/game/data/models/game_state_model.dart';

import '../fixtures.dart';

void main() {
  group('GameStateModel', () {
    test('fromJson deve deserializar corretamente', () {
      final model = GameStateModel.fromJson(tMatchJson);

      expect(model.id, 'match-abc-123');
      expect(model.player1Id, 'player-1');
      expect(model.player2Id, 'player-2');
      expect(model.status, 'active');
      expect(model.mode, 'casual');
      expect(model.currentTurn, 'player-1');
      expect(model.p1TimeMsLeft, 290000);
      expect(model.p2TimeMsLeft, 285000);
      expect(model.boardState, isA<Map<String, dynamic>>());
      expect(model.winnerId, isNull);
      expect(model.botDifficulty, isNull);
    });

    test('fromJson deve deserializar partida offline com bot', () {
      final model = GameStateModel.fromJson(tOfflineMatchJson);

      expect(model.mode, 'offline');
      expect(model.botDifficulty, 'easy');
      expect(model.player2Id, 'bot-easy');
    });

    test('toJson → fromJson round-trip sem perda', () {
      final original = GameStateModel.fromJson(tMatchJson);
      final json = original.toJson();
      final restored = GameStateModel.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.player1Id, original.player1Id);
      expect(restored.player2Id, original.player2Id);
      expect(restored.status, original.status);
      expect(restored.mode, original.mode);
      expect(restored.currentTurn, original.currentTurn);
      expect(restored.p1TimeMsLeft, original.p1TimeMsLeft);
      expect(restored.p2TimeMsLeft, original.p2TimeMsLeft);
      expect(restored.winnerId, original.winnerId);
      expect(restored.botDifficulty, original.botDifficulty);
    });

    test('boardState deve conter estrutura esperada', () {
      final model = GameStateModel.fromJson(tMatchJson);
      final bs = model.boardState;

      expect(bs['p1'], isA<Map<String, dynamic>>());
      expect(bs['p2'], isA<Map<String, dynamic>>());
      expect(bs['walls'], isA<List<dynamic>>());
      expect(bs['p1_walls_left'], 9);
      expect(bs['p2_walls_left'], 9);
    });
  });
}
