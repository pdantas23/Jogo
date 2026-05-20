import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

part 'wall_entity.freezed.dart';

/// Parede colocada no tabuleiro.
///
/// Invariantes:
///   - [position] indica o canto superior-esquerdo do slot (col/row 0–7)
///   - [ownerId] identifica qual jogador colocou a parede
@freezed
abstract class WallEntity with _$WallEntity {
  const factory WallEntity({
    required Position position,
    required WallOrientation orientation,
    required String ownerId,
  }) = _WallEntity;

  const WallEntity._();

  /// Converte para [WallPlacement] (sem identidade de dono).
  WallPlacement get placement => WallPlacement(
        position: position,
        orientation: orientation,
      );
}
