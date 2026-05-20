import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/core/network/network_info_impl.dart';
import 'package:quoridor/core/services/analytics_service.dart';
import 'package:quoridor/core/services/connectivity_service.dart';
import 'package:quoridor/core/services/feature_flag_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Provider do cliente Supabase.
final supabaseClientProvider = Provider<SupabaseClient>(
  (_) => Supabase.instance.client,
);

/// Provider de verificação de conectividade de rede.
final networkInfoProvider = Provider<NetworkInfo>(
  (_) => NetworkInfoImpl(Connectivity()),
);

/// Serviço de conectividade com stream de mudanças.
final connectivityServiceProvider = Provider<ConnectivityService>(
  (_) => ConnectivityService(Connectivity()),
);

/// Stream de conectividade (true = online).
final AutoDisposeStreamProvider<bool> connectivityProvider =
    StreamProvider.autoDispose<bool>((ref) {
  return ref
      .watch(connectivityServiceProvider)
      .onConnectivityChanged;
});

/// Serviço de feature flags com cache e TTL.
final featureFlagServiceProvider = Provider<FeatureFlagService>(
  (ref) => FeatureFlagService(
    supabase: ref.watch(supabaseClientProvider),
  ),
);

/// Todas as feature flags (cached, auto-refresh).
final AutoDisposeFutureProvider<Map<String, bool>>
    featureFlagsProvider =
    FutureProvider.autoDispose<Map<String, bool>>((ref) {
  return ref.watch(featureFlagServiceProvider).getAllFlags();
});

/// Serviço de analytics — fire-and-forget.
final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => AnalyticsService(
    supabase: ref.watch(supabaseClientProvider),
    network: ref.watch(networkInfoProvider),
  ),
);
