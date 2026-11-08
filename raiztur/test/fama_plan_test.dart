import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verdex/models/credit_application.dart';
import 'package:verdex/models/demo_persona.dart';
import 'package:verdex/models/journey.dart';
import 'package:verdex/models/property_profile.dart';
import 'package:verdex/screens/fama_plan_screen.dart';

void main() {
  setUpAll(DemoPersona.load);

  test('Persona Valdecir já vem preenchida: propriedade, diagnóstico e crédito', () {
    final p = PropertySelection.current;
    expect(p.name, 'Pesque Pague Fama');
    expect(p.producerName, 'Valdecir Júnior');
    expect(JourneyStore.diagnosis.value, isNotNull);
    expect(JourneyStore.has.value, containsAll(['pesque_pague', 'restaurante']));
    final credit = ProposalNotifier.proposals.value.single;
    expect(credit.bankName, contains('Sicredi'));
    expect(credit.requestedAmount, 150000);
    expect(credit.status, 'DOCS_PENDENTES', reason: 'pré-aprovado: falta validar a propriedade');
  });

  for (final size in const [Size(360, 740), Size(1280, 800)]) {
    testWidgets('Meu plano: hoje x com o plano, etapas e crédito (${size.width.toInt()}px)', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: FamaPlanScreen()));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Do Pesque Pague Fama ao EcoPark Fama'), findsOneWidget);
      expect(find.text('Valdecir Júnior'), findsOneWidget);
      expect(find.text('Pesque Pague Fama hoje'), findsOneWidget);
      expect(find.text('Sem som'), findsWidgets, reason: 'vídeos tocam sem áudio');

      await tester.tap(find.text('Com o plano'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('EcoPark Fama: projeção com o plano'), findsOneWidget);
      expect(find.text('Dia em família'), findsOneWidget);

      final list = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(find.text('CRÉDITO PRÉ-APROVADO'), 300, scrollable: list);
      expect(find.text('R\$ 150 mil'), findsWidgets);
      expect(find.textContaining('Pronampe'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
