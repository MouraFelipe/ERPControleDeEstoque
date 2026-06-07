import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/estoque.dart';
import 'package:flutter_application_1/data/models/viewModels/estoque_view_model.dart';
import 'package:flutter_application_1/data/repositories/tipo_estoque.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:flutter_application_1/data/api_config.dart';

class EstoqueRepository {

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<EstoqueViewModel>> getEstoques() async {
    try {
      final response = await _dio.get("/api/Estoques");
      final List data = response.data;
      return data.map((json) => EstoqueViewModel.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<EstoqueViewModel?> getEstoqueById(int id) async {
    try {
      final response = await _dio.get("/api/Estoques/$id");
      return EstoqueViewModel.fromJson(response.data);
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<EstoqueViewModel>> consultarPorFiltro(
    String query,
    String tipo,
  ) async {
    try {
      final response = await _dio.post(
        "/api/Estoques/consultar",
        data: {"query": query, "tipo": tipo},
      );
      final List data = response.data;
      return data.map((json) => EstoqueViewModel.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> createEstoque(Estoque estoque) async {
    try {
      final response = await _dio.post("/api/Estoques", data: estoque.toJson());
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> updateEstoque(Estoque estoque) async {
    try {
      final response = await _dio.put(
        "/api/Estoques/${estoque.idEstoque}",
        data: estoque.toJson(),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> deleteEstoque(int id) async {
    try {
      final response = await _dio.delete("/api/Estoques/$id");
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<dynamic>> getQuantidadeProdutosNoEstoque(int idEstoque) async {
    try {
      final response = await _dio.get(
        "/api/Estoques/produtos/quantidade-produtos/$idEstoque",
      );
      return response.data as List;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<dynamic>> getMovimentacoesRecentes(int idEstoque) async {
    try {
      final response = await _dio.get("/api/Estoques/movimentacaoEstoqueRecentes/$idEstoque");
      return response.data as List;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<dynamic>> getQuantidadeProdutoEmTodosEstoques(
    String codBarra,
  ) async {
    try {
      final response = await _dio.get("/api/Estoques/produto/$codBarra");
      return response.data as List;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }
}
