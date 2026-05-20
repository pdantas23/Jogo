import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/game/data/models/move_model.dart';

import '../fixtures.dart';

void main() {
  group('MoveModel', () {
    test('fromJson deve deserializar pawn move', () {
      final model = MoveModel.fromJson(tPawnMoveJson);

      expect(model.matchId, 'match-abc-123');
      expect(model.playerId, 'player-1');
      expect(model.moveNumber, 1);
      expect(model.moveType, 'pawn');
      expect(model.payload['to'], isA<Map<String, dynamic>>());
      expect(model.createdAt, isNotNull);
    });

    test('toJson → fromJson round-trip sem perda', () {
      const original = MoveModel(
        matchId: 'match-1',
        playerId: 'p1',
        moveNumber: 5,
        moveType: 'wall',
        payload: {'col': 3, 'row': 3, 'orientation': 'h'},
      );
      final json = original.toJson();
      final restored = MoveModel.fromJson(json);

      expect(restored.matchId, original.matchId);
      expect(restored.playerId, original.playerId);
      expect(restored.moveNumber, original.moveNumber);
      expect(restored.moveType, original.moveType);
      expect(restored.payload, original.payload);
    });
  });
}
