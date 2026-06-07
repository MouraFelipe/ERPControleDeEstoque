import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/funcionario.dart';
import 'package:flutter_application_1/data/models/pesquisa.dart';
import 'package:flutter_application_1/data/models/viewModels/funcionario_movimentacao_view_model.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:flutter_application_1/data/api_config.dart';

class FuncionarioRepository {

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<Funcionario>> getAllFuncionarios() async {
    try {
      final response = await _dio.get("/api/Funcionarios");
      final List<dynamic> data = response.data;
      return data.map((json) => Funcionario.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<Funcionario?> getFuncionarioById(int id) async {
    try {
      final response = await _dio.get("/api/Funcionarios/$id");
      return Funcionario.fromJson(response.data);
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<Funcionario?> getFuncionariosByEmail(String email) async {
    try {
      final response = await _dio.get("/api/Funcionarios/email/$email");
      return Funcionario.fromJson(response.data);
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<Funcionario>> consultarPorFiltro(String query) async {
    try {
      final response = await _dio.post(
        "/api/Funcionarios/IdNomeSetorEmail",
        data: {"query": query},
      );
      final List<dynamic> data = response.data;
      return data.map((json) => Funcionario.fromJson(json)).toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<List<FuncionarioMovimentacaoViewModel>> getFuncionarioMovimentacao(
    int idFuncionario,
  ) async {
    try {
      final response = await _dio.get(
        "/api/Funcionarios/movimentacoesFuncionario/$idFuncionario",
      );
      final List<dynamic> data = response.data;
      return data
          .map((json) => FuncionarioMovimentacaoViewModel.fromJson(json))
          .toList();
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> createFuncionario(Funcionario funcionario) async {
    try {
      final response = await _dio.post(
        "/api/Funcionarios",
        data: funcionario.toJson(),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> updateFuncionario(Funcionario funcionario) async {
    try {
      final response = await _dio.put(
        "/api/Funcionarios/${funcionario.idFuncionario}",
        data: funcionario.toJson(),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> deleteFuncionario(int id) async {
    try {
      final response = await _dio.delete("/api/Funcionarios/$id");
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }
}
