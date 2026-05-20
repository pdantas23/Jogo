import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:quoridor/core/constants/route_constants.dart';
import 'package:quoridor/core/router/route_guards.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';
import 'package:quoridor/features/auth/presentation/screens/login_screen.dart';
import 'package:quoridor/features/auth/presentation/screens/register_screen.dart';
import 'package:quoridor/features/auth/presentation/screens/splash_screen.dart';
import 'package:quoridor/features/auth/presentation/screens/upgrade_account_screen.dart';
import 'package:quoridor/features/game/domain/value_objects/bot_difficulty.dart';
import 'package:quoridor/features/game/domain/value_objects/game_mode.dart';
import 'package:quoridor/features/game/presentation/screens/game_screen.dart';
import 'package:quoridor/features/matchmaking/presentation/screens/lobby_screen.dart';
import 'package:quoridor/features/ranking/presentation/screens/ranking_screen.dart';
import 'package:quoridor/features/settings/presentation/screens/home_screen.dart';
import 'package:quoridor/features/settings/presentation/screens/settings_screen.dart';

/// Provider global do GoRouter — todas as rotas conectadas.
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);
  return GoRouter(
    refreshListenable: notifier,
    redirect: (context, state) => buildRouteGuard(ref, state),
    initialLocation: RouteConstants.splash,
    routes: [
      GoRoute(
        path: RouteConstants.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteConstants.home,
        builder: (_, _) => const HomeScreen(),
      ),
      GoRoute(
        path: RouteConstants.gameOffline,
        builder: (_, _) => const GameScreen(
          mode: GameMode.offline,
          difficulty: BotDifficulty.easy,
        ),
      ),
      GoRoute(
        path: RouteConstants.gameCasual,
        builder: (_, _) => const GameScreen(
          mode: GameMode.casual,
        ),
      ),
      GoRoute(
        path: RouteConstants.gameRanked,
        builder: (_, _) => const GameScreen(
          mode: GameMode.ranked,
        ),
      ),
      GoRoute(
        path: RouteConstants.matchmaking,
        builder: (_, _) => const LobbyScreen(),
      ),
      GoRoute(
        path: RouteConstants.ranking,
        builder: (_, _) => const RankingScreen(),
      ),
      GoRoute(
        path: RouteConstants.settings,
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteConstants.authLogin,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteConstants.authRegister,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteConstants.authUpgrade,
        builder: (_, _) => const UpgradeAccountScreen(),
      ),
    ],
  );
});

/// Escuta mudanças no `currentUserProvider` e notifica o GoRouter
/// para re-avaliar os redirects.
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen(
      currentUserProvider,
      (_, _) => notifyListeners(),
    );
  }

  final Ref _ref;
}
