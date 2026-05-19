import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

/// Parâmetros para login com email e senha.
class SignInWithEmailPasswordParams {
  const SignInWithEmailPasswordParams({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}

/// Autentica usuário registrado via email + senha.
///
/// Pré-condição: usuário possui conta registrada com email/senha.
/// Pós-condição: sessão ativa com [UserEntity.isAnonymous] == false.
///
/// Possíveis falhas: [SignInFailure] (credenciais inválidas),
/// [NetworkFailure], [ServerFailure].
class SignInWithEmailPassword {
  const SignInWithEmailPassword(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserEntity>> call(
    SignInWithEmailPasswordParams params,
  ) =>
      _repository.signInWithEmailPassword(
        email: params.email,
        password: params.password,
      );
}
