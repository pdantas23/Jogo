import 'package:flutter/foundation.dart';

/// Hierarquia de falhas do domínio.
///
/// Todas as falhas estendem [Failure]. Use cases retornam
/// `Either<Failure, T>` — nunca lançam exceções.
@immutable
sealed class Failure {
  const Failure(this.message);

  /// Mensagem legível para logs e debug.
  final String message;
}

// ---------------------------------------------------------------------------
// Rede
// ---------------------------------------------------------------------------

/// Dispositivo sem conexão com a internet.
@immutable
final class NetworkFailure extends Failure {
  const NetworkFailure() : super('Sem conexão com a internet');
}

/// Requisição excedeu o tempo limite.
@immutable
final class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('Tempo de requisição esgotado');
}

// ---------------------------------------------------------------------------
// Servidor
// ---------------------------------------------------------------------------

/// Erro genérico retornado pelo servidor.
@immutable
final class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Operação não autorizada (token inválido ou expirado).
@immutable
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure() : super('Não autorizado');
}

// ---------------------------------------------------------------------------
// Autenticação
// ---------------------------------------------------------------------------

/// Falha no processo de login/registro.
@immutable
final class SignInFailure extends Failure {
  const SignInFailure(super.message);
}

/// Falha ao vincular identidade (anônimo → registrado).
@immutable
final class AccountLinkFailure extends Failure {
  const AccountLinkFailure(super.message);
}

// ---------------------------------------------------------------------------
// Posição
// ---------------------------------------------------------------------------

/// Coordenadas fora do tabuleiro (col/row devem ser 0–8).
@immutable
final class InvalidPositionFailure extends Failure {
  const InvalidPositionFailure() : super('Posição fora do tabuleiro');
}

// ---------------------------------------------------------------------------
// Jogo
// ---------------------------------------------------------------------------

/// Operação tentada em partida que não está ativa.
@immutable
final class GameNotActiveFailure extends Failure {
  const GameNotActiveFailure() : super('Partida não está ativa');
}

/// Movimento de peão inválido (célula não alcançável).
@immutable
final class InvalidMovementFailure extends Failure {
  const InvalidMovementFailure() : super('Movimento inválido');
}

/// Posição de parede inválida (fora do tabuleiro ou sobreposição).
@immutable
final class InvalidWallPlacementFailure extends Failure {
  const InvalidWallPlacementFailure() : super('Posição de parede inválida');
}

/// Parede bloquearia o caminho de algum jogador (BFS falhou).
@immutable
final class WallBlocksPathFailure extends Failure {
  const WallBlocksPathFailure()
      : super('Essa parede bloquearia o caminho de um jogador');
}

/// Jogador tentou agir fora do seu turno.
@immutable
final class NotYourTurnFailure extends Failure {
  const NotYourTurnFailure() : super('Não é sua vez');
}

/// Jogador tentou colocar parede sem ter paredes restantes.
@immutable
final class NoWallsLeftFailure extends Failure {
  const NoWallsLeftFailure() : super('Sem paredes restantes');
}

/// Anônimo tentou entrar em ranked.
@immutable
final class RankedNotAllowedFailure extends Failure {
  const RankedNotAllowedFailure()
      : super('Apenas jogadores registrados podem jogar ranked');
}

/// Jogador já está na fila de matchmaking.
@immutable
final class AlreadyInQueueFailure extends Failure {
  const AlreadyInQueueFailure() : super('Já está na fila');
}

/// Partida não encontrada no banco.
@immutable
final class MatchNotFoundFailure extends Failure {
  const MatchNotFoundFailure() : super('Partida não encontrada');
}

// ---------------------------------------------------------------------------
// Cache
// ---------------------------------------------------------------------------

/// Erro de leitura/escrita no cache local (Hive).
@immutable
final class CacheFailure extends Failure {
  const CacheFailure(super.message);
}
