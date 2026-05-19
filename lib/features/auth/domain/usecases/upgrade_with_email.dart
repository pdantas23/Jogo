import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

/// Parâmetros para conversão de conta anônima em registrada via email.
class UpgradeWithEmailParams {
  const UpgradeWithEmailParams({
    required this.email,
    required this.password,
    required this.username,
  });

  final String email;
  final String password;
  final String username;
}

/// Converte conta anônima em registrada via email + senha.
///
/// Pré-condição: usuário atual é anônimo
/// ([UserEntity.isAnonymous] == true).
///
/// Pós-condição: mesmo UUID preservado, [UserEntity.isAnonymous] == false,
/// [UserEntity.canPlayRanked] == true, histórico de partidas mantido.
///
/// Possíveis falhas: [AccountLinkFailure] (email já em uso),
/// [ServerFailure], [NetworkFailure].
class UpgradeWithEmail {
  const UpgradeWithEmail(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserEntity>> call(
    UpgradeWithEmailParams params,
  ) =>
      _repository.upgradeWithEmail(
        email: params.email,
        password: params.password,
        username: params.username,
      );
}
