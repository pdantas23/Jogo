import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

/// Encerra a sessão atual do usuário.
///
/// Após sign out, a SplashScreen detecta ausência de sessão e chama
/// `SignInAnonymous` automaticamente — o usuário nunca fica sem identidade.
class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.signOut();
}
