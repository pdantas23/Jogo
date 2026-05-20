import 'dart:math';

import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/matchmaking/domain/entities/match_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Contrato do datasource remoto de matchmaking.
abstract interface class MatchmakingRemoteDataSource {
  /// Insere na fila e invoca a Edge Function.
  Future<void> joinQueue({
    required String playerId,
    required int elo,
    required String mode,
  });

  /// Remove da fila.
  Future<void> leaveQueue(String playerId);

  /// Stream de matches onde o jogador participa.
  Stream<MatchEntity?> watchForMatch(String playerId);

  /// Cria sala privada.
  Future<MatchEntity> createPrivateRoom(String playerId);

  /// Entra na sala privada. Retorna match atualizado.
  Future<MatchEntity> joinPrivateRoom({
    required String roomCode,
    required String playerId,
  });
}

/// Implementação usando Supabase.
final class MatchmakingRemoteDataSourceImpl
    implements MatchmakingRemoteDataSource {
  const MatchmakingRemoteDataSourceImpl(this._supabase);

  final SupabaseClient _supabase;

  static const _roomCodeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const _roomCodeLength = 6;
  static const _roomExpiryMinutes = 10;

  @override
  Future<void> joinQueue({
    required String playerId,
    required int elo,
    required String mode,
  }) async {
    try {
      // Inserir na fila
      await _supabase.from('matchmaking_queue').upsert({
        'player_id': playerId,
        'elo': elo,
        'mode': mode,
      });

      // Invocar Edge Function para tentar parear
      await _supabase.functions.invoke(
        'matchmaking',
        body: {
          'player_id': playerId,
          'mode': mode,
          'elo': elo,
        },
      );
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    } on FunctionException catch (e) {
      throw SupabaseException(
        e.reasonPhrase ?? 'Erro na Edge Function',
      );
    }
  }

  @override
  Future<void> leaveQueue(String playerId) async {
    try {
      await _supabase
          .from('matchmaking_queue')
          .delete()
          .eq('player_id', playerId);
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Stream<MatchEntity?> watchForMatch(String playerId) {
    // Observa matches com status active onde o jogador participa
    return _supabase
        .from('matches')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map((rows) {
          final match = rows.where((r) {
            final p1 = r['player1_id'] as String?;
            final p2 = r['player2_id'] as String?;
            final status = r['status'] as String?;
            return (p1 == playerId || p2 == playerId) &&
                status == 'active';
          }).lastOrNull;

          if (match == null) return null;
          return _rowToEntity(match);
        });
  }

  @override
  Future<MatchEntity> createPrivateRoom(String playerId) async {
    try {
      final roomCode = _generateRoomCode();
      final boardState = _defaultBoardState();

      final data = await _supabase.from('matches').insert({
        'player1_id': playerId,
        'status': 'waiting',
        'mode': 'casual',
        'room_code': roomCode,
        'board_state': boardState,
        'current_turn': playerId,
      }).select().single();

      return _rowToEntity(data);
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<MatchEntity> joinPrivateRoom({
    required String roomCode,
    required String playerId,
  }) async {
    try {
      // Buscar sala
      final rows = await _supabase
          .from('matches')
          .select()
          .eq('room_code', roomCode.toUpperCase())
          .eq('status', 'waiting');

      if (rows.isEmpty) {
        throw const SupabaseException('Sala não encontrada');
      }

      final match = rows.first;
      final createdAt = DateTime.parse(
        match['created_at'] as String,
      );

      // Verificar expiração (10 min)
      if (DateTime.now().difference(createdAt).inMinutes >=
          _roomExpiryMinutes) {
        throw const SupabaseException('Sala expirada');
      }

      // Entrar na sala
      final updated = await _supabase
          .from('matches')
          .update({
            'player2_id': playerId,
            'status': 'active',
            'started_at': DateTime.now().toIso8601String(),
          })
          .eq('id', match['id'] as String)
          .select()
          .single();

      return _rowToEntity(updated);
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  // ---- Helpers ----

  String _generateRoomCode() {
    final rng = Random.secure();
    return String.fromCharCodes(
      List.generate(
        _roomCodeLength,
        (_) => _roomCodeChars.codeUnitAt(
          rng.nextInt(_roomCodeChars.length),
        ),
      ),
    );
  }

  Map<String, dynamic> _defaultBoardState() => {
        'p1': {'col': 4, 'row': 0},
        'p2': {'col': 4, 'row': 8},
        'walls': <Map<String, dynamic>>[],
        'p1_walls_left': 10,
        'p2_walls_left': 10,
        'move_count': 0,
      };

  MatchEntity _rowToEntity(Map<String, dynamic> row) {
    return MatchEntity(
      id: row['id'] as String,
      player1Id: row['player1_id'] as String,
      player2Id: row['player2_id'] as String?,
      status: _parseStatus(row['status'] as String),
      mode: _parseMode(row['mode'] as String),
      roomCode: row['room_code'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  GameStatus _parseStatus(String s) => switch (s) {
        'waiting' => GameStatus.waiting,
        'active' => GameStatus.active,
        'finished' => GameStatus.finished,
        'abandoned' => GameStatus.abandoned,
        _ => GameStatus.waiting,
      };

  GameMode _parseMode(String s) => switch (s) {
        'casual' => GameMode.casual,
        'ranked' => GameMode.ranked,
        _ => GameMode.casual,
      };
}
