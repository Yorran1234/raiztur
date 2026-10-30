import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verdex/main.dart';

void main() {
  testWidgets('App loads both Credit and Tutorial tabs properly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HackaturApp());
    await tester.pumpAndSettle();

    // Verify Title of Credit screen exists
    expect(find.text('Crédito Turístico'), findsOneWidget);
    expect(find.text('MELHORES OFERTAS'), findsOneWidget);

    // Verify navigation bar destinations exist
    expect(find.text('Crédito'), findsWidgets);
    expect(find.text('Reforma IA'), findsWidgets);
    expect(find.text('EduTur'), findsWidgets);

    // Tap on 'Reforma IA' tab
    await tester.tap(find.text('Reforma IA'));
    await tester.pumpAndSettle();

    // Verify Questionnaire is displayed
    expect(find.text('Reforma Inteligente com IA'), findsOneWidget);

    // Iniciar chat dinâmico
    final startButton = find.text('Começar Projeto');
    expect(startButton, findsOneWidget);
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    // Selecionar Quarto no chat
    final quartoChoice = find.text('Quarto');
    expect(quartoChoice, findsOneWidget);
    await tester.tap(quartoChoice);
    await tester.pumpAndSettle();

    // Selecionar Rústico no chat
    final rusticoChoice = find.text('Rústico');
    expect(rusticoChoice, findsOneWidget);
    await tester.tap(rusticoChoice);
    await tester.pumpAndSettle();

    // Confirmar Orçamento no chat
    final confirmBudgetButton = find.textContaining('Confirmar: R\$');
    expect(confirmBudgetButton, findsOneWidget);
    await tester.tap(confirmBudgetButton);
    await tester.pumpAndSettle();

    final advanceButton = find.text('Avançar para Filmar o Ambiente');
    expect(advanceButton, findsOneWidget);

    // Tap to advance to filming step
    await tester.tap(advanceButton);
    await tester.pump();

    // Verify HUD camera scanner is active
    expect(find.text('IA Scanner Ativo'), findsOneWidget);
    expect(find.text('Concluir Filmagem e Gerar Projeto com IA'), findsOneWidget);
  });
}
