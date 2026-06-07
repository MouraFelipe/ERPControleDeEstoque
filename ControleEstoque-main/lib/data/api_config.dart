class ApiConfig {
  /// IP do servidor backend.
  /// Use 'localhost' para desenvolvimento local.
  /// Use o IP da rede (ex: '192.168.1.16') para conectar em outro PC.
  static const String ip = '192.168.0.89';

  /// Porta da API backend.
  static const int port = 5010;

  /// Base URL completa montada automaticamente.
  static String get baseUrl => 'http://$ip:$port';
}
