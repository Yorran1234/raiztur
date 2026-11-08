import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:verdex/models/property_profile.dart';
import 'package:verdex/services/progress_service.dart';
import 'package:verdex/navigation/flow_controller.dart';
import 'package:verdex/main.dart';
import 'package:verdex/models/journey.dart';
import 'package:verdex/models/regulation.dart';
import 'package:verdex/screens/journey_screen.dart';
import 'package:verdex/screens/login_screen.dart';
import 'package:verdex/services/api_service.dart';
import 'package:verdex/models/credit_application.dart';
import 'package:verdex/models/credit_documents.dart';
import 'package:verdex/models/credit_offer.dart';
import 'package:verdex/screens/credit_request_page.dart';
import 'package:verdex/screens/credit_marketplace_screen.dart';
import 'package:verdex/screens/credit_tracking_page.dart';
import 'package:verdex/screens/property_management_screen.dart';
import 'package:verdex/screens/tourism_product_builder_screen.dart';
import 'package:verdex/screens/tutorials_screen.dart';
import 'package:verdex/widgets/flow_ui.dart';

const sizes = [Size(360, 740), Size(1280, 800)];

Future<void> setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  // "Reduzir movimento": desliga as animações em loop para o pumpAndSettle terminar
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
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

/// Volta a lista da tela atual para o topo.
Future<void> scrollToTop(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.drag(scrollable, const Offset(0, 400));
    await tester.pump();
  }
  await tester.pumpAndSettle();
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

/// Toca na seta de voltar da etapa que está na tela (o cabeçalho não tem mais texto).
Future<void> tapBack(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.arrow_back_rounded).hitTestable().last);
  await tester.pumpAndSettle();
}

/// Toca no botão principal cujo texto começa com [prefix] (ex.: "Usar R$ 50.000").
Future<void> tapButtonStarting(WidgetTester tester, String prefix) async {
  final text = find.byWidgetPredicate((w) => w is Text && (w.data ?? '').startsWith(prefix));
  final f = find.ancestor(of: text, matching: find.byType(FilledButton));
  if (f.evaluate().isEmpty) await scrollTo(tester, f);
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.hitTestable().first);
  await tester.pumpAndSettle();
}

