import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/core/services/logger_service.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/matchmaking/data/datasources/matchmaking_remote_datasource.dart';
import 'package:quoridor/features/matchmaking/domain/entities/match_entity.dart';
import 'package:quoridor/features/matchmaking/domain/repositories/matchmaking_repository.dart';

/// Implementação do [MatchmakingRepository].
final class MatchmakingRepositoryImpl implements MatchmakingRepository {
  const MatchmakingRepositoryImpl({
    required MatchmakingRemoteDataSource remote,
    required NetworkInfo network,
  })  : _remote = remote,
        _network = network;

  final MatchmakingRemoteDataSource _remote;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, Unit>> joinQueue({
    required String playerId,
    required int elo,
    required GameMode mode,
  }) =>
      _run(() async {
        await _remote.joinQueue(
          playerId: playerId,
          elo: elo,
          mode: mode.name,
        );
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> leaveQueue(String playerId) =>
      _run(() async {
        await _remote.leaveQueue(playerId);
        return unit;
      });

  @override
  Stream<Either<Failure, MatchEntity?>> watchForMatch(
    String playerId,
  ) {
    return _remote.watchForMatch(playerId).map(
          Right<Failure, MatchEntity?>.new,
        );
  }

  @override
  Future<Either<Failure, MatchEntity>> createPrivateRoom(
    String playerId,
  ) =>
      _run(() => _remote.createPrivateRoom(playerId));

  @override
  Future<Either<Failure, MatchEntity>> joinPrivateRoom({
    required String roomCode,
    required String playerId,
  }) =>
      _run(
        () => _remote.joinPrivateRoom(
          roomCode: roomCode,
          playerId: playerId,
        ),
      );

  Future<Either<Failure, T>> _run<T>(Future<T> Function() fn) async {
    if (!await _network.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      return Right(await fn());
    } on SupabaseException catch (e) {
      AppLogger.error(
        '[Matchmaking] SupabaseException: ${e.message}',
      );
      if (e.message.contains('não encontrada') ||
          e.message.contains('not found') ||
          e.message.contains('expirada')) {
        return const Left(MatchNotFoundFailure());
      }
      if (e.message.contains('already') ||
          e.message.contains('duplicate')) {
        return const Left(AlreadyInQueueFailure());
      }
      return Left(ServerFailure(e.message));
    } on Exception catch (e, st) {
      AppLogger.error(
        '[Matchmaking] Exception inesperada',
        extra: e,
        stackTrace: st,
      );
      return Left(ServerFailure(e.toString()));
    }
  }
}
