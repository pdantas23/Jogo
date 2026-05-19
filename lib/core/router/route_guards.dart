import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quoridor/core/constants/route_constants.dart';

/// Avalia a rota atual e retorna o destino de redirecionamento, ou null.
///
/// CRÍTICO: retorna null enquanto o estado de auth está carregando —
/// isso previne redirect loops com GoRouter + Riverpod.
///
/// Regras ativas após T06:
///   - isLoading → null (aguarda próxima emissão do stream)
///   - gameRanked sem conta registrada → authUpgrade
///   - rota /auth/* com usuário logado → home
String? buildRouteGuard(Ref ref, GoRouterState state) {
  // TODO(T06): ativar guards reais substituindo o stub abaixo
  // final authState = ref.read(currentUserProvider);
  // if (authState.isLoading) return null;
  // final user = authState.valueOrNull;
  // final isRegistered = user != null && !user.isAnonymous;
  // final isAuthRoute = state.matchedLocation.startsWith('/auth');
  // final isRankedRoute =
  //     state.matchedLocation == RouteConstants.gameRanked;
  // if (isRankedRoute && !isRegistered) return RouteConstants.authUpgrade;
  // if (isAuthRoute && user != null) return RouteConstants.home;
  // ignore: unnecessary_statements
  RouteConstants.home; // referência estática — sem efeito, evita unused import
  return null;
}
