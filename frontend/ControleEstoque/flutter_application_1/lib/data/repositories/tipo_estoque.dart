import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/tipo_estoque.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:flutter_application_1/data/api_config.dart';

class TipoEstoqueRepository {

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<TipoEstoque>> getTiposEstoque() async {
    try {
      final response = await _dio.get('/api/TiposEstoque');
      final List<dynamic> jsonList = response.data;
      return jsonList.map((json) => TipoEstoque.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<TipoEstoque> getTipoEstoqueById(int id) async {
    try {
      final response = await _dio.get('/api/TiposEstoque/$id');
      return TipoEstoque.fromJson(response.data);
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<TipoEstoque>> consultarPorFiltro(
    String query,
    String tipo,
  ) async {
    String tipoLimpo = tipo.trim().toLowerCase();

    if (tipoLimpo.contains('idtipoestoque')) {
      final id = int.tryParse(query.trim());
      if (id != null) {
        final item = await getTipoEstoqueById(id);
        return [item];
      }
      return [];
    } else {
      try {
        final response = await _dio.post(
          '/api/TiposEstoque/descricao',
          data: {"query": query.trim()},
        );
        final List<dynamic> jsonList = response.data;
        return jsonList.map((json) => TipoEstoque.fromJson(json)).toList();
      } catch (e) {
        throw HandleError.handleSimpleError(e);
      }
    }
  }

  Future<bool> createTipoEstoque(TipoEstoque tipoEstoque) async {
    try {
      final response = await _dio.post(
        '/api/TiposEstoque',
        data: tipoEstoque.toJson(),
      );
      return response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> updateTipoEstoque(TipoEstoque tipoEstoque) async {
    try {
      final response = await _dio.put(
        '/api/TiposEstoque/${tipoEstoque.idTipoEstoque}',
        data: tipoEstoque.toJson(),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> deleteTipoEstoque(int id) async {
    try {
      final response = await _dio.delete('/api/TiposEstoque/$id');
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<int> getQuantidadeMovimentacoes(int id) async {
    try {
      final response = await _dio.get(
        '/api/TiposEstoque/movimentacoes/quantidade/$id',
      );
      return response.data as int;
    } catch (e) {
      return 0;
    }
  }
}
