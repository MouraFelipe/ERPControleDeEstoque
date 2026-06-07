// import 'package:flutter_test/flutter_test.dart';
// import 'package:mocktail/mocktail.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter_application_1/data/models/viewModels/compra_view_model.dart';
// import 'package:flutter_application_1/data/repositories/compra_repository.dart';

// class MockDio extends Mock implements Dio {}

// void main() {
//   late CompraRepository repository;
//   late MockDio mockDio;

//   setUp(() {
//     mockDio = MockDio();
//     repository = CompraRepository(dio: mockDio);
//   });

//   group('CompraRepository Tests', () {
//     test('getCompras deve retornar lista de CompraViewModel em sucesso', () async {
//       // Arrange
//       final jsonList = [
//         {
//           'idCompra': 1,
//           'produtoDescricao': 'Produto A',
//           'fornecedorNome': 'Fornecedor X',
//           'quantidade': 10,
//           'dataCompra': '2023-05-13T10:00:00'
//         },
//       ];

//       when(() => mockDio.get("/api/Compras")).thenAnswer(
//         (_) async => Response(
//           data: jsonList,
//           statusCode: 200,
//           requestOptions: RequestOptions(path: "/api/Compras"),
//         ),
//       );

//       // Act
//       final result = await repository.getCompras();

//       // Assert
//       expect(result, isA<List<CompraViewModel>>());
//       expect(result.length, 1);
//       expect(result[0].produtoDescricao, 'Produto A');
//     });

//     test('deleteCompra deve retornar true em caso de 204 No Content', () async {
//       // Arrange
//       when(() => mockDio.delete("/api/Compras/1")).thenAnswer(
//         (_) async => Response(
//           statusCode: 204,
//           requestOptions: RequestOptions(path: "/api/Compras/1"),
//         ),
//       );

//       // Act
//       final result = await repository.deleteCompra(1);

//       // Assert
//       expect(result, isTrue);
//     });
//   });
// }
