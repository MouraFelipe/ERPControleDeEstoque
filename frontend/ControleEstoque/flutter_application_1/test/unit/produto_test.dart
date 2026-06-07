import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/data/models/produto.dart';

void main() {
  group('Produto Model Test', () {
    test('Deve criar um Produto a partir de um JSON válido', () {
      // Arrange
      final json = {
        'idProduto': 1,
        'codBarras': '123456789',
        'descricao': 'Produto Teste',
      };

      // Act
      final produto = Produto.fromJson(json);

      // Assert
      expect(produto.idProduto, 1);
      expect(produto.codBarras, '123456789');
      expect(produto.descricao, 'Produto Teste');
    });

    test('Deve converter um Produto para JSON corretamente', () {
      // Arrange
      final produto = Produto(
        idProduto: 2,
        codBarras: '987654321',
        descricao: 'Outro Produto',
      );

      // Act
      final json = produto.toJson();

      // Assert
      expect(json['idProduto'], 2);
      expect(json['codBarras'], '987654321');
      expect(json['descricao'], 'Outro Produto');
    });
  });
}
