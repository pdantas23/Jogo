import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/features/game/data/mappers/game_mapper.dart';
import 'package:quoridor/features/game/data/models/game_state_model.dart';
import 'package:quoridor/features/game/data/models/move_model.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Contrato do datasource remoto de partidas.
///
/// Lança [SupabaseException] em erros — o repositório converte
/// para `Failure`. Nunca retorna Either.
abstract interface class GameRemoteDataSource {
  /// Cria uma partida na tabela `matches`.
  Future<GameStateModel> createMatch({
    required String mode,
    required String player1Id,
    String? player2Id,
    String? botDifficulty,
    int timeControlS,
  });

  /// Busca uma partida pelo ID.
  Future<GameStateModel> getMatch(String matchId);

  /// Submete um movimento via RPC `submit_move` (transação atômica).
  Future<void> submitMove({
    required String matchId,
    required String playerId,
    required MoveModel move,
    required GameStateEntity newState,
  });

  /// Busca movimentos a partir de [fromMoveNumber] (reconciliação).
  Future<List<MoveModel>> getMovesFrom(
    String matchId,
    int fromMoveNumber,
  );

  /// Stream de atualizações em tempo real via Supabase Realtime.
  Stream<GameStateModel> watchMatch(String matchId);

  /// Marca desistência: status → finished, winner → oponente.
  Future<void> resignMatch(String matchId, String playerId);
}

/// Implementação usando Supabase.
final class GameRemoteDataSourceImpl implements GameRemoteDataSource {
  const GameRemoteDataSourceImpl(this._supabase);

  final SupabaseClient _supabase;

  @override
  Future<GameStateModel> createMatch({
    required String mode,
    required String player1Id,
    String? player2Id,
    String? botDifficulty,
    int timeControlS = 300,
  }) async {
    try {
      final timeMsLeft = timeControlS * 1000;
      final data = await _supabase.from('matches').insert({
        'player1_id': player1Id,
        'player2_id': player2Id,
        'mode': mode,
        'status': mode == 'offline' ? 'active' : 'waiting',
        'board_state': _defaultBoardState(),
        'current_turn': player1Id,
        'time_control_s': timeControlS,
        'p1_time_left_ms': timeMsLeft,
        'p2_time_left_ms': timeMsLeft,
        'bot_difficulty': botDifficulty,
        'started_at': mode == 'offline'
            ? DateTime.now().toIso8601String()
            : null,
      }).select().single();
      return GameStateModel.fromJson(data);
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<GameStateModel> getMatch(String matchId) async {
    try {
      final data = await _supabase
          .from('matches')
          .select()
          .eq('id', matchId)
          .single();
      return GameStateModel.fromJson(data);
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<void> submitMove({
    required String matchId,
    required String playerId,
    required MoveModel move,
    required GameStateEntity newState,
  }) async {
    try {
      await _supabase.rpc<void>('submit_move', params: {
        'p_match_id': matchId,
        'p_player_id': playerId,
        'p_move_number': move.moveNumber,
        'p_move_type': move.moveType,
        'p_payload': move.payload,
        'p_new_board_state': GameMapper.boardStateToJson(newState),
        'p_next_turn_player_id': newState.currentTurnPlayerId,
        'p_winner_id': newState.winnerId,
      });
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<List<MoveModel>> getMovesFrom(
    String matchId,
    int fromMoveNumber,
  ) async {
    try {
      final data = await _supabase
          .from('moves')
          .select()
          .eq('match_id', matchId)
          .gte('move_number', fromMoveNumber)
          .order('move_number');
      return data.map(MoveModel.fromJson).toList();
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Stream<GameStateModel> watchMatch(String matchId) {
    return _supabase
        .from('matches')
        .stream(primaryKey: ['id'])
        .eq('id', matchId)
        .map((rows) {
          if (rows.isEmpty) {
            throw const SupabaseException('Partida não encontrada');
          }
          return GameStateModel.fromJson(rows.first);
        });
  }

  @override
  Future<void> resignMatch(String matchId, String playerId) async {
    try {
      final match = await getMatch(matchId);
      final winnerId = match.player1Id == playerId
          ? match.player2Id
          : match.player1Id;

      await _supabase.from('matches').update({
        'status': 'finished',
        'winner_id': winnerId,
        'finished_at': DateTime.now().toIso8601String(),
      }).eq('id', matchId);
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  Map<String, dynamic> _defaultBoardState() => {
        'p1': {'col': 4, 'row': 0},
        'p2': {'col': 4, 'row': 8},
        'walls': <Map<String, dynamic>>[],
        'p1_walls_left': 10,
        'p2_walls_left': 10,
        'move_count': 0,
      };
}
