import 'package:json_annotation/json_annotation.dart';

part 'move_model.g.dart';

/// DTO de um movimento — espelha a tabela `moves`.
@JsonSerializable()
class MoveModel {
  const MoveModel({
    required this.matchId,
    required this.playerId,
    required this.moveNumber,
    required this.moveType,
    required this.payload,
    this.createdAt,
  });

  factory MoveModel.fromJson(Map<String, dynamic> json) =>
      _$MoveModelFromJson(json);

  @JsonKey(name: 'match_id')
  final String matchId;

  @JsonKey(name: 'player_id')
  final String playerId;

  @JsonKey(name: 'move_number')
  final int moveNumber;

  /// `"pawn"` ou `"wall"`.
  @JsonKey(name: 'move_type')
  final String moveType;

  /// Payload do movimento:
  /// - pawn: `{ "to": { "col": 4, "row": 3 } }`
  /// - wall: `{ "col": 3, "row": 3, "orientation": "h" }`
  final Map<String, dynamic> payload;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$MoveModelToJson(this);
}
