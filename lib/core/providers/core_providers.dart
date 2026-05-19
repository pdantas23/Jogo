import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/core/network/network_info_impl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Provider do cliente Supabase.
///
/// Inicializado em T04 via SupabaseConfig. Lança se acessado antes disso.
final supabaseClientProvider = Provider<SupabaseClient>(
  (_) => Supabase.instance.client,
);

/// Provider de verificação de conectividade de rede.
final networkInfoProvider = Provider<NetworkInfo>(
  (_) => NetworkInfoImpl(Connectivity()),
);
