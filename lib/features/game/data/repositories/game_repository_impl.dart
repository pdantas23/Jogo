import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/core/services/logger_service.dart';
import 'package:quoridor/features/game/data/datasources/game_local_datasource.dart';
import 'package:quoridor/features/game/data/datasources/game_remote_datasource.dart';
import 'package:quoridor/features/game/data/mappers/game_mapper.dart';
import 'package:quoridor/features/game/data/models/move_model.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/repositories/game_repository.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';

/// Implementação do [GameRepository].
///
/// Coordena [GameRemoteDataSource], [GameLocalDataSource] e [NetworkInfo].
/// Modo offline ([GameMode.offline]) nunca toca Supabase.
final class GameRepositoryImpl implements GameRepository {
  const GameRepositoryImpl({
    required GameRemoteDataSource remote,
    required GameLocalDataSource local,
    required NetworkInfo network,
  })  : _remote = remote,
        _local = local,
        _network = network;

  final GameRemoteDataSource _remote;
  final GameLocalDataSource _local;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, GameStateEntity>> createMatch(
    GameStateEntity initialState,
  ) async {
    if (initialState.mode == GameMode.offline) {
      return _runLocal(() async {
        final model = GameMapper.toModel(initialState);
        await _local.cacheActiveGame(model);
        return initialState;
      });
    }
    return _runRemote(() async {
      final model = await _remote.createMatch(
        mode: initialState.mode.name,
        player1Id: initialState.player1Id,
        player2Id: initialState.player2Id,
        botDifficulty: initialState.botDifficulty?.name,
        timeControlS: initialState.player1TimeMsLeft ~/ 1000,
      );
      final entity = GameMapper.toEntity(model);
      await _local.cacheActiveGame(model);
      return entity;
    });
  }

  @override
  Future<Either<Failure, GameStateEntity>> getMatch(
    String matchId,
  ) async {
    // Tenta cache local primeiro
    final cached = _local.getActiveGame();
    if (cached != null && cached.id == matchId) {
      return Right(GameMapper.toEntity(cached));
    }

    return _runRemote(() async {
      final model = await _remote.getMatch(matchId);
      await _local.cacheActiveGame(model);
      return GameMapper.toEntity(model);
    });
  }

  @override
  Future<Either<Failure, GameStateEntity>> updateMatch(
    GameStateEntity state,
  ) async {
    if (state.mode == GameMode.offline) {
      return _runLocal(() async {
        final model = GameMapper.toModel(state);
        await _local.cacheActiveGame(model);
        return state;
      });
    }
    return _runRemote(() async {
      // submitMove é chamado separadamente — aqui atualizamos o cache
      final model = GameMapper.toModel(state);
      await _local.cacheActiveGame(model);
      return state;
    });
  }

  /// Submete um movimento via RPC (transação atômica).
  ///
  /// Usado pelo provider — não faz parte da interface genérica
  /// [GameRepository], mas é exposto publicamente para T10.
  Future<Either<Failure, Unit>> submitMove({
    required String matchId,
    required String playerId,
    required MoveModel move,
    required GameStateEntity newState,
  }) async {
    if (newState.mode == GameMode.offline) {
      return _runLocal(() async {
        await _local.cacheActiveGame(GameMapper.toModel(newState));
        return unit;
      });
    }
    return _runRemote(() async {
      await _remote.submitMove(
        matchId: matchId,
        playerId: playerId,
        move: move,
        newState: newState,
      );
      await _local.cacheActiveGame(GameMapper.toModel(newState));
      return unit;
    });
  }

  /// Busca movimentos a partir de [fromMoveNumber] (reconciliação).
  Future<Either<Failure, List<MoveModel>>> getMovesFrom(
    String matchId,
    int fromMoveNumber,
  ) =>
      _runRemote(
        () => _remote.getMovesFrom(matchId, fromMoveNumber),
      );

  /// Marca desistência.
  Future<Either<Failure, Unit>> resignMatch(
    String matchId,
    String playerId,
  ) =>
      _runRemote(() async {
        await _remote.resignMatch(matchId, playerId);
        await _local.clearActiveGame();
        return unit;
      });

  @override
  Stream<Either<Failure, GameStateEntity>> watchMatch(
    String matchId,
  ) {
    return _remote.watchMatch(matchId).asyncMap(
      (model) async {
        await _local.cacheActiveGame(model);
        return Right<Failure, GameStateEntity>(
          GameMapper.toEntity(model),
        );
      },
    ).handleError(
      (Object error) => const Left<Failure, GameStateEntity>(
        ServerFailure('Erro na conexão em tempo real'),
      ),
    );
  }

  /// Executa operação remota com verificação de rede.
  Future<Either<Failure, T>> _runRemote<T>(
    Future<T> Function() fn,
  ) async {
    if (!await _network.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      return Right(await fn());
    } on SupabaseException catch (e) {
      AppLogger.error('[Game] SupabaseException: ${e.message}');
      if (e.message.contains('not found')) {
        return const Left(MatchNotFoundFailure());
      }
      if (e.message.contains('not authorized') ||
          e.message.contains('JWT')) {
        return const Left(UnauthorizedFailure());
      }
      return Left(ServerFailure(e.message));
    } on Exception catch (e, st) {
      AppLogger.error(
        '[Game] Exception inesperada',
        extra: e,
        stackTrace: st,
      );
      return Left(ServerFailure(e.toString()));
    }
  }

  /// Executa operação local (Hive).
  Future<Either<Failure, T>> _runLocal<T>(
    Future<T> Function() fn,
  ) async {
    try {
      return Right(await fn());
    } on HiveException catch (e) {
      AppLogger.error('[Game] HiveException: ${e.message}');
      return Left(CacheFailure(e.message));
    } on Exception catch (e, st) {
      AppLogger.error(
        '[Game] Exception local inesperada',
        extra: e,
        stackTrace: st,
      );
      return Left(CacheFailure(e.toString()));
    }
  }
}
