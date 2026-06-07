import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/compra.dart';
import 'package:flutter_application_1/data/models/pesquisa.dart';
import 'package:flutter_application_1/data/models/viewModels/compra_view_model.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:flutter_application_1/data/api_config.dart';

class CompraRepository {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<CompraViewModel>> getCompras() async {
    try {
      final response = await _dio.get("/api/Compras");
      final List data = response.data;
      return data.map((json) => CompraViewModel.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<CompraViewModel?> getCompraById(int id) async {
    try {
      final response = await _dio.get("/api/Compras/id/$id");
      final data = response.data;
      return CompraViewModel.fromJson(data);
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<CompraViewModel>> getComprasPorFornecedor(
    int idFornecedor,
  ) async {
    try {
      final response = await _dio.get(
        "/api/Compras/idFornecedor/$idFornecedor",
      );
      final List data = response.data;
      return data.map((json) => CompraViewModel.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<CompraViewModel>> getComprasPorProduto(int idProduto) async {
    try {
      final response = await _dio.get("/api/Compras/idProduto/$idProduto");
      final List data = response.data;
      return data.map((json) => CompraViewModel.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<CompraViewModel>> getComprasPorDataInicioDataFim(
    DateTime dataInicio,
    DateTime dataFim,
  ) async {
    try {
      final response = await _dio.get("/api/Compras/data/$dataInicio/$dataFim");
      final List data = response.data;
      return data.map((json) => CompraViewModel.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> createCompra(Compra compra) async {
    try {
      final response = await _dio.post("/api/Compras", data: compra.toJson());
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> createCompraInteligente(SolicitacaoCompra compra) async {
    try {
      final response = await _dio.post(
        "/api/Compras/Compra",
        data: compra.toJson(),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<CompraViewModel>> consultarPorFiltroTudo(
    String query,
    String tipo,
  ) async {
    if (tipo.toLowerCase() == "id da compra") {
      final id = int.tryParse(query);
      if (id == null) return [];
      final compra = await getCompraById(id);
      return compra != null ? [compra] : [];
    }

    try {
      final response = await _dio.post(
        "/api/Compras/tudo",
        data: {"BuscaTextual": query, "IdProduto": null, "IdFornecedor": null},
      );
      final List data = response.data;
      return data.map((json) => CompraViewModel.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> updateCompra(Compra compra) async {
    try {
      final response = await _dio.put(
        "/api/Compras/${compra.idCompra}",
        data: compra.toJson(),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> deleteCompra(int id) async {
    try {
      final response = await _dio.delete("/api/Compras/$id");
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }
}
