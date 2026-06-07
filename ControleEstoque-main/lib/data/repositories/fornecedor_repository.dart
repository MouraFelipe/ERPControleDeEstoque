import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/fornecedor.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:flutter_application_1/data/api_config.dart';

class FornecedorRepository {
  final Dio _dio;

  FornecedorRepository({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  Future<List<Fornecedor>> getAllFornecedores() async {
    try {
      final response = await _dio.get("/api/Fornecedores");
      final List data = response.data;
      return data.map((json) => Fornecedor.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<Fornecedor?> getFornecedorById(int id) async {
    try {
      final response = await _dio.get("/api/Fornecedores/$id");
      final data = response.data;
      return data != null ? Fornecedor.fromJson(data) : null;
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        return null;
      }
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<Fornecedor>> consultarFornecedor(
    String query,
    String tipo,
  ) async {
    if (tipo.toLowerCase().contains("cnpj")) {
      final response = await _dio.get("/api/Fornecedores/cnpj/$query");
      final data = response.data;
      return data != null ? [Fornecedor.fromJson(data)] : [];
    } else {
      final response = await _dio.get("/api/Fornecedores/$query");
      final data = response.data;
      return data != null ? [Fornecedor.fromJson(data)] : [];
    }
  }

  Future<bool> createFornecedor(Fornecedor fornecedor) async {
    try {
      final response = await _dio.post(
        "/api/Fornecedores",
        data: fornecedor.toJson(),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> updateFornecedor(int id, Fornecedor fornecedor) async {
    try {
      final response = await _dio.put(
        "/api/Fornecedores/$id",
        data: fornecedor.toJson(),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> deleteFornecedor(int idFornecedor) async {
    try {
      final response = await _dio.delete("/api/Fornecedores/$idFornecedor");
      return response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }
}
