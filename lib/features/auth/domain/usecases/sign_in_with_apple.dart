import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

/// Autentica ou converte conta anônima via Apple Sign-In.
///
/// Pré-condição: Sign In with Apple habilitado no App Store Connect e Xcode.
/// Obrigatório para apps na App Store que oferecem login social.
/// Pós-condição: [UserEntity.isAnonymous] == false, [UserEntity.canPlayRanked]
/// == true.
class SignInWithApple {
  const SignInWithApple(this._repository);

  final AuthRepository _repository;

  /// Retorna [SignInFailure] se o usuário cancelar ou a capability
  /// não estiver configurada.
  Future<Either<Failure, UserEntity>> call() =>
      _repository.signInWithApple();
}
