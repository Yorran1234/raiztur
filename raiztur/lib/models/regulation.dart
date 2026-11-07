import 'package:flutter/material.dart';

/// Atividade do negócio que define quais cadastros, licenças e normas se aplicam.
class BusinessActivity {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  const BusinessActivity(this.id, this.title, this.description, this.icon);
}

const businessActivities = [
  BusinessActivity('hospedagem', 'Hospedagem', 'Quartos, chalés ou camping', Icons.bed_outlined),
  BusinessActivity('restaurante', 'Restaurante ou café', 'Servir comida para visitantes', Icons.restaurant_outlined),
  BusinessActivity('piscina', 'Piscina', 'Para hóspedes ou visitantes', Icons.pool_outlined),
  BusinessActivity('eventos', 'Eventos e festas', 'Casamentos, shows, festas', Icons.celebration_outlined),
  BusinessActivity('aventura', 'Trilha, cachoeira ou aventura', 'Passeios na natureza', Icons.hiking_outlined),
  BusinessActivity('produtos', 'Venda de queijo, doce, leite', 'Produtos feitos na propriedade', Icons.storefront_outlined),
  BusinessActivity('obras', 'Obras novas', 'Construir chalés, ampliar, reformar', Icons.construction_outlined),
];

/// Situação informada pelo produtor para cada item.
enum RegStatus { ok, doing, missing }

extension RegStatusText on RegStatus {
  String get label => switch (this) { RegStatus.ok => 'Em dia', RegStatus.doing => 'Providenciando', RegStatus.missing => 'Não tenho' };
  IconData get icon => switch (this) {
        RegStatus.ok => Icons.check_circle_rounded,
        RegStatus.doing => Icons.hourglass_top_rounded,
        RegStatus.missing => Icons.error_outline_rounded,
      };
}

/// Um cadastro, licença ou norma que pode se aplicar ao negócio.
class RegulationItem {
  final String id;
  final String title;
  final String agency; // órgão responsável
  final String what;
  final List<String> steps;
  final IconData icon;

  /// Atividades que fazem o item se aplicar (vazio = vale para todo negócio)
  final Set<String> appliesTo;
  const RegulationItem({required this.id, required this.title, required this.agency, required this.what, required this.steps, required this.icon, this.appliesTo = const {}});

  bool appliesFor(Set<String> activities) => appliesTo.isEmpty || appliesTo.any(activities.contains);

  /// Por que se aplica, com base no que o produtor marcou
  String reasonFor(Set<String> activities) {
    if (appliesTo.isEmpty) return 'Vale para todo negócio aberto ao público na zona rural.';
    final names = businessActivities.where((a) => appliesTo.contains(a.id) && activities.contains(a.id)).map((a) => a.title.toLowerCase());
    return 'Porque você marcou: ${names.join(', ')}.';
  }
}

