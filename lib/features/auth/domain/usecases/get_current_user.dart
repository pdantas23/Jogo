import 'package:dartz/dartz.dart';
import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

/// Retorna o usuário da sessão atual de forma pontual (não reativa).
///
/// Para leitura reativa em tempo real, usar `WatchAuthState`.
class GetCurrentUser {
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  /// Retorna `null` se não há sessão ativa.
  Future<Either<Failure, UserEntity?>> call() =>
      _repository.getCurrentUser();
}
