import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verdex/app_nav.dart';
import 'package:verdex/main.dart';
import 'package:verdex/models/journey.dart';
import 'package:verdex/models/regulation.dart';
import 'package:verdex/screens/journey_screen.dart';
import 'package:verdex/models/credit_application.dart';
import 'package:verdex/models/credit_documents.dart';
import 'package:verdex/models/credit_offer.dart';
import 'package:verdex/screens/credit_request_page.dart';
import 'package:verdex/screens/credit_marketplace_screen.dart';
import 'package:verdex/screens/property_management_screen.dart';
import 'package:verdex/screens/tourism_product_builder_screen.dart';
import 'package:verdex/screens/tutorials_screen.dart';

const sizes = [Size(360, 740), Size(1280, 800)];

Future<void> setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
}

// A lista da tela que está por cima (rotas empilhadas ficam no fim da árvore)
Finder get scrollable => find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;

/// Rola a lista da tela até o item existir (listas montam itens sob demanda).
Future<void> scrollTo(WidgetTester tester, Finder f) async {
  for (var i = 0; i < 100 && f.evaluate().isEmpty; i++) {
    await tester.drag(scrollable, const Offset(0, -150));
    await tester.pump();
  }
  expect(f, findsWidgets);
}

/// Rola até o texto e toca nele.
Future<void> tapText(WidgetTester tester, String text) async {
  await scrollTo(tester, find.text(text));
  final f = find.text(text).first;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).hitTestable().first);
  await tester.pumpAndSettle();
}

Future<void> tapButton(WidgetTester tester, String label) async {
  final f = find.widgetWithText(FilledButton, label);
  if (f.evaluate().isEmpty) await scrollTo(tester, f);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f.hitTestable().first);
  await tester.pumpAndSettle();
}

bool enabled(WidgetTester tester, String label) => tester.widget<FilledButton>(find.widgetWithText(FilledButton, label)).onPressed != null;

