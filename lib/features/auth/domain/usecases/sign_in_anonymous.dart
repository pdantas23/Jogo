import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

/// Cria ou retoma sessão anônima.
///
/// Chamado automaticamente na SplashScreen se não há sessão ativa.
/// O app nunca força criação de conta — este use case é o ponto de entrada.
class SignInAnonymous {
  const SignInAnonymous(this._repository);

  final AuthRepository _repository;

  /// Retorna [UserEntity] com [UserEntity.isAnonymous] == true.
  Future<Either<Failure, UserEntity>> call() =>
      _repository.signInAnonymous();
}
