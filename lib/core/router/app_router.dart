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

// ---------------------------------------------------------------------------
// Placeholders — substituídos pelas telas reais em T10–T14
// ---------------------------------------------------------------------------

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen(this.name);
  final String name;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(name)));
}

// ---------------------------------------------------------------------------
// Provider do router
// ---------------------------------------------------------------------------

/// Provider global do GoRouter.
///
/// Usa `_RouterNotifier` para reagir ao estado de auth e re-avaliar
/// os guards de rota. Guards ativados em T06.
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);
  return GoRouter(
    refreshListenable: notifier,
    redirect: (context, state) => buildRouteGuard(ref, state),
    initialLocation: RouteConstants.splash,
    routes: [
      GoRoute(
        path: RouteConstants.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteConstants.home,
        builder: (context, state) =>
            const _PlaceholderScreen('Home'),
      ),
      GoRoute(
        path: RouteConstants.gameOffline,
        builder: (context, state) =>
            const _PlaceholderScreen('Game Offline'),
      ),
      GoRoute(
        path: RouteConstants.gameCasual,
        builder: (context, state) =>
            const _PlaceholderScreen('Game Casual'),
      ),
      GoRoute(
        path: RouteConstants.gameRanked,
        builder: (context, state) =>
            const _PlaceholderScreen('Game Ranked'),
      ),
      GoRoute(
        path: RouteConstants.matchmaking,
        builder: (context, state) =>
            const _PlaceholderScreen('Matchmaking'),
      ),
      GoRoute(
        path: RouteConstants.ranking,
        builder: (context, state) =>
            const _PlaceholderScreen('Ranking'),
      ),
      GoRoute(
        path: RouteConstants.settings,
        builder: (context, state) =>
            const _PlaceholderScreen('Settings'),
      ),
      GoRoute(
        path: RouteConstants.authLogin,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteConstants.authRegister,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteConstants.authUpgrade,
        builder: (context, state) => const UpgradeAccountScreen(),
      ),
    ],
  );
});

// ---------------------------------------------------------------------------
// Notifier — força refresh do GoRouter quando auth muda
// ---------------------------------------------------------------------------

/// Escuta mudanças no `currentUserProvider` e notifica o GoRouter para
/// re-avaliar os redirects.
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen(currentUserProvider, (prev, next) => notifyListeners());
  }

  final Ref _ref;
}
