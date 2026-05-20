import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/features/game/domain/entities/board_entity.dart';
import 'package:quoridor/features/game/domain/entities/wall_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/game_status.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';

part 'game_state_entity.freezed.dart';

/// Estado completo de uma partida de Quoridor.
///
/// Invariantes:
///   - Jogador 1 inicia em (4, 0), alvo linha 8
///   - Jogador 2 inicia em (4, 8), alvo linha 0
///   - Cada jogador começa com 10 paredes (2P)
///   - [currentTurnPlayerId] alterna a cada jogada
///   - [status] segue o ciclo: waiting → active → finished|abandoned
///   - [botDifficulty] não-nulo apenas em modo offline
@freezed
abstract class GameStateEntity with _$GameStateEntity {
  const factory GameStateEntity({
    required String matchId,
    required GameMode mode,
    required String player1Id,
    required String player2Id,
    required Position player1Position,
    required Position player2Position,
    required List<WallEntity> placedWalls,
    required int player1WallsLeft,
    required int player2WallsLeft,
    required String currentTurnPlayerId,
    required GameStatus status,
    required int player1TimeMsLeft,
    required int player2TimeMsLeft,
    required int moveCount,
    String? winnerId,
    BotDifficulty? botDifficulty,
  }) = _GameStateEntity;

  const GameStateEntity._();

  /// Se é o turno do jogador 1.
  bool get isPlayer1Turn => currentTurnPlayerId == player1Id;

  /// Posição do jogador que deve jogar agora.
  Position get currentPlayerPosition =>
      isPlayer1Turn ? player1Position : player2Position;

  /// Posição do oponente do jogador atual.
  Position get opponentPosition =>
      isPlayer1Turn ? player2Position : player1Position;

  /// Paredes restantes do jogador atual.
  int get currentPlayerWallsLeft =>
      isPlayer1Turn ? player1WallsLeft : player2WallsLeft;

  /// Se a partida está ativa.
  bool get isActive => status == GameStatus.active;

  /// Se a partida terminou.
  bool get isFinished =>
      status == GameStatus.finished || status == GameStatus.abandoned;

  /// Cria [BoardEntity] a partir das paredes colocadas.
  BoardEntity get board => BoardEntity(walls: placedWalls);

  /// Retorna a posição de um jogador pelo ID.
  Position playerPosition(String playerId) =>
      playerId == player1Id ? player1Position : player2Position;

  /// Retorna as paredes restantes de um jogador pelo ID.
  int wallsLeft(String playerId) =>
      playerId == player1Id ? player1WallsLeft : player2WallsLeft;

  /// Linha-alvo de um jogador (onde ele precisa chegar para vencer).
  int targetRow(String playerId) => playerId == player1Id ? 8 : 0;
}
