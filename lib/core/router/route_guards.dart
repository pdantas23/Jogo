import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quoridor/core/constants/route_constants.dart';
import 'package:quoridor/features/auth/presentation/providers/auth_provider.dart';

/// Avalia a rota atual e retorna o destino de redirecionamento, ou null.
///
/// CRÍTICO: retorna null enquanto o estado de auth está carregando —
/// isso previne redirect loops com GoRouter + Riverpod.
///
/// Regras ativas:
///   - isLoading → null (aguarda próxima emissão do stream)
///   - `gameRanked` + anônimo ou sem sessão → `authUpgrade`
///   - `/auth/login` ou `/auth/register` + usuário autenticado → `home`
///   - `/auth/upgrade` + usuário registrado → `home`
String? buildRouteGuard(Ref ref, GoRouterState state) {
  final authAsync = ref.read(currentUserProvider);

  // Aguarda primeiro valor do stream — nunca redirecionar em loading.
  if (authAsync.isLoading) return null;

  final user = authAsync.valueOrNull;
  final location = state.matchedLocation;

  // Ranked requer conta registrada.
  if (location == RouteConstants.gameRanked) {
    if (user == null || user.isAnonymous) {
      return RouteConstants.authUpgrade;
    }
  }

  // Login e registro: já autenticado → home.
  if (location == RouteConstants.authLogin ||
      location == RouteConstants.authRegister) {
    if (user != null) return RouteConstants.home;
  }

  // Upgrade: usuário já registrado → home.
  if (location == RouteConstants.authUpgrade) {
    if (user != null && !user.isAnonymous) {
      return RouteConstants.home;
    }
  }

  return null;
}