void main() {
  setUp(() {
    mockCreditApplications.clear();
    ProposalNotifier.proposals.value = [];
    AppNav.tab.value = AppNav.inicio;
    JourneyStore.has.value = {};
    JourneyStore.wants.value = {};
    JourneyStore.diagnosis.value = null;
    JourneyStore.visited.value = {};
    RegulationStore.activities.value = {};
    RegulationStore.operating.value = null;
    RegulationStore.statuses.value = {};
  });

  for (final size in sizes) {
    final w = size.width.toInt();

    testWidgets('App: abas abrem com "O que você quer fazer?" (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const HackaturApp());
      await tester.pumpAndSettle();
      expect(find.text('Sua jornada no turismo'), findsOneWidget);
      expect(find.text('Diagnóstico inteligente'), findsOneWidget);

      await tester.tap(find.text('Crédito'));
      await tester.pumpAndSettle();
      expect(find.text('Crédito para o seu turismo'), findsOneWidget);

      await tester.tap(find.text('Produto IA'));
      await tester.pumpAndSettle();
      expect(find.text('O que você produz ou tem na propriedade?'), findsOneWidget);

      await tester.tap(find.text('EduTur'));
      await tester.pumpAndSettle();
      expect(find.text('O que você quer aprender?'), findsOneWidget);

      await tester.tap(find.text('Pousada'));
      await tester.pumpAndSettle();
      expect(find.textContaining(', Carlos'), findsOneWidget);
    });

    testWidgets('Jornada: diagnóstico já tem x quer criar mostra o desafio (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: JourneyScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Próxima etapa'), findsOneWidget);
      await tapText(tester, 'Começar');

      expect(find.text('O que você já tem na propriedade?'), findsOneWidget);
      expect(enabled(tester, 'Continuar'), isFalse);
      await tapText(tester, 'Pesque e pague');
      await tapText(tester, 'Restaurante ou café');
      await tapButton(tester, 'Continuar');

      expect(find.text('O que você quer criar?'), findsOneWidget);
      await tapText(tester, 'Chalés');
      await tapText(tester, 'Piscinas e toboágua');
      await tapText(tester, 'Eventos corporativos');
      await tapButton(tester, 'Fazer o diagnóstico');
      // sem API no teste: usa o diagnóstico por regras
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Seu diagnóstico'), findsOneWidget);
      expect(find.text('JÁ TEM'), findsOneWidget);
      expect(find.text('Pesque e pague'), findsOneWidget);
      expect(find.text('QUER CRIAR'), findsOneWidget);
      await scrollTo(tester, find.textContaining('Desafio:'));
      expect(find.textContaining('pesque e pague'), findsWidgets);

      await tapButton(tester, 'Seguir para a próxima etapa');
      expect(find.text('Sua jornada no turismo'), findsOneWidget);
      expect(find.text('Feito'), findsOneWidget);
      expect(RegulationStore.activities.value, containsAll(['restaurante', 'hospedagem', 'piscina', 'eventos', 'obras']));
    });

    testWidgets('Regulamentação: usa o diagnóstico, orienta e acompanha (${w}px)', (tester) async {
      await setSize(tester, size);
      JourneyStore.has.value = {'restaurante'};
      JourneyStore.wants.value = {'chales', 'piscina'};
      RegulationStore.activities.value = JourneyStore.regulationActivities();
      await tester.pumpWidget(const MaterialApp(home: JourneyScreen()));
      await tester.pumpAndSettle();
      await tapText(tester, 'Ver o que precisa');

      // não pergunta de novo o que o negócio tem: vai direto para "já funciona?"
      expect(find.text('O negócio já recebe clientes?'), findsOneWidget);
      await tapText(tester, 'Sim, já funciona');
      expect(find.text('Cadastros, licenças e normas'), findsOneWidget);
      final items = RegulationStore.applicable;
      expect(items.map((i) => i.id), containsAll(['alvara', 'cadastur', 'bombeiros', 'sanitaria', 'ambiental', 'acessibilidade']));
      expect(items.map((i) => i.id), isNot(contains('inspecao')), reason: 'não vende produtos de origem animal');
      expect(find.text('0 de ${items.length} em dia'), findsOneWidget);

      await tapText(tester, 'Vigilância sanitária');
      await scrollTo(tester, find.text('Passo a passo'));
      await tapText(tester, 'Já tenho e está em dia');
      expect(find.text('1 de ${items.length} em dia'), findsOneWidget);
      await tapText(tester, 'Segurança contra incêndio');
      await tapText(tester, 'Estou providenciando');
      await scrollTo(tester, find.text('Providenciando'));

      // o fluxograma mostra o acompanhamento
      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.textContaining('1 de ${items.length} cadastros e licenças em dia'));
    });

    testWidgets('Crédito: escolher linha, simular, revisar, enviar e acompanhar (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: CreditMarketplaceScreen()));
      await tester.pumpAndSettle();

      await tapText(tester, 'Pré-aprovadas para você');
      expect(find.text('Escolha uma linha de crédito'), findsOneWidget);
      await tapText(tester, 'EcoCrédito Turismo');
      expect(find.text('Esta linha serve para você?'), findsOneWidget);
      await tapButton(tester, 'Simular as parcelas');

      // valor → parcelas → carência (cada toque avança)
      expect(find.text('Quanto dinheiro você precisa?'), findsOneWidget);
      await tapText(tester, 'R\$ 50.000');
      expect(find.text('Em quantas vezes quer pagar?'), findsOneWidget);
      await tapText(tester, '60 vezes');
      await tapText(tester, 'Sim, quero carência');
      expect(find.text('Sua parcela fica assim'), findsOneWidget);
      // mesma fórmula de antes: 50000/60 + 50000*(4%/12) = 833,33 + 166,67
      expect(find.textContaining('1.000,00', findRichText: true), findsOneWidget);

      // alterar uma escolha pelo resumo mantém as outras
      await tapText(tester, 'Alterar');
      expect(find.text('Quanto dinheiro você precisa?'), findsOneWidget);
      await tapText(tester, 'R\$ 50.000');
      await tapText(tester, '60 vezes');
      await tapText(tester, 'Sim, quero carência');

      await tapButton(tester, 'Quero pedir: conferir documentos');
      // um documento por tela: responder "Sim, tenho" para todos
      final reqs = requirementsFor(mockCreditOffers.firstWhere((o) => o.lineName == 'EcoCrédito Turismo'));
      expect(reqs.any((r) => r.id == 'coop'), isTrue, reason: 'Sicredi exige ser associado');
      for (var i = 0; i < reqs.length; i++) {
        expect(find.text(reqs[i].question), findsOneWidget);
        await tapText(tester, 'Sim, tenho');
      }
      expect(find.text('Documentação completa!'), findsOneWidget);
      await tapButton(tester, 'Conferir e enviar o pedido');
      expect(find.text('Confira antes de enviar'), findsOneWidget);
      expect(enabled(tester, 'Enviar pedido ao banco'), isFalse, reason: 'precisa confirmar antes');
      await tapText(tester, 'Conferi os dados e quero enviar o pedido');
      expect(enabled(tester, 'Enviar pedido ao banco'), isTrue);
      await tapButton(tester, 'Enviar pedido ao banco');
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      expect(find.text('Pedido enviado!'), findsOneWidget);
      expect(ProposalNotifier.proposals.value, hasLength(1));

      await tapButton(tester, 'Acompanhar meu pedido');
      expect(find.text('Seus pedidos de crédito'), findsOneWidget);
      expect(find.text('Análise do banco'), findsOneWidget);
      expect(find.text('Agora'), findsOneWidget);
    });

    testWidgets('Crédito: falta documento obrigatório bloqueia e mostra o passo a passo (${w}px)', (tester) async {
      await setSize(tester, size);
      final offer = mockCreditOffers.firstWhere((o) => o.lineName == 'FUNGETUR Turismo');
      final reqs = requirementsFor(offer);
      final cadastur = reqs.indexWhere((r) => r.id == 'cadastur');
      expect(reqs[cadastur].required, isTrue, reason: 'FUNGETUR exige Cadastur');
      expect(reqs.any((r) => r.id == 'cnpj'), isTrue);

      await tester.pumpWidget(MaterialApp(home: CreditRequestPage(offer: offer)));
      await tester.pumpAndSettle();
      await tapText(tester, 'R\$ 20.000');
      await tapText(tester, '24 vezes');
      await tapText(tester, 'Não, começo a pagar já');
      await tapButton(tester, 'Quero pedir: conferir documentos');

      for (var i = 0; i < reqs.length; i++) {
        await tapText(tester, i == cadastur ? 'Ainda não tenho' : 'Sim, tenho');
      }
      expect(find.text('Falta 1 documento obrigatório'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Conferir e enviar o pedido'), findsNothing, reason: 'não pode enviar faltando documento');
      await scrollTo(tester, find.text('Como conseguir:'));
      await scrollTo(tester, find.textContaining('cadastur.turismo.gov.br'));

      // "Já consegui" volta só para o que faltava e libera o pedido
      await tapButton(tester, 'Já consegui, conferir de novo');
      expect(find.text(reqs[cadastur].question), findsOneWidget);
      await tapText(tester, 'Sim, tenho');
      expect(find.text('Documentação completa!'), findsOneWidget);
      expect(enabled(tester, 'Conferir e enviar o pedido'), isTrue);
    });

    testWidgets('Crédito: busca e acompanhamento vazio (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: CreditMarketplaceScreen()));
      await tester.pumpAndSettle();
      await tapText(tester, 'Procurar um banco');
      await tester.enterText(find.byType(TextField), 'caixa');
      await tester.pumpAndSettle();
      expect(find.text('FUNGETUR Turismo'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pumpAndSettle();
      expect(find.textContaining('Nenhum banco ou linha'), findsOneWidget);

      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();
      await tapText(tester, 'FUNGETUR');
      expect(find.text('FUNGETUR Turismo'), findsOneWidget, reason: 'o filtro FUNGETUR deve mostrar a linha da Caixa');
      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Acompanhar meus pedidos');
      expect(find.text('Você ainda não pediu crédito'), findsOneWidget);
    });

    testWidgets('Produto IA: uma pergunta por tela até as fotos (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: TourismProductBuilderScreen()));
      await tester.pumpAndSettle();

      expect(enabled(tester, 'Continuar'), isFalse);
      await tapText(tester, 'Queijo');
      await tapText(tester, 'Doce caseiro');
      expect(enabled(tester, 'Continuar'), isTrue);
      await tapButton(tester, 'Continuar');

      expect(find.text('Você já recebe visitantes?'), findsOneWidget);
      await tapText(tester, 'Ainda não');
      expect(find.text('Quando você pode receber visitantes?'), findsOneWidget);
      await tapText(tester, 'Fins de semana');
      await tapText(tester, 'Preciso de crédito');
      expect(find.text('Em que cidade fica a propriedade?'), findsOneWidget);
      expect(find.textContaining('Queijo, Doce caseiro', findRichText: true), findsOneWidget, reason: 'resumo das escolhas');
      await tapButton(tester, 'Pular esta pergunta');

      expect(find.text('Qual lugar da propriedade você vai mostrar?'), findsOneWidget);
      await tapText(tester, 'Curral');
      expect(find.text('Mostre: Curral'), findsOneWidget);
      expect(find.text('Tirar foto'), findsOneWidget);
      expect(enabled(tester, 'Envie pelo menos 1 foto ou vídeo'), isFalse);

      // voltar várias etapas mantém as respostas
      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();
      expect(find.text('Quanto pode investir para começar?'), findsOneWidget);
      await scrollTo(tester, find.byIcon(Icons.check_circle_rounded)); // resposta anterior continua marcada
    });

    testWidgets('Produto IA: ideias e resultado com dados reais da API (${w}px)', (tester) async {
      await setSize(tester, size);
      final product = (jsonDecode(File('test/fixtures_product.json').readAsStringSync()) as Map).cast<String, dynamic>();
      final analyzedOnly = Map<String, dynamic>.from(product)..['visualization'] = null;

      await tester.pumpWidget(MaterialApp(home: TourismProductBuilderScreen(initialProduct: analyzedOnly)));
      await tester.pumpAndSettle();
      expect(find.text('Ideias de produto para você'), findsOneWidget);
      final concepts = product['analysis']['concepts'] as List;
      await scrollTo(tester, find.text(concepts.last['title']));
      expect(find.text('Escolher esta ideia'), findsWidgets);

      await tester.pumpWidget(MaterialApp(home: TourismProductBuilderScreen(key: UniqueKey(), initialProduct: product)));
      await tester.pumpAndSettle();
      expect(find.text(product['title']), findsWidgets);
      await scrollTo(tester, find.text('PARA COMEÇAR A VENDER'));
      expect(find.textContaining('Simular crédito de R\$'), findsOneWidget);
      await scrollTo(tester, find.text('Formatar outro produto'));
    });

    testWidgets('Pousada: adicionar quarto passo a passo e abrir/fechar (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: PropertyManagementScreen()));
      await tester.pumpAndSettle();

      await tapText(tester, 'Ver meus quartos');
      expect(find.text('Seus quartos'), findsOneWidget);
      expect(find.text('Quarto Ipê Amarelo'), findsOneWidget);
      final firstSwitch = find.byType(SwitchListTile).first;
      await tester.tap(firstSwitch);
      await tester.pumpAndSettle();
      expect(find.text('Fechado'), findsWidgets);

      await tapButton(tester, 'Adicionar um quarto');
      await tapText(tester, 'Chalé');
      expect(find.text('Que nome o hóspede vai ver?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Chalé do Pequi');
      await tester.pumpAndSettle();
      await tapButton(tester, 'Continuar');
      expect(find.text('Quanto vai cobrar por noite?'), findsOneWidget);
      await tapText(tester, 'Diária projetada com melhorias');
      await tapText(tester, 'Sim, já está pronto');
      expect(find.text('Confira o novo quarto'), findsOneWidget);
      expect(find.textContaining('Chalé do Pequi', findRichText: true), findsOneWidget);
      await tapButton(tester, 'Adicionar quarto');
      expect(find.text('Quarto adicionado!'), findsOneWidget);
      await tapButton(tester, 'Ver meus quartos');
      await scrollTo(tester, find.text('Chalé do Pequi'));
    });

    testWidgets('Pousada: números e atividades (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: PropertyManagementScreen()));
      await tester.pumpAndSettle();
      await tapText(tester, 'Ver como está a pousada');
      await scrollTo(tester, find.text('Ganho estimado por mês'));
      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Atividades da propriedade');
      expect(find.byIcon(Icons.eco_rounded), findsWidgets);
    });

    testWidgets('EduTur: tema, lista e busca (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: TutorialsScreen()));
      await tester.pumpAndSettle();
      await tapText(tester, 'Gestão Financeira');
      await scrollTo(tester, find.text('Assistir aula'));
      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Procurar uma aula');
      await tester.enterText(find.byType(TextField), 'instagram');
      await tester.pumpAndSettle();
      await scrollTo(tester, find.textContaining('Instagram'));
    });
  }
}
