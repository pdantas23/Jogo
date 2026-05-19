import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

/// Observa mudanças de autenticação em tempo real.
///
/// Alimenta o `currentUserProvider` na camada presentation.
/// Emite `null` quando o usuário faz logout.
class WatchAuthState {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  /// Retorna um stream que emite a cada mudança de estado de auth.
  Stream<Either<Failure, UserEntity?>> call() =>
      _repository.watchAuthState();
}
