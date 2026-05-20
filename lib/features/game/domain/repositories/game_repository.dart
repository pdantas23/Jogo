import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/data/models/move_model.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';

/// Contrato do repositório de partidas.
///
/// Responsável por persistência e comunicação com backend.
/// Toda operação retorna `Either` — nunca lança exceção para o domínio.
/// A implementação concreta fica em `GameRepositoryImpl` na camada data (T09).
abstract interface class GameRepository {
  /// Cria uma nova partida e persiste o estado inicial.
  Future<Either<Failure, GameStateEntity>> createMatch(
    GameStateEntity initialState,
  );

  /// Busca uma partida pelo ID.
  Future<Either<Failure, GameStateEntity>> getMatch(String matchId);

  /// Persiste o estado atualizado da partida após uma jogada.
  Future<Either<Failure, GameStateEntity>> updateMatch(
    GameStateEntity state,
  );

  /// Submete um movimento via RPC (transação atômica).
  Future<Either<Failure, Unit>> submitMove({
    required String matchId,
    required String playerId,
    required MoveModel move,
    required GameStateEntity newState,
  });

  /// Marca desistência da partida.
  Future<Either<Failure, Unit>> resignMatch(
    String matchId,
    String playerId,
  );

  /// Stream de atualizações em tempo real de uma partida.
  ///
  /// Usado para receber movimentos do adversário via Supabase Realtime.
  Stream<Either<Failure, GameStateEntity>> watchMatch(String matchId);
}
