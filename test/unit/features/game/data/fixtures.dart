import 'package:quoridor/features/game/data/models/game_state_model.dart';
import 'package:quoridor/features/game/data/models/move_model.dart';
import 'package:quoridor/features/game/data/models/wall_model.dart';

/// JSON bruto como retornado pelo Supabase para `matches`.
final tMatchJson = <String, dynamic>{
  'id': 'match-abc-123',
  'player1_id': 'player-1',
  'player2_id': 'player-2',
  'status': 'active',
  'mode': 'casual',
  'room_code': null,
  'winner_id': null,
  'board_state': tBoardStateJson,
  'current_turn': 'player-1',
  'time_control_s': 300,
  'p1_time_left_ms': 290000,
  'p2_time_left_ms': 285000,
  'bot_difficulty': null,
  'started_at': '2026-01-01T00:00:00.000Z',
  'finished_at': null,
  'created_at': '2026-01-01T00:00:00.000Z',
};

/// JSON bruto de `board_state`.
final tBoardStateJson = <String, dynamic>{
  'p1': {'col': 4, 'row': 2},
  'p2': {'col': 4, 'row': 6},
  'walls': [
    {'col': 3, 'row': 3, 'orientation': 'h', 'owner': 'player-1'},
    {'col': 5, 'row': 5, 'orientation': 'v', 'owner': 'player-2'},
  ],
  'p1_walls_left': 9,
  'p2_walls_left': 9,
  'move_count': 6,
};

/// JSON de partida offline com bot.
final tOfflineMatchJson = <String, dynamic>{
  'id': 'offline-match',
  'player1_id': 'human-1',
  'player2_id': 'bot-easy',
  'status': 'active',
  'mode': 'offline',
  'room_code': null,
  'winner_id': null,
  'board_state': <String, dynamic>{
    'p1': {'col': 4, 'row': 0},
    'p2': {'col': 4, 'row': 8},
    'walls': <Map<String, dynamic>>[],
    'p1_walls_left': 10,
    'p2_walls_left': 10,
    'move_count': 0,
  },
  'current_turn': 'human-1',
  'time_control_s': 300,
  'p1_time_left_ms': 300000,
  'p2_time_left_ms': 300000,
  'bot_difficulty': 'easy',
  'started_at': null,
  'finished_at': null,
  'created_at': '2026-01-01T00:00:00.000Z',
};

/// Fixture: GameStateModel de partida ativa.
final tGameStateModel = GameStateModel.fromJson(tMatchJson);

/// Fixture: GameStateModel de partida offline.
final tOfflineGameStateModel =
    GameStateModel.fromJson(tOfflineMatchJson);

/// Fixture: WallModel.
const tWallModel = WallModel(
  col: 3,
  row: 3,
  orientation: 'h',
  owner: 'player-1',
);

/// Fixture: MoveModel — pawn.
const tPawnMoveModel = MoveModel(
  matchId: 'match-abc-123',
  playerId: 'player-1',
  moveNumber: 1,
  moveType: 'pawn',
  payload: {'to': {'col': 4, 'row': 1}},
);

/// Fixture: MoveModel — wall.
const tWallMoveModel = MoveModel(
  matchId: 'match-abc-123',
  playerId: 'player-1',
  moveNumber: 2,
  moveType: 'wall',
  payload: {'col': 3, 'row': 3, 'orientation': 'h'},
);

/// JSON bruto de `moves`.
final tPawnMoveJson = <String, dynamic>{
  'match_id': 'match-abc-123',
  'player_id': 'player-1',
  'move_number': 1,
  'move_type': 'pawn',
  'payload': {'to': {'col': 4, 'row': 1}},
  'created_at': '2026-01-01T00:00:01.000Z',
};
