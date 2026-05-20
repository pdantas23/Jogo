import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/game/data/models/move_model.dart';
import 'package:quoridor/features/game/domain/entities/game_state_entity.dart';
import 'package:quoridor/features/game/domain/repositories/game_repository.dart';
import 'package:quoridor/features/game/domain/services/bot_service.dart';
import 'package:quoridor/features/game/domain/services/game_action.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';
import 'package:quoridor/features/game/domain/usecases/initialize_game.dart';
import 'package:quoridor/features/game/domain/usecases/move_pawn.dart';
import 'package:quoridor/features/game/domain/usecases/place_wall.dart';
import 'package:quoridor/features/game/domain/usecases/resign_game.dart';
import 'package:quoridor/features/game/domain/usecases/validate_wall_placement.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/interaction_mode.dart';
import 'package:quoridor/features/game/domain/value_objects/position.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_orientation.dart';
import 'package:quoridor/features/game/domain/value_objects/wall_placement.dart';

part 'game_notifier.freezed.dart';

/// Estado da partida na camada de apresentação.
@freezed
abstract class GameState with _$GameState {
  /// Sem partida ativa.
  const factory GameState.initial() = GameInitial;

  /// Carregando / inicializando partida.
  const factory GameState.loading() = GameLoading;

  /// Partida em andamento.
  const factory GameState.active({
    required GameStateEntity game,
    required bool isMyTurn,
    required InteractionMode interactionMode,
    required List<Position> validMoves,
    Position? wallPreviewPosition,
    WallOrientation? wallPreviewOrientation,
  }) = GameActive;

  /// Partida finalizada.
  const factory GameState.finished({
    required GameStateEntity game,
    required String winnerId,
    required bool iWon,
    int? eloChange,
  }) = GameFinished;

  /// Erro irrecuperável.
  const factory GameState.error(Failure failure) = GameError;
}

/// Notifier central da partida.
///
/// Coordena use cases, repository e bot service.
/// Nunca acessa Supabase diretamente — usa [GameRepository].
class GameNotifier extends StateNotifier<GameState> {
  GameNotifier({
    required InitializeGame initializeGame,
    required MovePawn movePawn,
    required PlaceWall placeWall,
    required ValidateWallPlacement validateWallPlacement,
    required GetValidPawnMoves getValidPawnMoves,
    required ResignGame resignGame,
    required GameRepository repository,
    required BotService botService,
    required String currentUserId,
  })  : _initializeGame = initializeGame,
        _movePawn = movePawn,
        _placeWall = placeWall,
        _validateWall = validateWallPlacement,
        _getValidMoves = getValidPawnMoves,
        _resignGame = resignGame,
        _repository = repository,
        _botService = botService,
        _currentUserId = currentUserId,
        super(const GameState.initial());

  final InitializeGame _initializeGame;
  final MovePawn _movePawn;
  final PlaceWall _placeWall;
  final ValidateWallPlacement _validateWall;
  final GetValidPawnMoves _getValidMoves;
  final ResignGame _resignGame;
  final GameRepository _repository;
  final BotService _botService;
  final String _currentUserId;

  StreamSubscription<dynamic>? _realtimeSub;

  // ------------------------------------------------------------------
  // Lifecycle
  // ------------------------------------------------------------------

  /// Inicia uma nova partida.
  Future<void> startGame(
    GameMode mode, {
    BotDifficulty? difficulty,
    String? matchId,
    String? opponentId,
  }) async {
    state = const GameState.loading();

    final botId = mode == GameMode.offline
        ? 'bot-${difficulty?.name ?? 'easy'}'
        : (opponentId ?? '');

    final result = _initializeGame(
      InitializeGameParams(
        matchId: matchId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        mode: mode,
        player1Id: _currentUserId,
        player2Id: botId,
        botDifficulty: difficulty,
      ),
    );

    await result.fold(
      (f) async => state = GameState.error(f),
      (game) async {
        await _repository.createMatch(game);
        _emitActive(game);
        if (mode != GameMode.offline) {
          _subscribeRealtime(game.matchId);
        }
      },
    );
  }

