import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

/// Autentica ou converte conta anônima via Google OAuth.
///
/// Pré-condição: Google Sign-In configurado no projeto (SHA-1 Android,
/// GoogleService-Info.plist iOS).
/// Pós-condição: [UserEntity.isAnonymous] == false, [UserEntity.canPlayRanked]
/// == true.
class SignInWithGoogle {
  const SignInWithGoogle(this._repository);

  final AuthRepository _repository;

  /// Retorna [SignInFailure] se o usuário cancelar o fluxo do Google.
  Future<Either<Failure, UserEntity>> call() =>
      _repository.signInWithGoogle();
}
