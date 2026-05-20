import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/core/providers/core_providers.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';
import 'package:quoridor/features/matchmaking/data/datasources/matchmaking_remote_datasource.dart';
import 'package:quoridor/features/matchmaking/data/repositories/matchmaking_repository_impl.dart';
import 'package:quoridor/features/matchmaking/domain/repositories/matchmaking_repository.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/create_private_room.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/join_private_room.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/join_queue.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/leave_queue.dart';
import 'package:quoridor/features/matchmaking/domain/usecases/watch_queue_status.dart';
import 'package:quoridor/features/matchmaking/presentation/providers/matchmaking_notifier.dart';

// ---------------------------------------------------------------------------
// Infraestrutura
// ---------------------------------------------------------------------------

/// DataSource remoto de matchmaking.
final Provider<MatchmakingRemoteDataSource>
    matchmakingRemoteDataSourceProvider =
    Provider<MatchmakingRemoteDataSource>(
  (ref) => MatchmakingRemoteDataSourceImpl(
    ref.watch(supabaseClientProvider),
  ),
);

/// Repositório de matchmaking.
final Provider<MatchmakingRepository> matchmakingRepositoryProvider =
    Provider<MatchmakingRepository>(
  (ref) => MatchmakingRepositoryImpl(
    remote: ref.watch(matchmakingRemoteDataSourceProvider),
    network: ref.watch(networkInfoProvider),
  ),
);

// ---------------------------------------------------------------------------
// Use cases
// ---------------------------------------------------------------------------

final Provider<JoinQueue> joinQueueProvider = Provider<JoinQueue>(
  (ref) => JoinQueue(ref.watch(matchmakingRepositoryProvider)),
);

final Provider<LeaveQueue> leaveQueueProvider =
    Provider<LeaveQueue>(
  (ref) => LeaveQueue(ref.watch(matchmakingRepositoryProvider)),
);

final Provider<WatchQueueStatus> watchQueueStatusProvider =
    Provider<WatchQueueStatus>(
  (ref) =>
      WatchQueueStatus(ref.watch(matchmakingRepositoryProvider)),
);

final Provider<CreatePrivateRoom> createPrivateRoomProvider =
    Provider<CreatePrivateRoom>(
  (ref) =>
      CreatePrivateRoom(ref.watch(matchmakingRepositoryProvider)),
);

final Provider<JoinPrivateRoom> joinPrivateRoomProvider =
    Provider<JoinPrivateRoom>(
  (ref) =>
      JoinPrivateRoom(ref.watch(matchmakingRepositoryProvider)),
);

// ---------------------------------------------------------------------------
// Notifier exposto à UI
// ---------------------------------------------------------------------------

/// Notifier de matchmaking com autoDispose.
final AutoDisposeStateNotifierProvider<MatchmakingNotifier,
        MatchmakingState> matchmakingNotifierProvider =
    StateNotifierProvider.autoDispose<MatchmakingNotifier,
        MatchmakingState>(
  (ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    if (user == null) {
      throw StateError('User must be authenticated');
    }

    final notifier = MatchmakingNotifier(
      joinQueue: ref.watch(joinQueueProvider),
      leaveQueue: ref.watch(leaveQueueProvider),
      watchQueueStatus: ref.watch(watchQueueStatusProvider),
      createPrivateRoom: ref.watch(createPrivateRoomProvider),
      joinPrivateRoom: ref.watch(joinPrivateRoomProvider),
      user: user,
    );

    ref.onDispose(notifier.dispose);
    return notifier;
  },
);
