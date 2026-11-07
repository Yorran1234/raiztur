import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verdex/screens/tourism_product_builder_screen.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MaterialApp(home: TourismProductBuilderScreen()));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  // Produto real devolvido pela API (análise + visualização), sem imagem do depois
  final product = (jsonDecode(File('test/fixtures_product.json').readAsStringSync()) as Map).cast<String, dynamic>();

  for (final size in const [Size(360, 740), Size(1280, 800)]) {
    testWidgets('Formatador: ideias e resultado renderizam (${size.width.toInt()}px)', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final analyzedOnly = Map<String, dynamic>.from(product)..['visualization'] = null;
      await tester.pumpWidget(MaterialApp(home: TourismProductBuilderScreen(initialProduct: analyzedOnly)));
      await tester.pumpAndSettle();
      expect(find.text('Ideias de produto para você'), findsOneWidget);
      final concepts = (product['analysis']['concepts'] as List);
      await tester.scrollUntilVisible(find.text(concepts.last['title']), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('Ver como ficaria'), findsWidgets);

      await tester.pumpWidget(MaterialApp(home: TourismProductBuilderScreen(key: UniqueKey(), initialProduct: product)));
      await tester.pumpAndSettle();
      expect(find.text(product['title']), findsOneWidget);
      expect(find.text('PARA COMEÇAR A VENDER'), findsOneWidget);
      expect(find.textContaining('Simular crédito de R\$'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('O QUE INVESTIR'), 200, scrollable: find.byType(Scrollable).first);
      await tester.scrollUntilVisible(find.text('Formatar outro produto'), 300, scrollable: find.byType(Scrollable).first);
    });
  }

  for (final size in const [Size(360, 740), Size(1280, 800)]) {
    testWidgets('Formatador: passo 1 libera o passo 2 (${size.width.toInt()}px)', (tester) async {
      await pumpScreen(tester, size);

      expect(find.text('Vamos formatar seu produto turístico'), findsOneWidget);
      expect(find.text('PRODUTO IA • PASSO 1 DE 4'), findsOneWidget);

      // Continuar fica desabilitado até responder tudo
      FilledButton button() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Continuar'));
      expect(button().onPressed, isNull);

      await tapText(tester, 'Queijo');
      await tapText(tester, 'Ainda não');
      await tapText(tester, 'Fins de semana');
      await tapText(tester, 'Preciso de crédito');
      expect(button().onPressed, isNotNull);

      await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
      await tester.pumpAndSettle();

      expect(find.text('Mostre sua propriedade'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Gravar vídeo'), 150, scrollable: find.byType(Scrollable).first);
      expect(find.text('Tirar foto'), findsOneWidget);
      expect(find.text('Gravar vídeo'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Curral'), -150, scrollable: find.byType(Scrollable).first);

      // Sem fotos ainda, a análise não pode começar
      final analyze = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Analisar com IA'));
      expect(analyze.onPressed, isNull);

      // Trocar a área selecionada
      await tapText(tester, 'Curral');

      // Voltar ao passo 1 mantém as respostas
      await tester.scrollUntilVisible(find.byIcon(Icons.arrow_back_rounded), -150, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(button().onPressed, isNotNull);
    });
  }
}
