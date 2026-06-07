import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Agora sim! O teste sabe exatamente onde buscar a sua classe HomePage

void main() {
  group('Dashboard (HomePage) - Cenários Estáticos', () {
    testWidgets('Deve exibir a saudação "Olá, Administrador" na tela inicial', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: HomePage()));

      await tester.pumpAndSettle();

      final saudacaoFinder = find.text('Olá, Administrador');

      expect(saudacaoFinder, findsOneWidget);
    });
  });
}