  @override
  void dispose() {
    unawaited(_realtimeSub?.cancel());
    super.dispose();
  }

  // ------------------------------------------------------------------
  // Interação do jogador
  // ------------------------------------------------------------------

  /// Toque numa célula do tabuleiro.
  Future<void> onCellTapped(Position pos) async {
    final current = state;
    if (current is! GameActive) return;
    if (!current.isMyTurn) return;
    if (current.interactionMode != InteractionMode.movePawn) return;
    if (!current.validMoves.contains(pos)) return;

    final result = _movePawn(
      MovePawnParams(
        state: current.game,
        playerId: _currentUserId,
        targetPosition: pos,
      ),
    );

    await result.fold(
      (f) async => state = GameState.error(f),
      (newGame) => _afterHumanMove(current.game, newGame, 'pawn', {
        'to': {'col': pos.col, 'row': pos.row},
      }),
    );
  }

  /// Toque num slot de parede.
  Future<void> onWallSlotTapped(WallPlacement placement) async {
    final current = state;
    if (current is! GameActive) return;
    if (!current.isMyTurn) return;
    if (current.interactionMode != InteractionMode.placeWall) return;

    final result = _placeWall(
      PlaceWallParams(
        state: current.game,
        playerId: _currentUserId,
        placement: placement,
      ),
    );

    await result.fold(
      (f) async {
        // Parede inválida — não é erro fatal, apenas ignora
      },
      (newGame) => _afterHumanMove(current.game, newGame, 'wall', {
        'col': placement.position.col,
        'row': placement.position.row,
        'orientation':
            placement.orientation == WallOrientation.horizontal
                ? 'h'
                : 'v',
      }),
    );
  }

  /// Alterna entre modo mover peão e colocar parede.
  void toggleInteractionMode() {
    final current = state;
    if (current is! GameActive) return;
    if (!current.isMyTurn) return;

    final newMode = current.interactionMode == InteractionMode.movePawn
        ? InteractionMode.placeWall
        : InteractionMode.movePawn;

    state = current.copyWith(
      interactionMode: newMode,
      wallPreviewPosition: null,
      wallPreviewOrientation: null,
    );
  }

  /// Atualiza preview de parede (hover/drag).
  void updateWallPreview(Position? pos, WallOrientation? orient) {
    final current = state;
    if (current is! GameActive) return;

    state = current.copyWith(
      wallPreviewPosition: pos,
      wallPreviewOrientation: orient,
    );
  }

  /// Valida se preview de parede atual é válida.
  bool isWallPreviewValid() {
    final current = state;
    if (current is! GameActive) return false;
    if (current.wallPreviewPosition == null) return false;

    final wp = WallPlacement(
      position: current.wallPreviewPosition!,
      orientation:
          current.wallPreviewOrientation ?? WallOrientation.horizontal,
    );

    return _validateWall(
      ValidateWallPlacementParams(
        placement: wp,
        existingWalls: current.game.placedWalls,
        player1Position: current.game.player1Position,
        player2Position: current.game.player2Position,
        player1Id: current.game.player1Id,
        player2Id: current.game.player2Id,
      ),
    ).isRight();
  }

  /// Desistir da partida.
  Future<void> resign() async {
    final current = state;
    if (current is! GameActive) return;

    final result = _resignGame(
      ResignGameParams(
        state: current.game,
        resigningPlayerId: _currentUserId,
      ),
    );

    await result.fold(
      (f) async => state = GameState.error(f),
      (newGame) async {
        if (current.game.mode != GameMode.offline) {
          await _repository.resignMatch(
            current.game.matchId,
            _currentUserId,
          );
        }
        _emitFinished(newGame);
      },
    );
  }

  // ------------------------------------------------------------------
  // Timer — chamado externamente pelo TimerProvider
  // ------------------------------------------------------------------

