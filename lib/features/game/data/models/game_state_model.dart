import 'package:json_annotation/json_annotation.dart';

part 'game_state_model.g.dart';

/// DTO do estado de uma partida — espelha a tabela `matches`.
@JsonSerializable()
class GameStateModel {
  const GameStateModel({
    required this.id,
    required this.player1Id,
    required this.status,
    required this.mode,
    required this.boardState,
    required this.timeControlS,
    required this.p1TimeMsLeft,
    required this.p2TimeMsLeft,
    this.player2Id,
    this.roomCode,
    this.winnerId,
    this.currentTurn,
    this.botDifficulty,
    this.startedAt,
    this.finishedAt,
    this.createdAt,
  });

  factory GameStateModel.fromJson(Map<String, dynamic> json) =>
      _$GameStateModelFromJson(json);

  final String id;

  @JsonKey(name: 'player1_id')
  final String player1Id;

  @JsonKey(name: 'player2_id')
  final String? player2Id;

  /// `waiting`, `active`, `finished`, `abandoned`.
  final String status;

  /// `offline`, `casual`, `ranked`.
  final String mode;

  @JsonKey(name: 'room_code')
  final String? roomCode;

  @JsonKey(name: 'winner_id')
  final String? winnerId;

  /// JSONB com posições dos jogadores, paredes e contadores.
  @JsonKey(name: 'board_state')
  final Map<String, dynamic> boardState;

  /// UUID do jogador que deve jogar agora.
  @JsonKey(name: 'current_turn')
  final String? currentTurn;

  @JsonKey(name: 'time_control_s')
  final int timeControlS;

  @JsonKey(name: 'p1_time_left_ms')
  final int p1TimeMsLeft;

  @JsonKey(name: 'p2_time_left_ms')
  final int p2TimeMsLeft;

  @JsonKey(name: 'bot_difficulty')
  final String? botDifficulty;

  @JsonKey(name: 'started_at')
  final DateTime? startedAt;

  @JsonKey(name: 'finished_at')
  final DateTime? finishedAt;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$GameStateModelToJson(this);
}