/// Regras do diagnóstico inicial (orientação; cada item deve ser confirmado com o órgão).
const regulationItems = [
  RegulationItem(
    id: 'alvara',
    title: 'Alvará de funcionamento',
    agency: 'Prefeitura da sua cidade',
    what: 'Autorização da prefeitura para o negócio funcionar. Para tirar, normalmente é preciso ter CNPJ ou MEI.',
    icon: Icons.storefront_outlined,
    steps: [
      'Abra o CNPJ ou MEI (a Sala do Empreendedor da prefeitura ajuda de graça).',
      'Peça o alvará na prefeitura ou no site dela, informando as atividades do negócio.',
      'A prefeitura pode exigir antes as licenças dos bombeiros e da vigilância sanitária.',
    ],
  ),
  RegulationItem(
    id: 'cadastur',
    title: 'Cadastro de turismo (Cadastur)',
    agency: 'Ministério do Turismo',
    what: 'Cadastro obrigatório por lei para meios de hospedagem e organizadores de eventos. É gratuito e ajuda a conseguir crédito.',
    icon: Icons.travel_explore_outlined,
    appliesTo: {'hospedagem', 'eventos'},
    steps: [
      'Entre em cadastur.turismo.gov.br com a conta gov.br.',
      'Cadastre o CNPJ e escolha a atividade (ex.: meio de hospedagem).',
      'O certificado sai no site e vale por 2 anos: anote para renovar.',
    ],
  ),
  RegulationItem(
    id: 'bombeiros',
    title: 'Segurança contra incêndio',
    agency: 'Corpo de Bombeiros Militar de Goiás',
    what: 'Certificado de conformidade (CERCON) que mostra que o local tem extintores, saídas e sinalização para receber público.',
    icon: Icons.local_fire_department_outlined,
    appliesTo: {'hospedagem', 'restaurante', 'eventos'},
    steps: [
      'Acesse o site do Corpo de Bombeiros de Goiás e veja o tipo de processo para o tamanho do seu negócio.',
      'Instale extintores, luzes de emergência e placas de saída conforme a orientação.',
      'Peça a vistoria e guarde o certificado: ele tem validade.',
    ],
  ),
  RegulationItem(
    id: 'sanitaria',
    title: 'Vigilância sanitária',
    agency: 'Vigilância Sanitária do município',
    what: 'Licença que confere a higiene de cozinha, quartos, água e piscina usados pelos visitantes.',
    icon: Icons.health_and_safety_outlined,
    appliesTo: {'restaurante', 'produtos', 'hospedagem', 'piscina'},
    steps: [
      'Procure a Vigilância Sanitária da prefeitura e pergunte quais documentos levar.',
      'Quem manipula alimentos deve fazer o curso de boas práticas (o Sebrae e o Senac oferecem).',
      'Prepare o local para a vistoria: água tratada, cozinha limpa, lixo separado.',
    ],
  ),
  RegulationItem(
    id: 'inspecao',
    title: 'Inspeção de produtos de origem animal',
    agency: 'Prefeitura (SIM) ou Agrodefesa – Goiás (SIE)',
    what: 'Queijo, doce de leite e outros produtos de origem animal precisam de selo de inspeção para serem vendidos.',
    icon: Icons.verified_outlined,
    appliesTo: {'produtos'},
    steps: [
      'Para vender só no município, procure o Serviço de Inspeção Municipal (SIM).',
      'Para vender em todo o estado, procure a Agrodefesa (SIE).',
      'Produtos artesanais podem ter o Selo Arte: pergunte à Emater ou à Agrodefesa.',
    ],
  ),
  RegulationItem(
    id: 'ambiental',
    title: 'Licença ambiental',
    agency: 'Secretaria de Meio Ambiente do município ou SEMAD-GO',
    what: 'Autorização para obras e atividades que mexem com a natureza. Negócios pequenos muitas vezes só precisam de uma dispensa.',
    icon: Icons.eco_outlined,
    appliesTo: {'obras', 'aventura', 'piscina'},
    steps: [
      'Pergunte à secretaria de meio ambiente se a sua atividade precisa de licença ou só de dispensa.',
      'Não construa em beira de rio, nascente ou mata protegida (APP) sem autorização.',
      'Guarde a licença ou a dispensa: o banco e a prefeitura podem pedir.',
    ],
  ),
  RegulationItem(
    id: 'car',
    title: 'CAR – Cadastro Ambiental Rural',
    agency: 'SEMAD-GO (car.gov.br)',
    what: 'Cadastro ambiental obrigatório de todo imóvel rural.',
    icon: Icons.forest_outlined,
    steps: [
      'Consulte ou faça o cadastro em car.gov.br.',
      'A Emater ou o sindicato rural ajudam de graça.',
      'Guarde o recibo de inscrição.',
    ],
  ),
  RegulationItem(
    id: 'agua',
    title: 'Uso da água (outorga)',
    agency: 'SEMAD-GO',
    what: 'Se a água da piscina ou dos hóspedes vem de poço, rio ou nascente, o uso pode precisar de outorga ou cadastro.',
    icon: Icons.water_drop_outlined,
    appliesTo: {'piscina', 'hospedagem'},
    steps: [
      'Veja de onde vem a água: rede pública não precisa de outorga.',
      'Se for poço ou rio, pergunte à SEMAD-GO se precisa de outorga ou só de cadastro de uso insignificante.',
      'Faça a análise da água pelo menos uma vez por ano.',
    ],
  ),
  RegulationItem(
    id: 'aventura',
    title: 'Segurança no turismo de aventura',
    agency: 'Normas ABNT e Ministério do Turismo',
    what: 'Trilhas, cachoeiras e esportes de aventura precisam de plano de segurança, condutores preparados e equipamentos em bom estado.',
    icon: Icons.hiking_outlined,
    appliesTo: {'aventura'},
    steps: [
      'Faça um plano de segurança: riscos de cada passeio e o que fazer em emergência.',
      'Use condutores com curso de primeiros socorros.',
      'Contrate seguro de acidentes para os visitantes.',
      'Siga as normas da ABNT para turismo de aventura (ex.: ABNT NBR ISO 21101).',
    ],
  ),
  RegulationItem(
    id: 'eventos',
    title: 'Autorização de eventos e música',
    agency: 'Prefeitura e ECAD',
    what: 'Festas e shows abertos ao público podem precisar de alvará do evento, e música tocada pede recolhimento ao ECAD.',
    icon: Icons.celebration_outlined,
    appliesTo: {'eventos'},
    steps: [
      'Para cada evento grande, peça o alvará de evento na prefeitura.',
      'Veja se os bombeiros precisam aprovar o evento.',
      'Se tiver música, consulte o ECAD (ecad.org.br) sobre a taxa.',
    ],
  ),
  RegulationItem(
    id: 'acessibilidade',
    title: 'Acessibilidade',
    agency: 'Prefeitura (no projeto da obra)',
    what: 'Pousadas construídas ou reformadas precisam ter quartos e caminhos acessíveis para pessoas com deficiência (Decreto 9.296/2018).',
    icon: Icons.accessible_outlined,
    appliesTo: {'obras'},
    steps: [
      'Peça ao pedreiro ou arquiteto um projeto com portas largas, rampa e banheiro adaptado.',
      'Confira com a prefeitura quantos quartos acessíveis são exigidos para o tamanho da pousada.',
    ],
  ),
];

/// Acompanhamento da regulamentação (mantido enquanto o app estiver aberto).
class RegulationStore {
  static final ValueNotifier<Set<String>> activities = ValueNotifier({});
  static final ValueNotifier<bool?> operating = ValueNotifier(null);
  static final ValueNotifier<Map<String, RegStatus>> statuses = ValueNotifier({});

  static List<RegulationItem> get applicable => regulationItems.where((i) => i.appliesFor(activities.value)).toList();

  static void setStatus(String id, RegStatus s) => statuses.value = {...statuses.value, id: s};

  static int get okCount => applicable.where((i) => statuses.value[i.id] == RegStatus.ok).length;
}
