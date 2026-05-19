import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';

/// Contrato do repositório de autenticação.
///
/// Toda operação retorna `Either` — nunca lança exceção para o domínio.
/// A implementação concreta fica em `AuthRepositoryImpl` na camada data.
abstract interface class AuthRepository {
  /// Cria ou retoma sessão anônima. Chamado automaticamente no app launch.
  Future<Either<Failure, UserEntity>> signInAnonymous();

  /// Autentica via Google OAuth com id_token nativo (google_sign_in).
  Future<Either<Failure, UserEntity>> signInWithGoogle();

  /// Autentica via Apple Sign-In com identity_token nativo.
  Future<Either<Failure, UserEntity>> signInWithApple();

  /// Autentica usuário registrado via email + senha.
  Future<Either<Failure, UserEntity>> signInWithEmailPassword({
    required String email,
    required String password,
  });

  /// Converte conta anônima em registrada via email + senha.
  ///
  /// Preserva o UUID do usuário anônimo — histórico mantido.
  Future<Either<Failure, UserEntity>> upgradeWithEmail({
    required String email,
    required String password,
    required String username,
  });

  /// Encerra a sessão atual.
  Future<Either<Failure, Unit>> signOut();

  /// Retorna o usuário atual ou `null` se não há sessão.
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Stream do estado de autenticação em tempo real.
  ///
  /// Emite `null` quando o usuário faz logout.
  Stream<Either<Failure, UserEntity?>> watchAuthState();
}
