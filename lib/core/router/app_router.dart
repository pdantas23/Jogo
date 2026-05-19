import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quoridor/core/constants/route_constants.dart';
import 'package:quoridor/core/router/route_guards.dart';

// ---------------------------------------------------------------------------
// Placeholders — substituídos pelas telas reais em T06–T13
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
/// Usa RouterNotifier para reagir ao estado de auth.
/// Guards de auth ativados em T06.
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);
  return GoRouter(
    refreshListenable: notifier,
    redirect: (context, state) => buildRouteGuard(ref, state),
    initialLocation: RouteConstants.splash,
    routes: [
      GoRoute(
        path: RouteConstants.splash,
        builder: (context, state) => const _PlaceholderScreen('Splash'),
      ),
      GoRoute(
        path: RouteConstants.home,
        builder: (context, state) => const _PlaceholderScreen('Home'),
      ),
      GoRoute(
        path: RouteConstants.gameOffline,
        builder: (context, state) => const _PlaceholderScreen('Game Offline'),
      ),
      GoRoute(
        path: RouteConstants.gameCasual,
        builder: (context, state) => const _PlaceholderScreen('Game Casual'),
      ),
      GoRoute(
        path: RouteConstants.gameRanked,
        builder: (context, state) => const _PlaceholderScreen('Game Ranked'),
      ),
      GoRoute(
        path: RouteConstants.matchmaking,
        builder: (context, state) =>
            const _PlaceholderScreen('Matchmaking'),
      ),
      GoRoute(
        path: RouteConstants.ranking,
        builder: (context, state) => const _PlaceholderScreen('Ranking'),
      ),
      GoRoute(
        path: RouteConstants.settings,
        builder: (context, state) => const _PlaceholderScreen('Settings'),
      ),
      GoRoute(
        path: RouteConstants.authLogin,
        builder: (context, state) => const _PlaceholderScreen('Login'),
      ),
      GoRoute(
        path: RouteConstants.authRegister,
        builder: (context, state) =>
            const _PlaceholderScreen('Register'),
      ),
      GoRoute(
        path: RouteConstants.authUpgrade,
        builder: (context, state) =>
            const _PlaceholderScreen('Upgrade Account'),
      ),
    ],
  );
});

// ---------------------------------------------------------------------------
// Notifier — força refresh do GoRouter quando auth muda
// ---------------------------------------------------------------------------

/// Escuta mudanças no provider de auth e notifica o GoRouter para
/// re-avaliar os redirects. Substituir pelo provider real em T06.
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    // TODO(T06): ref.listen(currentUserProvider, (prev, next) {
    //   notifyListeners();
    // })
  }

  // ignore: unused_field -- substituir em T06
  final Ref _ref;
}
