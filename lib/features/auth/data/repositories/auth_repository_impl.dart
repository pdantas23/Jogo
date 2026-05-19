import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/core/services/logger_service.dart';
import 'package:quoridor/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:quoridor/features/auth/data/mappers/user_mapper.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

/// Implementação do [AuthRepository].
///
/// Coordena [AuthRemoteDataSource] e [NetworkInfo].
/// Captura todas as exceções da camada data e converte em [Failure].
final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required NetworkInfo network,
  })  : _remote = remote,
        _network = network;

  final AuthRemoteDataSource _remote;
  final NetworkInfo _network;

  @override
  Future<Either<Failure, UserEntity>> signInAnonymous() =>
      _run(() async => UserMapper.toEntity(await _remote.signInAnonymous()));

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() =>
      _run(() async => UserMapper.toEntity(await _remote.signInWithGoogle()));

  @override
  Future<Either<Failure, UserEntity>> signInWithApple() =>
      _run(() async => UserMapper.toEntity(await _remote.signInWithApple()));

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailPassword({
    required String email,
    required String password,
  }) =>
      _run(
        () async => UserMapper.toEntity(
          await _remote.signInWithEmailPassword(
            email: email,
            password: password,
          ),
        ),
      );

  @override
  Future<Either<Failure, UserEntity>> upgradeWithEmail({
    required String email,
    required String password,
    required String username,
  }) =>
      _run(
        () async => UserMapper.toEntity(
          await _remote.upgradeWithEmail(
            email: email,
            password: password,
            username: username,
          ),
        ),
      );

  @override
  Future<Either<Failure, Unit>> signOut() => _run(() async {
        await _remote.signOut();
        return unit;
      });

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() =>
      _run(() async {
        final model = await _remote.getCurrentUser();
        return model != null ? UserMapper.toEntity(model) : null;
      });

  @override
  Stream<Either<Failure, UserEntity?>> watchAuthState() {
    return _remote.watchAuthState().map(
          (model) => Right<Failure, UserEntity?>(
            model != null ? UserMapper.toEntity(model) : null,
          ),
        );
  }

  /// Executa [fn] com tratamento centralizado de erros.
  Future<Either<Failure, T>> _run<T>(Future<T> Function() fn) async {
    if (!await _network.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      return Right(await fn());
    } on SupabaseException catch (e) {
      AppLogger.error('[Auth] SupabaseException: ${e.message}');
      if (e.message.contains('already registered') ||
          e.message.contains('already in use')) {
        return Left(AccountLinkFailure(e.message));
      }
      if (e.message.contains('not authorized') ||
          e.message.contains('JWT')) {
        return const Left(UnauthorizedFailure());
      }
      return Left(SignInFailure(e.message));
    } on Exception catch (e, st) {
      AppLogger.error('[Auth] Exception inesperada', extra: e, stackTrace: st);
      return Left(ServerFailure(e.toString()));
    }
  }
}
