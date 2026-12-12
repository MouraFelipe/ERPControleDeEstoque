import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  /// IP do servidor backend, usado só fora do navegador (app mobile/desktop
  /// nativo apontando pra um PC na rede).
  /// Use 'localhost' para desenvolvimento local.
  /// Use o IP da rede (ex: '192.168.1.16') para conectar em outro PC.
  static const String ip = '192.168.0.89';

  /// Porta da API backend.
  static const int port = 5010;

  /// Base URL completa.
  /// No navegador usa automaticamente o mesmo endereço de onde a página foi
  /// aberta (localhost, IP da rede etc.) — já que agora a API publicada
  /// serve o próprio front, não precisa reconfigurar IP pra cada máquina.
  static String get baseUrl {
    if (kIsWeb) {
      return Uri.base.origin;
    }
    return 'http://$ip:$port';
  }
}
