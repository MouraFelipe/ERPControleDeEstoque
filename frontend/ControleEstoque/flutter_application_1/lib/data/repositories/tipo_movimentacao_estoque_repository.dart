import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/movimentacao_estoque.dart';
import 'package:flutter_application_1/data/models/tipo_movimentacao_estoque.dart';
import 'package:flutter_application_1/data/models/viewModels/movimentacao_estoque_view_model.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:flutter_application_1/data/api_config.dart';

class TipoMovimentacaoEstoqueRepository {

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<TipoMovimentacaoEstoque>> getTipos() async {
    try {
      final response = await _dio.get('/api/TiposMovimentacaoEstoque');
      final List data = response.data;
      return data
          .map((json) => TipoMovimentacaoEstoque.fromJson(json))
          .toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<MovimentacaoEstoqueViewModel>> getMovimentacoesPorTipo(
    int idTipo,
  ) async {
    try {
      final response = await _dio.get(
        '/api/TiposMovimentacaoEstoque/listarMovimentacaoEstoque/$idTipo',
      );
      final List data = response.data;
      return data
          .map((json) => MovimentacaoEstoqueViewModel.fromJson(json))
          .toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<TipoMovimentacaoEstoque> getTipoById(
    int idTipoMovimentacaoEstoque,
  ) async {
    try {
      final response = await _dio.get(
        '/api/TiposMovimentacaoEstoque/$idTipoMovimentacaoEstoque',
      );
      return TipoMovimentacaoEstoque.fromJson(response.data);
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<TipoMovimentacaoEstoque>> consultarPorFiltro(
    String query,
    String tipo,
  ) async {
    if (tipo.toLowerCase() == "id") {
      try {
        final item = await getTipoById(int.parse(query));
        return [item];
      } catch (e) {
        return [];
      }
    }

    try {
      final response = await _dio.post(
        '/api/TiposMovimentacaoEstoque/consultar',
        data: {"query": query},
      );
      final List data = response.data;
      return data
          .map((json) => TipoMovimentacaoEstoque.fromJson(json))
          .toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> create(TipoMovimentacaoEstoque tipo) async {
    try {
      final response = await _dio.post(
        '/api/TiposMovimentacaoEstoque',
        data: tipo.toJson(),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> update(TipoMovimentacaoEstoque tipo) async {
    try {
      final response = await _dio.put(
        '/api/TiposMovimentacaoEstoque/${tipo.idTipoMovimentacaoEstoque}',
        data: tipo.toJson(),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> delete(int id) async {
    try {
      final response = await _dio.delete('/api/TiposMovimentacaoEstoque/$id');
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<int> getQuantidadeMovimentacoes(int id) async {
    try {
      final response = await _dio.get(
        '/api/TiposMovimentacaoEstoque/movimentacoes/quantidade/$id',
      );
      return response.data as int;
    } catch (e) {
      return 0;
    }
  }
}
