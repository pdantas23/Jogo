import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:quoridor/core/errors/failures.dart';
import 'package:quoridor/features/auth/domain/entities/user_entity.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/matchmaking/domain/entities/match_entity.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/create_private_room.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/join_private_room.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/join_queue.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/leave_queue.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/watch_queue_status.dart';

part 'matchmaking_notifier.freezed.dart';

/// Estado do matchmaking.
@freezed
abstract class MatchmakingState with _$MatchmakingState {
  /// Sem busca ativa.
  const factory MatchmakingState.idle() = MatchmakingIdle;

  /// Buscando oponente na fila.
  const factory MatchmakingState.searching({
    required GameMode mode,
    required Duration elapsed,
  }) = MatchmakingSearching;

  /// Match encontrado — pronto para navegar.
  const factory MatchmakingState.found({
    required MatchEntity match,
  }) = MatchmakingFound;

  /// Sala privada criada — aguardando oponente.
  const factory MatchmakingState.roomCreated({
    required MatchEntity match,
    required String roomCode,
  }) = MatchmakingRoomCreated;

  /// Erro.
  const factory MatchmakingState.error(Failure failure) =
      MatchmakingError;
}

/// Notifier de matchmaking.
class MatchmakingNotifier extends StateNotifier<MatchmakingState> {
  MatchmakingNotifier({
    required JoinQueue joinQueue,
    required LeaveQueue leaveQueue,
    required WatchQueueStatus watchQueueStatus,
    required CreatePrivateRoom createPrivateRoom,
    required JoinPrivateRoom joinPrivateRoom,
    required UserEntity user,
  })  : _joinQueue = joinQueue,
        _leaveQueue = leaveQueue,
        _watchQueueStatus = watchQueueStatus,
        _createPrivateRoom = createPrivateRoom,
        _joinPrivateRoom = joinPrivateRoom,
        _user = user,
        super(const MatchmakingState.idle());

  final JoinQueue _joinQueue;
  final LeaveQueue _leaveQueue;
  final WatchQueueStatus _watchQueueStatus;
  final CreatePrivateRoom _createPrivateRoom;
  final JoinPrivateRoom _joinPrivateRoom;
  final UserEntity _user;

  StreamSubscription<dynamic>? _matchSub;
  Timer? _elapsedTimer;
  DateTime? _searchStart;

  /// Entra na fila de matchmaking.
  Future<void> joinQueue(GameMode mode) async {
    final result = await _joinQueue(user: _user, mode: mode);

    result.fold(
      (f) => state = MatchmakingState.error(f),
      (_) {
        _searchStart = DateTime.now();
        state = MatchmakingState.searching(
          mode: mode,
          elapsed: Duration.zero,
        );

        // Timer de tempo na fila
        _elapsedTimer = Timer.periodic(
          const Duration(seconds: 1),
          (_) {
            final current = state;
            if (current is! MatchmakingSearching) return;
            state = current.copyWith(
              elapsed: DateTime.now().difference(_searchStart!),
            );
          },
        );

        // Stream de match encontrado
        _matchSub = _watchQueueStatus(_user.id).listen(
          (either) {
            either.fold(
              (f) => state = MatchmakingState.error(f),
              (match) {
                if (match != null) {
                  _cleanup();
                  state = MatchmakingState.found(match: match);
                }
              },
            );
          },
        );
      },
    );
  }

  /// Sai da fila.
  Future<void> leaveQueue() async {
    _cleanup();
    await _leaveQueue(_user.id);
    state = const MatchmakingState.idle();
  }

  /// Cria sala privada.
  Future<void> createPrivateRoom() async {
    final result = await _createPrivateRoom(_user.id);
    result.fold(
      (f) => state = MatchmakingState.error(f),
      (match) {
        state = MatchmakingState.roomCreated(
          match: match,
          roomCode: match.roomCode ?? '',
        );

        // Observa quando alguém entrar na sala
        _matchSub = _watchQueueStatus(_user.id).listen(
          (either) {
            either.fold(
              (f) => state = MatchmakingState.error(f),
              (m) {
                if (m != null) {
                  _cleanup();
                  state = MatchmakingState.found(match: m);
                }
              },
            );
          },
        );
      },
    );
  }

  /// Entra numa sala privada pelo código.
  Future<void> joinPrivateRoom(String code) async {
    final result = await _joinPrivateRoom(
      roomCode: code,
      playerId: _user.id,
    );
    result.fold(
      (f) => state = MatchmakingState.error(f),
      (match) => state = MatchmakingState.found(match: match),
    );
  }

  void _cleanup() {
    unawaited(_matchSub?.cancel());
    _matchSub = null;
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _searchStart = null;
  }

  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }
}
