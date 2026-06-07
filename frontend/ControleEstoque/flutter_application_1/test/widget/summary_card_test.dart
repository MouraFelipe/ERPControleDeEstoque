import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/widgets/summary_card.dart';

void main() {
  group('SummaryCard Widget Tests', () {
    testWidgets('Deve exibir o título, valor e ícone corretamente', (WidgetTester tester) async {
      // Arrange
      const title = 'Total Produtos';
      const value = '150';
      const icon = Icons.inventory_2;
      const color = Colors.blue;

      // Construímos o widget dentro de um MaterialApp, pois ele precisa de contexto (como Theme e MediaQuery)
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SummaryCard(
              title: title,
              value: value,
              icon: icon,
              iconColor: color,
            ),
          ),
        ),
      );

      // Assert
      // 1. Verifica se o texto do título está na tela
      expect(find.text(title), findsOneWidget);
      
      // 2. Verifica se o valor está na tela
      expect(find.text(value), findsOneWidget);
      
      // 3. Verifica se o ícone está presente
      expect(find.byIcon(icon), findsOneWidget);
    });

    testWidgets('Deve renderizar o widget trailing quando fornecido', (WidgetTester tester) async {
      // Arrange
      final trailingWidget = const Icon(Icons.arrow_upward, key: Key('trailing_icon'));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SummaryCard(
              title: 'Teste',
              value: '10',
              icon: Icons.star,
              iconColor: Colors.yellow,
              trailing: trailingWidget,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byKey(const Key('trailing_icon')), findsOneWidget);
    });
  });
}
