import 'package:flutter/material.dart';

import 'credit_application.dart';
import 'journey.dart';

/// Persona de demonstração: Valdecir Júnior e o Pesque Pague Fama,
/// perto da Cachoeira Fama (GO), que está virando o EcoPark Fama.
///
/// [DemoPersona.load] deixa o app já preenchido com o caso real:
/// diagnóstico feito, plano montado e o crédito de R$ 150 mil
/// PRÉ-APROVADO no Sicredi (Pronampe). O crédito ainda depende da
/// validação da propriedade, que está em reforma. Tudo o que aparece
/// como "com o plano" é projeção, não resultado.
class DemoPersona {
  static const producerName = 'Valdecir Júnior';
  static const businessToday = 'Pesque Pague Fama';
  static const businessPlan = 'EcoPark Fama';
  static const place = 'Perto da Cachoeira Fama, Goiás';

  // Fotos e vídeos (pasta assets/fama)
  static const photo = 'assets/fama/valdecir.jpg';
  static const todayPhotos = [
    'assets/fama/fama-entrada-noite.jpg',
    'assets/fama/fama-lago-noite.jpg',
    'assets/fama/fama-obras.jpg',
  ];
  static const todayVideos = [
    'assets/fama/fama-video-1.mp4',
    'assets/fama/fama-video-2.mp4',
  ];
  static const planPhoto = 'assets/fama/ecopark-fama.jpg';
  static const creditPhoto = 'assets/fama/sicredi-validacao.jpg';

  static const creditAmount = 150000.0;
  static const creditBank = 'Sicredi Cooperativa';
  static const creditLine = 'Pronampe';

  /// Como o negócio está hoje x como fica com o plano Raiztur.
  static const comparison = <PlanCompare>[
    PlanCompare(
      Icons.storefront_outlined,
      'Nome e marca',
      'Pesque Pague Fama',
      'EcoPark Fama',
    ),
    PlanCompare(
      Icons.groups_outlined,
      'Quem vem',
      'Pescadores, no fim de semana',
      'Famílias, empresas e turistas da Cachoeira Fama',
    ),
    PlanCompare(
      Icons.schedule_outlined,
      'Quanto tempo fica',
      'Algumas horas',
      'O dia todo ou o fim de semana, com hospedagem',
    ),
    PlanCompare(
      Icons.payments_outlined,
      'De onde vem a renda',
      'Pesca e restaurante',
      'Ingresso do parque, pesca, restaurante, chalés e eventos',
    ),
    PlanCompare(
      Icons.construction_outlined,
      'Estrutura',
      'Lagos de pesca, restaurante e pérgola iluminada',
      '+ chalés, piscinas com toboágua e espaço para eventos',
    ),
  ];

  /// Produtos turísticos montados no plano
  static const products = <PlanItem>[
    PlanItem(
      Icons.family_restroom_rounded,
      'Dia em família',
      'Pesca, almoço caseiro e piscinas',
    ),
    PlanItem(
      Icons.business_center_outlined,
      'Evento corporativo',
      'Espaço e lazer no mesmo lugar',
    ),
    PlanItem(
      Icons.hiking_rounded,
      'Passeio ecológico',
      'Guiado, em meio à natureza da região',
    ),
  ];

  /// As cinco etapas do plano e onde cada uma está
  static const steps = <PlanStep>[
    PlanStep(
      Icons.search_rounded,
      'Diagnóstico',
      'Potencial turístico identificado: a marca ainda é vista só como pesque e pague.',
      PlanStatus.done,
    ),
    PlanStep(
      Icons.route_rounded,
      'Produto turístico',
      'Dia em família, evento corporativo e passeio ecológico, com roteiro e preço.',
      PlanStatus.done,
    ),
    PlanStep(
      Icons.school_outlined,
      'Capacitação',
      'Acolhimento, hospedagem em chalés, eventos e divulgação digital.',
      PlanStatus.doing,
    ),
    PlanStep(
      Icons.account_balance_outlined,
      'Crédito',
      'R\$ 150 mil pré-aprovados no Sicredi, pelo Pronampe. Falta a validação da propriedade, que está em reforma.',
      PlanStatus.doing,
    ),
    PlanStep(
      Icons.fact_check_outlined,
      'Regulamentação',
      'Cadastro de turismo, licença ambiental, alvará e vigilância sanitária.',
      PlanStatus.doing,
    ),
  ];

  static int get stepsDone =>
      steps.where((s) => s.status == PlanStatus.done).length;

  static bool _loaded = false;

  /// Preenche o app com o caso do Valdecir (só uma vez).
  static void load() {
    if (_loaded) return;
    _loaded = true;

    JourneyStore.has.value = {'pesque_pague', 'restaurante'};
    JourneyStore.wants.value = {'chales', 'piscina', 'eventos_corp'};
    JourneyStore.diagnosis.value = const Diagnosis(
      challenge:
          'Desafio: reposicionar a marca, que ainda é vista só como pesque e pague, e virar o EcoPark Fama sem perder quem já frequenta.',
      opportunities: [
        'A Cachoeira Fama, ali perto, já traz turistas para a região.',
        'Chalés fazem o visitante ficar o fim de semana e gastar mais.',
        'Eventos corporativos ocupam a estrutura nos dias de semana.',
      ],
      firstSteps: [
        'Montar os pacotes: dia em família, evento corporativo e passeio ecológico.',
        'Treinar a equipe para receber famílias e empresas.',
        'Concluir a validação da propriedade para liberar o crédito pré-aprovado de R\$ 150 mil.',
      ],
      byAi: true,
    );
    JourneyStore.visited.value = {
      ...JourneyStore.visited.value,
      'diagnostico',
      'produto',
      'credito',
    };

    final preApproved = CreditApplication(
      id: 'app_fama_sicredi',
      protocol: 'RAIZ-1500',
      offerId: 'sicredi_pronampe',
      bankName: creditBank,
      lineName: creditLine,
      requestedAmount: creditAmount,
      installments: 48,
      monthlyPayment: 0,
      // Pré-aprovado: falta a vistoria/validação da propriedade em reforma
      status: 'DOCS_PENDENTES',
      createdAt: DateTime(2026, 10, 26),
      purpose:
          'Chalés, piscinas com toboágua e espaço para eventos do EcoPark Fama',
      requiredDocuments: const [
        ApplicationDocument(
          title: 'Documento pessoal (RG ou CNH)',
          description: 'Documento com foto do produtor',
          isUploaded: true,
          uploadedFileName: 'documento_valdecir.pdf',
        ),
        ApplicationDocument(
          title: 'Plano de negócio Raiztur',
          description: 'No formato pedido pelo banco',
          isUploaded: true,
          uploadedFileName: 'plano_ecopark_fama.pdf',
        ),
      ],
    );
    mockCreditApplications
      ..removeWhere((a) => a.id == preApproved.id)
      ..insert(0, preApproved);
    ProposalNotifier.proposals.value = List.from(mockCreditApplications);
  }
}

class PlanCompare {
  final IconData icon;
  final String label;
  final String today;
  final String plan;
  const PlanCompare(this.icon, this.label, this.today, this.plan);
}

class PlanItem {
  final IconData icon;
  final String title;
  final String description;
  const PlanItem(this.icon, this.title, this.description);
}

enum PlanStatus { done, doing }

class PlanStep {
  final IconData icon;
  final String title;
  final String description;
  final PlanStatus status;
  const PlanStep(this.icon, this.title, this.description, this.status);
}
