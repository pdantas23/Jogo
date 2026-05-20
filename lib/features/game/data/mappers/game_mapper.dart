import 'package:quoridor/features/game/data/models/game_state_model.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';

/// Converte entre [GameStateModel] (data) e [GameStateEntity] (domain).
abstract final class GameMapper {
  // ---- Model → Entity ----

  /// Converte [GameStateModel] → [GameStateEntity].
  static GameStateEntity toEntity(GameStateModel model) {
    final bs = model.boardState;
    final p1 = bs['p1'] as Map<String, dynamic>?;
    final p2 = bs['p2'] as Map<String, dynamic>?;
    final wallsJson = bs['walls'] as List<dynamic>? ?? [];

    return GameStateEntity(
      matchId: model.id,
      mode: _parseGameMode(model.mode),
      player1Id: model.player1Id,
      player2Id: model.player2Id ?? '',
      player1Position: _posFromJson(p1, fallbackCol: 4, fallbackRow: 0),
      player2Position: _posFromJson(p2, fallbackCol: 4, fallbackRow: 8),
      placedWalls: wallsJson
          .cast<Map<String, dynamic>>()
          .map(_wallFromJson)
          .toList(),
      player1WallsLeft: (bs['p1_walls_left'] as num?)?.toInt() ?? 10,
      player2WallsLeft: (bs['p2_walls_left'] as num?)?.toInt() ?? 10,
      currentTurnPlayerId: model.currentTurn ?? model.player1Id,
      status: _parseGameStatus(model.status),
      player1TimeMsLeft: model.p1TimeMsLeft,
      player2TimeMsLeft: model.p2TimeMsLeft,
      moveCount: (bs['move_count'] as num?)?.toInt() ?? 0,
      winnerId: model.winnerId,
      botDifficulty: _parseBotDifficulty(model.botDifficulty),
    );
  }

  // ---- Entity → Model ----

  /// Converte [GameStateEntity] → [GameStateModel].
  static GameStateModel toModel(GameStateEntity entity) {
    return GameStateModel(
      id: entity.matchId,
      player1Id: entity.player1Id,
      player2Id: entity.player2Id,
      status: entity.status.name,
      mode: entity.mode.name,
      winnerId: entity.winnerId,
      boardState: boardStateToJson(entity),
      currentTurn: entity.currentTurnPlayerId,
      timeControlS: entity.player1TimeMsLeft ~/ 1000,
      p1TimeMsLeft: entity.player1TimeMsLeft,
      p2TimeMsLeft: entity.player2TimeMsLeft,
      botDifficulty: entity.botDifficulty?.name,
    );
  }

  // ---- board_state JSONB ----

  /// Serializa o estado do tabuleiro para JSONB de `matches.board_state`.
  static Map<String, dynamic> boardStateToJson(GameStateEntity entity) {
    return {
      'p1': {
        'col': entity.player1Position.col,
        'row': entity.player1Position.row,
      },
      'p2': {
        'col': entity.player2Position.col,
        'row': entity.player2Position.row,
      },
      'walls': entity.placedWalls.map(_wallToJson).toList(),
      'p1_walls_left': entity.player1WallsLeft,
      'p2_walls_left': entity.player2WallsLeft,
      'move_count': entity.moveCount,
    };
  }

  /// Reconstrói estado parcial do tabuleiro a partir de JSONB.
  static ({
    Position p1,
    Position p2,
    List<WallEntity> walls,
    int p1WallsLeft,
    int p2WallsLeft,
    int moveCount,
  }) boardStateFromJson(Map<String, dynamic> bs) {
    final p1 = bs['p1'] as Map<String, dynamic>?;
    final p2 = bs['p2'] as Map<String, dynamic>?;
    final wallsJson = bs['walls'] as List<dynamic>? ?? [];

    return (
      p1: _posFromJson(p1, fallbackCol: 4, fallbackRow: 0),
      p2: _posFromJson(p2, fallbackCol: 4, fallbackRow: 8),
      walls: wallsJson
          .cast<Map<String, dynamic>>()
          .map(_wallFromJson)
          .toList(),
      p1WallsLeft: (bs['p1_walls_left'] as num?)?.toInt() ?? 10,
      p2WallsLeft: (bs['p2_walls_left'] as num?)?.toInt() ?? 10,
      moveCount: (bs['move_count'] as num?)?.toInt() ?? 0,
    );
  }

  // ---- Helpers ----

  static Position _posFromJson(
    Map<String, dynamic>? json, {
    required int fallbackCol,
    required int fallbackRow,
  }) {
    if (json == null) {
      return Position(col: fallbackCol, row: fallbackRow);
    }
    return Position(
      col: (json['col'] as num).toInt(),
      row: (json['row'] as num).toInt(),
    );
  }

  static WallEntity _wallFromJson(Map<String, dynamic> json) {
    return WallEntity(
      position: Position(
        col: (json['col'] as num).toInt(),
        row: (json['row'] as num).toInt(),
      ),
      orientation: json['orientation'] == 'h'
          ? WallOrientation.horizontal
          : WallOrientation.vertical,
      ownerId: json['owner'] as String? ?? '',
    );
  }

  static Map<String, dynamic> _wallToJson(WallEntity wall) {
    return {
      'col': wall.position.col,
      'row': wall.position.row,
      'orientation':
          wall.orientation == WallOrientation.horizontal ? 'h' : 'v',
      'owner': wall.ownerId,
    };
  }

  static GameMode _parseGameMode(String s) => switch (s) {
        'offline' => GameMode.offline,
        'casual' => GameMode.casual,
        'ranked' => GameMode.ranked,
        _ => GameMode.casual,
      };

  static GameStatus _parseGameStatus(String s) => switch (s) {
        'waiting' => GameStatus.waiting,
        'active' => GameStatus.active,
        'finished' => GameStatus.finished,
        'abandoned' => GameStatus.abandoned,
        _ => GameStatus.waiting,
      };

  static BotDifficulty? _parseBotDifficulty(String? s) =>
      switch (s) {
        'easy' => BotDifficulty.easy,
        'medium' => BotDifficulty.medium,
        'hard' => BotDifficulty.hard,
        _ => null,
      };
}
