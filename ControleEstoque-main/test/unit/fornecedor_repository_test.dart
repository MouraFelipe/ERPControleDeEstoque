import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/fornecedor.dart';
import 'package:flutter_application_1/data/repositories/fornecedor_repository.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late FornecedorRepository repository;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    repository = FornecedorRepository(dio: mockDio);
  });

  group('FornecedorRepository Tests', () {
    test('getAllFornecedores deve retornar uma lista de Fornecedores em caso de sucesso (200)', () async {
      // Arrange
      final jsonList = [
        {'idFornecedor': 1, 'nome': 'Fornecedor A', 'cnpj': '123'},
        {'idFornecedor': 2, 'nome': 'Fornecedor B', 'cnpj': '456'},
      ];
      
      when(() => mockDio.get("/api/Fornecedores")).thenAnswer(
        (_) async => Response(
          data: jsonList,
          statusCode: 200,
          requestOptions: RequestOptions(path: "/api/Fornecedores"),
        ),
      );

      // Act
      final result = await repository.getAllFornecedores();

      // Assert
      expect(result, isA<List<Fornecedor>>());
      expect(result.length, 2);
      expect(result[0].nome, 'Fornecedor A');
      verify(() => mockDio.get("/api/Fornecedores")).called(1);
    });

    test('getFornecedorById deve retornar um fornecedor quando o ID existe', () async {
      // Arrange
      final jsonData = {'idFornecedor': 1, 'nome': 'Fornecedor A', 'cnpj': '123'};
      
      when(() => mockDio.get("/api/Fornecedores/1")).thenAnswer(
        (_) async => Response(
          data: jsonData,
          statusCode: 200,
          requestOptions: RequestOptions(path: "/api/Fornecedores/1"),
        ),
      );

      // Act
      final result = await repository.getFornecedorById(1);

      // Assert
      expect(result, isNotNull);
      expect(result!.nome, 'Fornecedor A');
    });

    test('getFornecedorById deve retornar null quando o ID não existe (404)', () async {
      // Arrange
      when(() => mockDio.get("/api/Fornecedores/99")).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: "/api/Fornecedores/99"),
          response: Response(statusCode: 404, requestOptions: RequestOptions(path: "/api/Fornecedores/99")),
        ),
      );

      // Act
      final result = await repository.getFornecedorById(99);

      // Assert
      expect(result, isNull);
    });
  });
}
