import 'package:json_annotation/json_annotation.dart';

part 'wall_model.g.dart';

/// DTO de uma parede — serializado dentro de `board_state` JSONB.
@JsonSerializable()
class WallModel {
  const WallModel({
    required this.col,
    required this.row,
    required this.orientation,
    required this.owner,
  });

  factory WallModel.fromJson(Map<String, dynamic> json) =>
      _$WallModelFromJson(json);

  final int col;
  final int row;

  /// `"h"` (horizontal) ou `"v"` (vertical).
  final String orientation;

  /// UUID do jogador que colocou a parede.
  final String owner;

  Map<String, dynamic> toJson() => _$WallModelToJson(this);
}
