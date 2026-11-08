import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:verdex/models/credit_application.dart';
import 'package:verdex/models/journey.dart';
import 'package:verdex/models/property_profile.dart';
import 'package:verdex/models/regulation.dart';
import 'package:verdex/services/progress_service.dart';

void clearStores() {
  JourneyStore.has.value = {};
  JourneyStore.wants.value = {};
  JourneyStore.diagnosis.value = null;
  JourneyStore.visited.value = {};
  JourneyStore.completed.value = {};
  RegulationStore.activities.value = {};
  RegulationStore.operating.value = null;
  RegulationStore.statuses.value = {};
  mockCreditApplications.clear();
  ProposalNotifier.proposals.value = [];
  RoomStore.byProperty.value = {};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    ProgressService.stop();
    clearStores();
    SharedPreferences.setMockInitialValues({});
  });

  void fillProgress() {
    JourneyStore.has.value = {'pesque_pague'};
    JourneyStore.wants.value = {'chales'};
    JourneyStore.diagnosis.value = const Diagnosis(challenge: 'Desafio: virar destino', opportunities: ['a'], firstSteps: ['b'], byAi: true);
    JourneyStore.completed.value = {'produto', 'aprender'};
    RegulationStore.activities.value = {'hospedagem'};
    RegulationStore.statuses.value = {'cadastur': RegStatus.ok};
    ProposalNotifier.addProposal(offerId: 'o1', bankName: 'Sicredi', lineName: 'Pronampe', requestedAmount: 50000, installments: 48, monthlyPayment: 1300);
    RoomStore.of('prop_minha').add({'title': 'Chalé do Pequi', 'price': 250.0, 'status': 'Novo', 'isAvailable': true, 'image': null});
    RoomStore.changed();
  }

  void expectProgress() {
    expect(JourneyStore.has.value, {'pesque_pague'});
    expect(JourneyStore.wants.value, {'chales'});
    expect(JourneyStore.diagnosis.value?.challenge, 'Desafio: virar destino');
    expect(JourneyStore.completed.value, {'produto', 'aprender'});
    expect(RegulationStore.statuses.value['cadastur'], RegStatus.ok);
    expect(ProposalNotifier.proposals.value.single.lineName, 'Pronampe');
    expect(RoomStore.byProperty.value['prop_minha']?.single['title'], 'Chalé do Pequi');
  }

  test('progresso vira JSON e volta igual', () {
    fillProgress();
    final json = jsonDecode(jsonEncode(ProgressService.toJson())) as Map<String, dynamic>;
    clearStores();
    ProgressService.apply(json);
    expectProgress();
  });

  test('salva sozinho e restaura ao entrar de novo (sem começar do zero)', () async {
    await ProgressService.start('usuario-1');
    fillProgress();
    // salva 1,5 s depois da última mudança
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    ProgressService.stop();

    // saiu da conta: tela limpa
    clearStores();
    expect(JourneyStore.diagnosis.value, isNull);

    // entrou de novo: a trilha volta de onde parou
    await ProgressService.start('usuario-1');
    expectProgress();
    ProgressService.stop();
  });

  test('um usuário não recebe o progresso de outro', () async {
    await ProgressService.start('usuario-1');
    fillProgress();
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    ProgressService.stop();
    clearStores();

    await ProgressService.start('usuario-2');
    expect(JourneyStore.diagnosis.value, isNull);
    expect(ProposalNotifier.proposals.value, isEmpty);
    ProgressService.stop();
  });
}