  /// Atualiza o tempo restante do jogador ativo.
  void tickTimer() {
    final current = state;
    if (current is! GameActive) return;
    if (!current.game.isActive) return;

    final game = current.game;
    final isP1Turn = game.isPlayer1Turn;
    final newP1 =
        isP1Turn ? (game.player1TimeMsLeft - 1000) : game.player1TimeMsLeft;
    final newP2 =
        isP1Turn ? game.player2TimeMsLeft : (game.player2TimeMsLeft - 1000);

    if (newP1 <= 0 || newP2 <= 0) {
      unawaited(resign());
      return;
    }

    final updated = game.copyWith(
      player1TimeMsLeft: newP1,
      player2TimeMsLeft: newP2,
    );

    _emitActive(updated);
  }

  // ------------------------------------------------------------------
  // Realtime (online)
  // ------------------------------------------------------------------

  void _subscribeRealtime(String matchId) {
    unawaited(_realtimeSub?.cancel());
    _realtimeSub = _repository.watchMatch(matchId).listen(
      (either) {
        either.fold(
          (f) => state = GameState.error(f),
          _onRemoteUpdate,
        );
      },
    );
  }

  /// Callback do stream Realtime.
  ///
  /// Estado já validado pelo servidor — atualiza diretamente.
  void _onRemoteUpdate(GameStateEntity remoteGame) {
    if (remoteGame.isFinished) {
      _emitFinished(remoteGame);
      return;
    }
    _emitActive(remoteGame);
  }

  // ------------------------------------------------------------------
  // Bot (offline)
  // ------------------------------------------------------------------

  Future<void> _scheduleBotMove(GameStateEntity game) async {
    if (game.mode != GameMode.offline) return;
    if (game.isFinished) return;
    if (game.currentTurnPlayerId == _currentUserId) return;

    // Delay visual por dificuldade
    final delay = switch (game.botDifficulty) {
      BotDifficulty.easy => const Duration(milliseconds: 300),
      BotDifficulty.medium => const Duration(milliseconds: 500),
      BotDifficulty.hard || null => const Duration(milliseconds: 800),
    };
    await Future<void>.delayed(delay);

    // Verificar se estado ainda é válido após delay
    if (state is! GameActive) return;

    final result = await _botService.computeMove(game);

    await result.fold(
      (f) async => state = GameState.error(f),
      (action) async {
        final newGame = applyAction(game, action);
        if (newGame == null) return;

        await _repository.updateMatch(newGame);
        if (newGame.isFinished) {
          _emitFinished(newGame);
        } else {
          _emitActive(newGame);
        }
      },
    );
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  Future<void> _afterHumanMove(
    GameStateEntity oldGame,
    GameStateEntity newGame,
    String moveType,
    Map<String, dynamic> payload,
  ) async {
    // Persistir via RPC (online) ou local (offline)
    await _repository.submitMove(
      matchId: oldGame.matchId,
      playerId: _currentUserId,
      move: MoveModel(
        matchId: oldGame.matchId,
        playerId: _currentUserId,
        moveNumber: oldGame.moveCount + 1,
        moveType: moveType,
        payload: payload,
      ),
      newState: newGame,
    );

    if (newGame.isFinished) {
      _emitFinished(newGame);
      return;
    }

    _emitActive(newGame);

    // Agendar bot se offline
    if (newGame.mode == GameMode.offline) {
      unawaited(_scheduleBotMove(newGame));
    }
  }

  void _emitActive(GameStateEntity game) {
    final isMyTurn = game.currentTurnPlayerId == _currentUserId;

    final validMoves = isMyTurn
        ? _getValidMoves(
            GetValidPawnMovesParams(
              currentPosition: game.currentPlayerPosition,
              opponentPosition: game.opponentPosition,
              walls: game.placedWalls,
            ),
          )
        : <Position>[];

    state = GameState.active(
      game: game,
      isMyTurn: isMyTurn,
      interactionMode: InteractionMode.movePawn,
      validMoves: validMoves,
    );
  }

  void _emitFinished(GameStateEntity game) {
    unawaited(_realtimeSub?.cancel());
    _realtimeSub = null;

    state = GameState.finished(
      game: game,
      winnerId: game.winnerId ?? '',
      iWon: game.winnerId == _currentUserId,
    );
  }
}
