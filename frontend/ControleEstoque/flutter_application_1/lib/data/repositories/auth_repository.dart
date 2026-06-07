import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/pesquisa.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/data/models/funcionario.dart';
import 'package:flutter_application_1/data/api_config.dart';

class AuthRepository {
  static bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;

  Future<void> logout({bool clearRememberMe = false}) async {
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    // Apaga apenas o login da sessão atual, preservando o 'Lembrar Me'
    await prefs.remove('UserLogin');
    if (clearRememberMe) {
      await prefs.remove('RememberMeData');
    }
  }

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<bool> login(String email, String senha) async {
    try {
      final response = await _dio.post(
        "/api/Auth/login",
        data: {"email": email, "senha": senha},
      );
      bool isAuthenticated = response.statusCode == 200;
      _isLoggedIn = isAuthenticated;
      return isAuthenticated;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  /// Valida credenciais e retorna o funcionário (usado na autenticação de gestor)
  Future<Funcionario> validarCredenciais(String email, String senha) async {
    try {
      final response = await _dio.post(
        "/api/Auth/login",
        data: {"email": email, "senha": senha},
      );

      if (response.statusCode == 200) {
        return Funcionario.fromJson(response.data['funcionario']);
      }
      throw Exception("Falha na autenticação");
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  Future<bool> alterarSenha(AlterarSenhaRequest request) async {
    try {
      final response = await _dio.post(
        "/api/Auth/alterar-senha",
        data: request.toJson(),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw HandleError.handleSimpleError(e);
    }
  }

  static Future<bool> checkAuth() async {
    if (_isLoggedIn) return true;
    final prefs = await SharedPreferences.getInstance();
    final hasUser = prefs.containsKey('UserLogin');
    if (hasUser) {
      _isLoggedIn = true;
      return true;
    }
    return false;
  }
}
