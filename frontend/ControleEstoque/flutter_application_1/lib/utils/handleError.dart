import 'package:dio/dio.dart';

class HandleError {
  static String handleSimpleError(dynamic e) {
    if (e is DioException) {
      if (e.response != null) {
        final responseData = e.response?.data;
        
        // Se a resposta for um mapa (JSON), vamos tentar extrair a 'message'
        if (responseData is Map) {
          // Procura por 'message' ou 'Message' (o C# costuma usar Maiúsculo ou minúsculo)
          final msg = responseData['message'] ?? responseData['Message'] ?? responseData['msg'];
          if (msg != null) {
            return msg.toString(); // Retorna SÓ a mensagem amigável
          }
        }
        
        // Se não achou o campo 'message' específico, mas tem algum dado
        if (responseData != null && responseData.toString().isNotEmpty) {
           return responseData.toString();
        }

        return "Erro ${e.response?.statusCode}: ${e.response?.statusMessage}";
      }
      
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        return "Servidor demorou muito para responder. Verifique sua conexão.";
      }

      return "Falha na conexão. Verifique se o servidor da API está ligado.";
    }
    return e.toString();
  }
}
