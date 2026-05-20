import 'package:quoridor/core/errors/exceptions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Contrato do datasource remoto de ranking.
abstract interface class RankingRemoteDataSource {
  /// Leaderboard paginado (não-anônimos, ELO desc).
  Future<List<Map<String, dynamic>>> getLeaderboard({
    required int from,
    required int to,
  });

  /// Perfil de um jogador.
  Future<Map<String, dynamic>> getPlayerProfile(String userId);

  /// Posição no ranking (count de ELO acima do jogador).
  Future<int> getMyRank(String userId);

  /// Histórico de partidas finalizadas.
  Future<List<Map<String, dynamic>>> getMatchHistory(
    String userId, {
    required int limit,
  });

  /// Invoca Edge Function elo-update.
  Future<Map<String, dynamic>> updateElo(String matchId);
}

/// Implementação usando Supabase.
final class RankingRemoteDataSourceImpl
    implements RankingRemoteDataSource {
  const RankingRemoteDataSourceImpl(this._supabase);

  final SupabaseClient _supabase;

  @override
  Future<List<Map<String, dynamic>>> getLeaderboard({
    required int from,
    required int to,
  }) async {
    try {
      final data = await _supabase
          .from('profiles')
          .select('id, username, avatar_url, elo, wins, losses')
          .eq('is_anonymous', false)
          .order('elo', ascending: false)
          .range(from, to);
      return data;
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<Map<String, dynamic>> getPlayerProfile(
    String userId,
  ) async {
    try {
      final data = await _supabase
          .from('profiles')
          .select('id, username, avatar_url, elo, wins, losses')
          .eq('id', userId)
          .single();
      return data;
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<int> getMyRank(String userId) async {
    try {
      // Busca ELO do jogador
      final profile = await _supabase
          .from('profiles')
          .select('elo')
          .eq('id', userId)
          .single();
      final myElo = profile['elo'] as int;

      // Conta quantos têm ELO maior
      final result = await _supabase
          .from('profiles')
          .select()
          .eq('is_anonymous', false)
          .gt('elo', myElo);
      return (result as List<dynamic>).length + 1;
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getMatchHistory(
    String userId, {
    required int limit,
  }) async {
    try {
      final data = await _supabase
          .from('match_history_view')
          .select()
          .or('player1_id.eq.$userId,player2_id.eq.$userId')
          .order('finished_at', ascending: false)
          .limit(limit);
      return data;
    } on PostgrestException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<Map<String, dynamic>> updateElo(String matchId) async {
    try {
      final response = await _supabase.functions.invoke(
        'elo-update',
        body: {'match_id': matchId},
      );
      return response.data as Map<String, dynamic>;
    } on FunctionException catch (e) {
      throw SupabaseException(
        e.reasonPhrase ?? 'Erro no cálculo de ELO',
      );
    }
  }
}
