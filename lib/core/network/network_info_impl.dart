import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:quoridor/core/network/network_info.dart';

/// Implementação de [NetworkInfo] usando connectivity_plus.
final class NetworkInfoImpl implements NetworkInfo {
  const NetworkInfoImpl(this._connectivity);

  final Connectivity _connectivity;

  @override
  Future<bool> get isConnected async {
    final results = await _connectivity.checkConnectivity();
    return results.any(
      (r) => r != ConnectivityResult.none,
    );
  }
}
