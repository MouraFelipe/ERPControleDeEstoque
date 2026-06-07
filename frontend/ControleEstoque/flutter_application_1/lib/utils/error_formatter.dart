/// Converte exceções técnicas em mensagens amigáveis para o usuário.
class ErrorFormatter {
  static String format(Object? error) {
    if (error == null) return 'Ocorreu um erro desconhecido.';

    final msg = error.toString().toLowerCase();

    // Erros de conectividade
    if (msg.contains('socketexception') ||
        msg.contains('connection refused') ||
        msg.contains('network is unreachable') ||
        msg.contains('failed host lookup') ||
        msg.contains('no route to host')) {
      return 'Sem conexão com o servidor.\nVerifique se a API está rodando e tente novamente.';
    }

    // Timeout
    if (msg.contains('timeout') || msg.contains('timed out')) {
      return 'A requisição demorou muito para responder.\nTente novamente em instantes.';
    }

    // HTTP 400 — Bad Request
    if (msg.contains('status code of 400') || msg.contains('bad request')) {
      return 'Requisição inválida. Verifique os filtros aplicados.';
    }

    // HTTP 401 — Unauthorized
    if (msg.contains('status code of 401') || msg.contains('unauthorized')) {
      return 'Sessão expirada. Faça login novamente.';
    }

    // HTTP 403 — Forbidden
    if (msg.contains('status code of 403') || msg.contains('forbidden')) {
      return 'Você não tem permissão para acessar este recurso.';
    }

    // HTTP 404 — Not Found
    if (msg.contains('status code of 404') || msg.contains('not found')) {
      return 'Nenhum dado encontrado para a pesquisa realizada.';
    }

    // HTTP 409 — Conflict
    if (msg.contains('status code of 409') || msg.contains('conflict')) {
      return 'Conflito de dados. Este registro pode já existir.';
    }

    // HTTP 422 — Unprocessable Entity
    if (msg.contains('status code of 422')) {
      return 'Dados inválidos. Verifique as informações e tente novamente.';
    }

    // HTTP 500+ — Server Error
    if (msg.contains('status code of 5') ||
        msg.contains('internal server error') ||
        msg.contains('server error')) {
      return 'Erro interno do servidor.\nTente novamente mais tarde.';
    }

    // DioException genérico
    if (msg.contains('dioexception') || msg.contains('dio')) {
      return 'Erro de comunicação com o servidor.\nVerifique sua conexão e tente novamente.';
    }

    // FormatException — JSON malformado
    if (msg.contains('formatexception') || msg.contains('unexpected character')) {
      return 'Erro ao processar a resposta do servidor.\nContate o suporte se o problema persistir.';
    }

    // Fallback genérico — exibe apenas a primeira linha para não expor detalhes
    final lines = error.toString().split('\n');
    final firstLine = lines.first.trim();
    if (firstLine.length > 120) {
      return 'Ocorreu um erro inesperado.\nTente novamente ou contate o suporte.';
    }
    return firstLine;
  }
}
