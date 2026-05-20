import 'package:connectivity_plus/connectivity_plus.dart';

/// Wrapper sobre connectivity_plus com stream de mudanças.
class ConnectivityService {
  ConnectivityService(this._connectivity);

  final Connectivity _connectivity;

  /// Stream de estado de conectividade.
  ///
  /// Emite `true` quando online, `false` quando offline.
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map(
      (results) => results.any((r) => r != ConnectivityResult.none),
    );
  }
}
