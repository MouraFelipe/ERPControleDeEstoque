import 'package:dio/dio.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:flutter_application_1/data/models/produto.dart';
import 'package:flutter_application_1/data/models/viewModels/produto_movimentacao_recente.dart';
import 'package:flutter_application_1/data/api_config.dart';

class ProdutoRepository {

  final Dio _dio;

  ProdutoRepository({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  /// Busca todos os produtos (GetAllProdutosAsync no C#)
  Future<List<Produto>> getProdutos() async {
    try {
      final response = await _dio.get("/api/Produtos");
      final List data = response.data;
      return data.map((json) => Produto.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  /// Busca um produto por ID (GetProdutoByIdAsync no C#)
  ///
  Future<Produto?> getProdutoById(int id) async {
    try {
      final response = await _dio.get("/api/Produtos/$id");
      final data = response.data;
      return Produto.fromJson(data);
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        return null;
      }
      throw HandleError.handleSimpleError(e);
    }
  }

  /// Busca movimentações recentes de um produto (ListarMovimentacoesRecentesAsync no C#)
  Future<List<ProdutoMovimentacaoRecente>> getMovimentacoesRecentes(
    int idProduto,
  ) async {
    try {
      final response = await _dio.get(
        "/api/Produtos/movimentacoesRecentes/$idProduto",
      );
      final List data = response.data;
      return data
          .map((json) => ProdutoMovimentacaoRecente.fromJson(json))
          .toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  /// Pesquisa inteligente usando rotas distintas do Backend
  /// atualziar essa parte
  Future<List<Produto>> consultarPorFiltro(String query, String tipo) async {
    if (tipo.toLowerCase() == "id") {
      final id = int.tryParse(query.trim());
      if (id == null) return [];

      final produto = await getProdutoById(id);

      return produto != null ? [produto] : [];
    }

    try {
      final response = await _dio.post(
        "/api/Produtos/tudo",
        data: {"query": query},
      );
      final List data = response.data;
      return data.map((json) => Produto.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  /// Deleta um produto por ID (DeleteProdutoAsync no C#)
  Future<bool> deleteProduto(int id) async {
    try {
      final response = await _dio.delete("/api/Produtos/$id");
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  /// Cria um novo produto (CreateProdutoAsync no C#)
  Future<bool> createProduto(Produto produto) async {
    try {
      final response = await _dio.post("/api/Produtos", data: produto.toJson());
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  /// Atualiza um produto (UpdateProdutoAsync no C#)
  Future<bool> updateProduto(Produto produto) async {
    try {
      final response = await _dio.put(
        "/api/Produtos/${produto.idProduto}",
        data: produto.toJson(),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }
}
