import 'package:dartz/dartz.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/matchmaking/domain/entities/match_entity.dart';
import 'package:quoridor/features/matchmaking/domain/repositories/matchmaking_repository.dart';

/// Cria uma sala privada com código de 6 caracteres.
///
/// Qualquer usuário (inclusive anônimo) pode criar — modo casual implícito.
/// Room expira em 10 minutos se ninguém entrar.
class CreatePrivateRoom {
  const CreatePrivateRoom(this._repository);

  final MatchmakingRepository _repository;

  Future<Either<Failure, MatchEntity>> call(String playerId) =>
      _repository.createPrivateRoom(playerId);
}
