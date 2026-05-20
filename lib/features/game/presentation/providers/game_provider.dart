import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/core/providers/core_providers.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';
import 'package:quoridor/features/game/data/datasources/game_local_datasource.dart';
import 'package:quoridor/features/game/data/datasources/game_remote_datasource.dart';
import 'package:quoridor/features/game/data/repositories/game_repository_impl.dart';
import 'package:quoridor/features/game/data/services/minimax_bot_service.dart';
import 'package:quoridor/features/game/domain/repositories/game_repository.dart';
import 'package:quoridor/features/game/domain/services/bot_service.dart';
import 'package:quoridor/features/game/domain/usecases/check_victory.dart';
import 'package:quoridor/features/game/domain/usecases/get_valid_pawn_moves.dart';
import 'package:quoridor/features/game/domain/usecases/initialize_game.dart';
import 'package:quoridor/features/game/domain/usecases/move_pawn.dart';
import 'package:quoridor/features/game/domain/usecases/place_wall.dart';
import 'package:quoridor/features/game/domain/usecases/resign_game.dart';
import 'package:quoridor/features/game/domain/usecases/validate_wall_placement.dart';
import 'package:quoridor/features/game/presentation/providers/game_notifier.dart';

// ---------------------------------------------------------------------------
// Infraestrutura
// ---------------------------------------------------------------------------

/// DataSource remoto de partidas.
final gameRemoteDataSourceProvider =
    Provider<GameRemoteDataSource>(
  (ref) => GameRemoteDataSourceImpl(
    ref.watch(supabaseClientProvider),
  ),
);

/// DataSource local de partidas (Hive).
final gameLocalDataSourceProvider =
    Provider<GameLocalDataSource>(
  (ref) => const GameLocalDataSourceImpl(),
);

/// Repositório de partidas.
final gameRepositoryProvider = Provider<GameRepository>(
  (ref) => GameRepositoryImpl(
    remote: ref.watch(gameRemoteDataSourceProvider),
    local: ref.watch(gameLocalDataSourceProvider),
    network: ref.watch(networkInfoProvider),
  ),
);

/// Serviço de bot.
final botServiceProvider = Provider<BotService>(
  (ref) => MinimaxBotService(),
);

// ---------------------------------------------------------------------------
// Use cases
// ---------------------------------------------------------------------------

/// Use case: inicializar partida.
final initializeGameProvider = Provider<InitializeGame>(
  (ref) => const InitializeGame(),
);

/// Use case: mover peão.
final movePawnProvider = Provider<MovePawn>(
  (ref) => const MovePawn(GetValidPawnMoves(), CheckVictory()),
);

/// Use case: colocar parede.
final placeWallProvider = Provider<PlaceWall>(
  (ref) => const PlaceWall(ValidateWallPlacement()),
);

/// Use case: validar parede.
final validateWallProvider = Provider<ValidateWallPlacement>(
  (ref) => const ValidateWallPlacement(),
);

/// Use case: movimentos válidos.
final getValidMovesProvider = Provider<GetValidPawnMoves>(
  (ref) => const GetValidPawnMoves(),
);

/// Use case: desistir.
final resignGameProvider = Provider<ResignGame>(
  (ref) => const ResignGame(),
);

// ---------------------------------------------------------------------------
// Providers expostos à UI
// ---------------------------------------------------------------------------

/// Notifier central da partida.
final AutoDisposeStateNotifierProvider<GameNotifier, GameState>
    gameNotifierProvider =
    StateNotifierProvider.autoDispose<GameNotifier, GameState>(
  (ref) {
    final userId =
        ref.watch(currentUserProvider).valueOrNull?.id ?? '';

    final notifier = GameNotifier(
      initializeGame: ref.watch(initializeGameProvider),
      movePawn: ref.watch(movePawnProvider),
      placeWall: ref.watch(placeWallProvider),
      validateWallPlacement: ref.watch(validateWallProvider),
      getValidPawnMoves: ref.watch(getValidMovesProvider),
      resignGame: ref.watch(resignGameProvider),
      repository: ref.watch(gameRepositoryProvider),
      botService: ref.watch(botServiceProvider),
      currentUserId: userId,
    );

    ref.onDispose(notifier.dispose);
    return notifier;
  },
);
