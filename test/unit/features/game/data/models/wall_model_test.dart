import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/game/data/models/wall_model.dart';

void main() {
  group('WallModel', () {
    test('fromJson deve deserializar corretamente', () {
      final json = <String, dynamic>{
        'col': 3,
        'row': 4,
        'orientation': 'h',
        'owner': 'player-1',
      };
      final model = WallModel.fromJson(json);

      expect(model.col, 3);
      expect(model.row, 4);
      expect(model.orientation, 'h');
      expect(model.owner, 'player-1');
    });

    test('toJson → fromJson round-trip', () {
      const original = WallModel(
        col: 5,
        row: 2,
        orientation: 'v',
        owner: 'player-2',
      );
      final json = original.toJson();
      final restored = WallModel.fromJson(json);

      expect(restored.col, original.col);
      expect(restored.row, original.row);
      expect(restored.orientation, original.orientation);
      expect(restored.owner, original.owner);
    });
  });
}