/// Volta para o Início pela barra inferior.
Future<void> tapHome(WidgetTester tester) async {
  await tester.tap(find.text('Início').hitTestable().last);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    mockCreditApplications.clear();
    ProposalNotifier.proposals.value = [];
    FlowController.instance.reset();
    JourneyStore.has.value = {};
    JourneyStore.wants.value = {};
    JourneyStore.diagnosis.value = null;
    JourneyStore.visited.value = {};
    RegulationStore.activities.value = {};
    RegulationStore.operating.value = null;
    RegulationStore.statuses.value = {};
    JourneyStore.completed.value = {};
    RoomStore.byProperty.value = {};
    ProgressService.stop();
    // armazenamento do aparelho vazio em cada teste
    SharedPreferences.setMockInitialValues({});
  });

  for (final size in sizes) {
    final w = size.width.toInt();

    // ---------------- Navegação por cards ----------------

    testWidgets('Login: só entra com conta criada e Sair volta para o login (${w}px)', (tester) async {
      await setSize(tester, size);
      AppSession.loggedIn.value = false;
      addTearDown(() => AppSession.loggedIn.value = true);
      await tester.pumpWidget(const HackaturApp());
      await tester.pumpAndSettle();
      expect(find.text('Que bom ter você de volta!'), findsOneWidget);
      expect(find.text('O que você quer fazer hoje?'), findsNothing);

      Future<void> tapEnter() async {
        await tester.ensureVisible(find.text('Entrar').last);
        await tester.tap(find.text('Entrar').last);
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
        await tester.pumpAndSettle();
      }

      // campos vazios: não entra
      await tapEnter();
      expect(find.text('Preencha o e-mail (ou celular) e a senha.'), findsOneWidget);
      expect(find.text('O que você quer fazer hoje?'), findsNothing);

      // conta que não existe: não entra
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'ninguem@teste.com');
      await tester.enterText(fields.at(1), 'senhaerrada');
      await tapEnter();
      expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
      expect(find.text('O que você quer fazer hoje?'), findsNothing);

      // conta criada: entra
      final email = 'produtor${w.toInt()}_${DateTime.now().microsecondsSinceEpoch}@teste.com';
      LocalAccountDatabase.saveAccount(name: 'Maria Souza', email: email, password: 'segredo123', propertyName: 'Sítio Boa Vista', city: 'Pirenópolis - GO');
      await tester.enterText(fields.at(0), email);
      await tester.enterText(fields.at(1), 'segredo123');
      await tapEnter();
      expect(find.text('O que você quer fazer hoje?'), findsOneWidget);
      expect(find.textContaining('Maria'), findsWidgets);

      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Sair da conta');
      expect(find.text('Que bom ter você de volta!'), findsOneWidget);
    });

    testWidgets('Navegação: início com 3 cards, avançar, voltar e barra com 2 botões (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const HackaturApp(startLoggedIn: true));
      await tester.pumpAndSettle();
      expect(find.text('O que você quer fazer hoje?'), findsOneWidget);
      expect(find.text('Crescer meu negócio'), findsOneWidget);
      await scrollTo(tester, find.text('Minha pousada'));
      expect(find.text('Crédito'), findsOneWidget);
      // barra inferior: só Início e Perfil
      expect(find.text('Perfil'), findsOneWidget);
      expect(find.text('Configurações'), findsNothing);
      expect(find.text('Produto IA'), findsNothing);

      // Crédito abre direto na lista de linhas
      await tapText(tester, 'Crédito');
      expect(find.text('Escolha uma linha de crédito'), findsOneWidget);
      await tapText(tester, 'EcoCrédito Turismo');
      expect(find.text('Esta linha serve para você?'), findsOneWidget);

      // voltar do sistema (Android) volta uma etapa de cada vez
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Escolha uma linha de crédito'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await scrollToTop(tester);
      expect(find.text('O que você quer fazer hoje?'), findsOneWidget);
    });

    testWidgets('Navegação: nova etapa entra pela direita e a anterior sai pela esquerda (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const HackaturApp(startLoggedIn: true));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Minha pousada'));
      await tester.ensureVisible(find.text('Minha pousada'));
      await tester.pumpAndSettle();
      // com "reduzir movimento" o Flutter encurta as animações; aqui medimos o movimento real
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      await tester.tap(find.text('Minha pousada'));
      await tester.pump(); // primeiro quadro: a animação começa
      await tester.pump(const Duration(milliseconds: 160)); // meio do movimento
      final newScreen = find.text('O que você quer fazer?', skipOffstage: false);
      final newX = tester.getTopLeft(newScreen).dx;
      final oldX = tester.getTopLeft(find.text('O que você quer fazer hoje?', skipOffstage: false)).dx;
      expect(newX > 20, isTrue, reason: 'a nova tela vem da direita');
      expect(oldX < 0, isTrue, reason: 'a tela anterior sai pela esquerda');
      // os cards da tela inicial voltam a se mexer sem parar: espera um tempo fixo
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.getTopLeft(find.text('O que você quer fazer?')).dx, 20);
    });

    testWidgets('Navegação: Início não apaga a operação e voltar ao card retoma (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const HackaturApp(startLoggedIn: true));
      await tester.pumpAndSettle();
      await tapText(tester, 'Crescer meu negócio');
      await tapText(tester, 'Produto turístico');
      await tapText(tester, 'Queijo');
      await tapText(tester, 'Doce caseiro');
      await tapButton(tester, 'Continuar');
      await tapText(tester, 'Ainda não');
      expect(find.text('Quando você pode receber visitantes?'), findsOneWidget);

      // vai para o Início pela barra
      await tapHome(tester);
      await scrollToTop(tester);
      expect(find.text('O que você quer fazer hoje?'), findsOneWidget);

      // tocar de novo no card volta exatamente onde parou
      await tapText(tester, 'Crescer meu negócio');
      expect(find.text('Quando você pode receber visitantes?'), findsOneWidget, reason: 'voltou exatamente onde parou');
      await tapBack(tester);
      await tapBack(tester);
      // as respostas anteriores continuam marcadas (rola até cada uma: a lista monta sob demanda)
      for (final t in ['Queijo', 'Doce caseiro']) {
        await scrollTo(tester, find.text(t));
        expect(find.descendant(of: find.ancestor(of: find.text(t), matching: find.byType(ChoiceCard)), matching: find.byIcon(Icons.check_rounded)), findsOneWidget, reason: '$t continua marcado');
      }
    });

    testWidgets('Navegação: Perfil e Início sem perder o fluxo (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const HackaturApp(startLoggedIn: true));
      await tester.pumpAndSettle();
      await tapText(tester, 'Crédito');
      await tapText(tester, 'FUNGETUR Turismo');
      await tapButton(tester, 'Simular as parcelas');
      await tapButtonStarting(tester, 'Usar R\$ 50.000');
      expect(find.text('Em quantas vezes quer pagar?'), findsOneWidget);

      // Perfil abre por cima e fecha sem perder a etapa
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      // sem conta: dados vazios, prontos para o produtor preencher
      expect(find.textContaining(', Produtor'), findsOneWidget);
      expect(find.textContaining('Minha propriedade'), findsWidgets, reason: 'propriedade no perfil');
      expect(find.textContaining('Valdecir'), findsNothing);
      await scrollTo(tester, find.text('Cadastre os dados da pousada'));
      await scrollTo(tester, find.text('Meus pedidos de crédito'));
      await scrollToTop(tester);
      await tapBack(tester);
      expect(find.text('Em quantas vezes quer pagar?'), findsOneWidget);
      expect(find.textContaining('R\$ 50.000', findRichText: true), findsWidgets, reason: 'valor escolhido continua');

      // ir ao Início e tocar em Crédito retoma a etapa como estava
      await tapHome(tester);
      await tapText(tester, 'Crédito');
      expect(find.text('Em quantas vezes quer pagar?'), findsOneWidget);
    });

    testWidgets('Navegação: jornada leva ao Crédito e Perfil leva aos pedidos (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const HackaturApp(startLoggedIn: true));
      await tester.pumpAndSettle();
      await tapText(tester, 'Crescer meu negócio');
      await tapText(tester, 'Investimento e crédito');
      expect(find.text('Escolha uma linha de crédito'), findsOneWidget);

      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Meus pedidos de crédito');
      expect(find.text('Você ainda não pediu crédito'), findsOneWidget);
      await tapButton(tester, 'Ver linhas de crédito');
      expect(find.text('Escolha uma linha de crédito'), findsOneWidget);
    });

    testWidgets('Jornada: diagnóstico já tem x quer criar mostra o desafio (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: JourneyScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Próxima etapa'), findsOneWidget);
      await tapText(tester, 'Diagnóstico inteligente');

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
      // o desafio vem primeiro, depois o que já existe e o que deseja criar
      await scrollTo(tester, find.textContaining('Desafio:'));
      expect(find.textContaining('pesque e pague'), findsWidgets);
      await scrollTo(tester, find.text('JÁ EXISTE NA PROPRIEDADE'));
      expect(find.text('Pesque e pague'), findsOneWidget);
      await scrollTo(tester, find.text('O QUE DESEJA CRIAR'));

      await tapButton(tester, 'Seguir para a próxima etapa');
      // a trilha rola sozinha até a etapa atual
      await tester.pumpAndSettle();
      // diagnóstico feito: a trilha avança e a próxima etapa é o Produto turístico
      expect(find.text('Feito'), findsOneWidget);
      expect(find.textContaining('Mostre a propriedade em fotos'), findsOneWidget);
      expect(find.text('Você está aqui'), findsOneWidget);
      expect(RegulationStore.activities.value, containsAll(['restaurante', 'hospedagem', 'piscina', 'eventos', 'obras']));
    });

    testWidgets('Regulamentação: usa o diagnóstico, orienta e acompanha (${w}px)', (tester) async {
      await setSize(tester, size);
      JourneyStore.has.value = {'restaurante'};
      JourneyStore.wants.value = {'chales', 'piscina'};
      RegulationStore.activities.value = JourneyStore.regulationActivities();
      await tester.pumpWidget(const MaterialApp(home: JourneyScreen()));
      await tester.pumpAndSettle();
      await tapText(tester, 'Regulamentação');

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
      await tapBack(tester);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.textContaining('1 de ${items.length} cadastros e licenças em dia'));
    });

    testWidgets('Crédito: escolher linha, simular, revisar, enviar e acompanhar (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: CreditMarketplaceScreen()));
      await tester.pumpAndSettle();

      // Crédito abre direto na lista de linhas
      expect(find.text('Escolha uma linha de crédito'), findsOneWidget);
      await tapText(tester, 'EcoCrédito Turismo');
      expect(find.text('Esta linha serve para você?'), findsOneWidget);
      await tapButton(tester, 'Simular as parcelas');

      // valor (barra + botão) → parcelas (botões − e +) → carência
      expect(find.text('Quanto dinheiro você precisa?'), findsOneWidget);
      await tapButtonStarting(tester, 'Usar R\$ 50.000');
      expect(find.text('Em quantas vezes quer pagar?'), findsOneWidget);
      await tester.tap(find.byTooltip('Mais parcelas')); // 36 → 48
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Mais parcelas')); // 48 → 60
      await tester.pumpAndSettle();
      await tapButtonStarting(tester, 'Pagar em 60 vezes');
      await tapText(tester, 'Sim, quero carência');
      expect(find.text('Sua parcela fica assim'), findsOneWidget);
      // taxa da linha (5% a.a.): 50000/60 + 50000*(5%/12) = 833,33 + 208,33
      expect(find.textContaining('1.041,67', findRichText: true), findsOneWidget);

      // alterar uma escolha pelo resumo mantém as outras
      await tapText(tester, 'Alterar');
      expect(find.text('Quanto dinheiro você precisa?'), findsOneWidget);
      await tapButtonStarting(tester, 'Usar R\$ 50.000');
      await tapButtonStarting(tester, 'Pagar em 60 vezes');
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
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byTooltip('Diminuir R\$ 5 mil')); // 50 mil → 20 mil
        await tester.pump();
      }
      await tapButtonStarting(tester, 'Usar R\$ 20.000');
      await tester.tap(find.byTooltip('Menos parcelas')); // 36 → 24
      await tester.pumpAndSettle();
      await tapButtonStarting(tester, 'Pagar em 24 vezes');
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

    testWidgets('Crédito: todas as linhas na lista e acompanhamento vazio (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: CreditMarketplaceScreen()));
      await tester.pumpAndSettle();
      // todas as linhas aparecem como cartões, com logo do banco
      for (final o in mockCreditOffers) {
        await scrollTo(tester, find.text(o.lineName));
      }

      // sem pedidos, o acompanhamento explica o que fazer
      await tester.pumpWidget(const MaterialApp(home: CreditTrackingPage()));
      await tester.pumpAndSettle();
      expect(find.text('Você ainda não pediu crédito'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Ver linhas de crédito'), findsOneWidget);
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
      await scrollTo(tester, find.text('Tirar foto'));
      expect(enabled(tester, 'Envie pelo menos 1 foto ou vídeo'), isFalse);

      // voltar várias etapas mantém as respostas
      await tapBack(tester);
      await tester.pumpAndSettle();
      await tapBack(tester);
      await tester.pumpAndSettle();
      await tapBack(tester);
      await tester.pumpAndSettle();
      expect(find.text('Quanto pode investir para começar?'), findsOneWidget);
      await scrollTo(tester, find.byIcon(Icons.check_rounded)); // resposta anterior continua marcada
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
      // conta nova: começa sem quartos
      expect(find.text('Nenhum quarto cadastrado'), findsOneWidget);

      await tapButton(tester, 'Adicionar um quarto');
      await tapText(tester, 'Chalé');
      expect(find.text('Que nome o hóspede vai ver?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Chalé do Pequi');
      await tester.pumpAndSettle();
      await tapButton(tester, 'Continuar');
      expect(find.text('Quanto vai cobrar por noite?'), findsOneWidget);
      await tapText(tester, 'Com mais conforto');
      await tapText(tester, 'Sim, já está pronto');
      expect(find.text('Confira o novo quarto'), findsOneWidget);
      expect(find.textContaining('Chalé do Pequi', findRichText: true), findsOneWidget);
      await tapButton(tester, 'Adicionar quarto');
      expect(find.text('Quarto adicionado!'), findsOneWidget);
      await tapButton(tester, 'Ver meus quartos');
      await scrollTo(tester, find.text('Chalé do Pequi'));
      // abre e fecha para hóspedes
      expect(find.text('Recebendo hóspedes'), findsOneWidget);
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();
      expect(find.text('Fechado'), findsOneWidget);
    });

    testWidgets('Pousada: números e atividades (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: PropertyManagementScreen()));
      await tester.pumpAndSettle();
      await tapText(tester, 'Ver como está a pousada');
      expect(find.text('Ainda não há números'), findsOneWidget);
      await tapBack(tester);
      await tester.pumpAndSettle();
      await tapText(tester, 'Atividades da propriedade');
      expect(find.text('Nenhuma atividade cadastrada'), findsOneWidget);
    });

    testWidgets('EduTur: vídeos direto, filtro por tema e busca (${w}px)', (tester) async {
      await setSize(tester, size);
      await tester.pumpWidget(const MaterialApp(home: TutorialsScreen()));
      await tester.pumpAndSettle();
      // os vídeos já aparecem na primeira tela
      expect(find.text('Assistir aula'), findsWidgets);
      await tapText(tester, 'Gestão Financeira');
      await scrollTo(tester, find.text('Assistir aula'));
      await tester.enterText(find.byType(TextField), 'instagram');
      await tester.pumpAndSettle();
      await tapText(tester, 'Todos');
      await scrollTo(tester, find.textContaining('Instagram'));
    });
  }
}
