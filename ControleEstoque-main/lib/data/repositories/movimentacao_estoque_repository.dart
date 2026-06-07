import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/movimentacao_estoque.dart';
import 'package:flutter_application_1/data/models/viewModels/movimentacao_estoque_view_model.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:flutter_application_1/data/api_config.dart';

class MovimentacaoEstoqueRepository {

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<MovimentacaoEstoqueViewModel>> getMovimentacoesPorEstoque(
    int idEstoque,
  ) async {
    try {
      final response = await _dio.get(
        "/api/MovimentacoesEstoque/idEstoque/$idEstoque",
      );
      final List data = response.data;
      return data
          .map((json) => MovimentacaoEstoqueViewModel.fromJson(json))
          .toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<MovimentacaoEstoqueViewModel>> getAllMovimentacoes() async {
    try {
      final response = await _dio.get("/api/MovimentacoesEstoque");
      final List data = response.data;
      return data
          .map((json) => MovimentacaoEstoqueViewModel.fromJson(json))
          .toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> createMovimentacaoGenerica(MovimentacaoEstoque movimentacao) async {
    try {
      final response = await _dio.post("/api/MovimentacoesEstoque", data: movimentacao.toJson());
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  } 

  Future<bool> venderProduto(Map<String, dynamic> request) async {
    try {
      final response = await _dio.post("/api/MovimentacoesEstoque/venderProduto", data: request);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> descartarProduto(Map<String, dynamic> request) async {
    try {
      final response = await _dio.post("/api/MovimentacoesEstoque/descartarProduto", data: request);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> transferirProduto(Map<String, dynamic> request) async {
    try {
      final response = await _dio.post("/api/MovimentacoesEstoque/transferirProduto", data: request);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> updateMovimentacao(int id, MovimentacaoEstoque movimentacao) async {
    try {
      final response = await _dio.put("/api/MovimentacoesEstoque/$id", data: movimentacao.toJson());
      return response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> deleteMovimentacao(int id) async {
    try {
      final response = await _dio.delete("/api/MovimentacoesEstoque/$id");
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }
}
