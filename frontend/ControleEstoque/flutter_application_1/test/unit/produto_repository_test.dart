import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/data/models/produto.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';

// 1. Criar um Mock do Dio
class MockDio extends Mock implements Dio {}

void main() {
  late ProdutoRepository repository;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    // 2. Injetar o Dio mockado no Repository
    repository = ProdutoRepository(dio: mockDio);
  });

  group('ProdutoRepository Tests', () {
    test('getProdutos deve retornar uma lista de Produtos quando a requisição for 200', () async {
      // Arrange
      final jsonList = [
        {'idProduto': 1, 'codBarras': '123', 'descricao': 'Prod 1'},
        {'idProduto': 2, 'codBarras': '456', 'descricao': 'Prod 2'},
      ];
      
      when(() => mockDio.get("/api/Produtos")).thenAnswer(
        (_) async => Response(
          data: jsonList,
          statusCode: 200,
          requestOptions: RequestOptions(path: "/api/Produtos"),
        ),
      );

      // Act
      final produtos = await repository.getProdutos();

      // Assert
      expect(produtos, isA<List<Produto>>());
      expect(produtos.length, 2);
      expect(produtos[0].descricao, 'Prod 1');
      verify(() => mockDio.get("/api/Produtos")).called(1);
    });

    test('getProdutos deve lançar uma exceção se a requisição falhar', () async {
      // Arrange
      when(() => mockDio.get("/api/Produtos")).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: "/api/Produtos"),
          response: Response(statusCode: 500, requestOptions: RequestOptions(path: "/api/Produtos")),
        ),
      );

      // Act & Assert
      expect(() => repository.getProdutos(), throwsException);
    });
  });
}
