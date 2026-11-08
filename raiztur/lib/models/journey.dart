import 'package:flutter/material.dart';

/// Algo que o negócio já tem ou quer criar.
class JourneyOption {
  final String id;
  final String title;
  final IconData icon;

  /// Atividade equivalente na regulamentação (ver models/regulation.dart)
  final String? regulationActivity;
  const JourneyOption(this.id, this.title, this.icon, [this.regulationActivity]);
}

const hasOptions = [
  JourneyOption('pesque_pague', 'Pesque e pague', Icons.set_meal_outlined, 'aventura'),
  JourneyOption('restaurante', 'Restaurante ou café', Icons.restaurant_outlined, 'restaurante'),
  JourneyOption('hospedagem', 'Quartos ou pousada', Icons.bed_outlined, 'hospedagem'),
  JourneyOption('produtos', 'Queijo, doce, café da roça', Icons.storefront_outlined, 'produtos'),
  JourneyOption('trilha', 'Trilha, rio ou cachoeira', Icons.hiking_outlined, 'aventura'),
  JourneyOption('piscina', 'Piscina', Icons.pool_outlined, 'piscina'),
  JourneyOption('eventos', 'Espaço de eventos', Icons.celebration_outlined, 'eventos'),
  JourneyOption('lavoura', 'Lavoura, horta ou pomar', Icons.yard_outlined),
  JourneyOption('animais', 'Gado, cavalos ou criação', Icons.agriculture_outlined),
];

const wantOptions = [
  JourneyOption('chales', 'Chalés', Icons.cottage_outlined, 'hospedagem'),
  JourneyOption('quartos', 'Quartos ou pousada', Icons.bed_outlined, 'hospedagem'),
  JourneyOption('camping', 'Camping', Icons.holiday_village_outlined, 'hospedagem'),
  JourneyOption('piscina', 'Piscinas e toboágua', Icons.pool_outlined, 'piscina'),
  JourneyOption('eventos', 'Eventos e festas', Icons.celebration_outlined, 'eventos'),
  JourneyOption('eventos_corp', 'Eventos corporativos', Icons.business_center_outlined, 'eventos'),
  JourneyOption('restaurante', 'Restaurante ou café colonial', Icons.restaurant_outlined, 'restaurante'),
  JourneyOption('trilhas', 'Trilhas e passeios', Icons.hiking_outlined, 'aventura'),
  JourneyOption('loja', 'Loja de produtos da roça', Icons.storefront_outlined, 'produtos'),
  JourneyOption('vivencias', 'Vivências: ordenha, colheita', Icons.agriculture_outlined),
];

/// Resultado do diagnóstico.
class Diagnosis {
  final String challenge;
  final List<String> opportunities;
  final List<String> firstSteps;

  /// true = gerado pela IA; false = regras do app (IA indisponível)
  final bool byAi;
  const Diagnosis({required this.challenge, required this.opportunities, required this.firstSteps, required this.byAi});
}

/// Estado da jornada do produtor (mantido enquanto o app estiver aberto).
class JourneyStore {
  static final ValueNotifier<Set<String>> has = ValueNotifier({});
  static final ValueNotifier<Set<String>> wants = ValueNotifier({});
  static final ValueNotifier<Diagnosis?> diagnosis = ValueNotifier(null);

  /// Etapas marcadas como visitadas (ex.: 'produto', 'credito', 'aprender', 'regulamentacao')
  static final ValueNotifier<Set<String>> visited = ValueNotifier({});

  static void visit(String step) => visited.value = {...visited.value, step};

  /// Etapas concluídas de verdade (ex.: 'produto' quando a IA monta o
  /// produto, 'aprender' quando assiste a uma aula). A trilha avança por aqui.
  static final ValueNotifier<Set<String>> completed = ValueNotifier({});

  static void complete(String step) {
    if (!completed.value.contains(step)) completed.value = {...completed.value, step};
  }

  static List<String> titles(Set<String> ids, List<JourneyOption> options) =>
      options.where((o) => ids.contains(o.id)).map((o) => o.title).toList();

  /// Atividades de regulamentação que vêm do que já tem + quer criar
  static Set<String> regulationActivities() => {
        ...hasOptions.where((o) => has.value.contains(o.id) && o.regulationActivity != null).map((o) => o.regulationActivity!),
        ...wantOptions.where((o) => wants.value.contains(o.id) && o.regulationActivity != null).map((o) => o.regulationActivity!),
        if (wants.value.isNotEmpty) 'obras',
      };
}

/// Diagnóstico por regras, usado quando a IA não responde.
Diagnosis ruleDiagnosis(Set<String> has, Set<String> wants) {
  final hasT = JourneyStore.titles(has, hasOptions);
  final wantT = JourneyStore.titles(wants, wantOptions);
  final main = hasT.isNotEmpty ? hasT.first.toLowerCase() : 'propriedade rural';
  final newKinds = wantT.map((w) => w.toLowerCase()).join(', ');

  final challenge = wantT.isEmpty
      ? 'Desafio: transformar o $main em uma experiência que faça o visitante voltar e indicar.'
      : 'Desafio: mostrar que o negócio é mais que $main, com $newKinds, sem perder o que já atrai visitantes.';

  final opportunities = <String>[
    if (has.contains('restaurante') || has.contains('produtos')) 'Usar a comida e os produtos da roça como parte da experiência.',
    if (wants.any((w) => w.startsWith('eventos'))) 'Eventos ocupam a estrutura nos dias de pouco movimento.',
    if (wants.any((w) => ['chales', 'quartos', 'camping'].contains(w))) 'Hospedagem faz o visitante ficar mais tempo e gastar mais.',
    if (has.contains('pesque_pague') || has.contains('trilha')) 'A natureza que você já tem é o principal atrativo: valorize nas fotos.',
    'Começar pelo que custa menos e já dá retorno, e crescer por etapas.',
  ];

  return Diagnosis(
    challenge: challenge,
    opportunities: opportunities.take(3).toList(),
    firstSteps: const [
      'Formatar o produto turístico com o Produto IA.',
      'Conferir cadastros e licenças na Regulamentação.',
      'Simular o crédito para as obras.',
    ],
    byAi: false,
  );
}
