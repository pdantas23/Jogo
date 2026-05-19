/// Abstração de verificação de conectividade de rede.
abstract interface class NetworkInfo {
  /// Retorna `true` se houver conexão ativa com a internet.
  Future<bool> get isConnected;
}
