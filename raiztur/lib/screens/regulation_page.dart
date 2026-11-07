import 'package:flutter/material.dart';

import '../models/journey.dart';
import '../models/regulation.dart';
import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';

/// Etapa 5 da jornada: quais cadastros, licenças e normas se aplicam ao
/// negócio e se estão em dia. Diagnóstico inicial por regras; cada item
/// deve ser confirmado com o órgão responsável.
class RegulationPage extends StatefulWidget {
  const RegulationPage({super.key});

  static void open(BuildContext context) {
    JourneyStore.visit('regulamentacao');
    // Aproveita as respostas do diagnóstico, sem perguntar de novo
    if (RegulationStore.activities.value.isEmpty) {
      final fromJourney = JourneyStore.regulationActivities();
      if (fromJourney.isNotEmpty) RegulationStore.activities.value = fromJourney;
    }
    FlowNav.push(context, id: 'regulamentacao', title: 'Regulamentação', builder: (_) => const RegulationPage());
  }

  @override
  State<RegulationPage> createState() => _RegulationPageState();
}

enum _View { activities, operating, list, item }

class _RegulationPageState extends State<RegulationPage> {
  late _View _view = RegulationStore.activities.value.isEmpty
      ? _View.activities
      : (RegulationStore.operating.value == null ? _View.operating : _View.list);
  bool _forward = true;
  late final Set<String> _activities = {...RegulationStore.activities.value};
  RegulationItem? _item;

  void _go(_View v, {bool forward = true}) => setState(() {
        _forward = forward;
        _view = v;
      });

  void _back() {
    switch (_view) {
      case _View.activities:
        FlowNav.close(context);
      case _View.operating:
        _go(_View.activities, forward: false);
      case _View.list:
        FlowNav.close(context);
      case _View.item:
        _go(_View.list, forward: false);
    }
  }

  List<FlowAnswer> get _answers => [
        if (RegulationStore.activities.value.isNotEmpty && _view != _View.activities)
          FlowAnswer('O negócio tem', businessActivities.where((a) => RegulationStore.activities.value.contains(a.id)).map((a) => a.title).join(', '),
              onEdit: () => _go(_View.activities, forward: false)),
        if (RegulationStore.operating.value != null && (_view == _View.list || _view == _View.item))
          FlowAnswer('Situação', RegulationStore.operating.value! ? 'Já funciona' : 'Vai abrir', onEdit: () => _go(_View.operating, forward: false)),
      ];

  @override
  Widget build(BuildContext context) {
    FlowNav.onBack(context, () {
      if (_view == _View.list || _view == _View.activities) return false;
      _back();
      return true;
    });
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(bottom: false, child: FlowSwitcher(stepKey: '$_view${_item?.id}', forward: _forward, child: _build())),
    );
  }

  Widget _build() {
    switch (_view) {
      case _View.activities:
        return FlowStepView(
          activity: 'REGULAMENTAÇÃO',
          step: 1,
          totalSteps: 3,
          title: 'O que existe ou vai existir no seu negócio?',
          subtitle: 'Marque tudo o que tem hoje e o que quer criar.',
          onBack: _back,
          primaryLabel: 'Continuar',
          onPrimary: _activities.isEmpty
              ? null
              : () {
                  RegulationStore.activities.value = {..._activities};
                  _go(RegulationStore.operating.value == null ? _View.operating : _View.list);
                },
          children: businessActivities
              .map((a) => ChoiceCard(
                    icon: a.icon,
                    title: a.title,
                    description: a.description,
                    multi: true,
                    state: _activities.contains(a.id) ? ChoiceState.selected : ChoiceState.normal,
                    onTap: () => setState(() => _activities.contains(a.id) ? _activities.remove(a.id) : _activities.add(a.id)),
                  ))
              .toList(),
        );

      case _View.operating:
        final v = RegulationStore.operating.value;
        return FlowStepView(
          activity: 'REGULAMENTAÇÃO',
          step: 2,
          totalSteps: 3,
          title: 'O negócio já recebe clientes?',
          answers: _answers,
          onBack: _back,
          children: [
            ChoiceCard(
              icon: Icons.storefront_outlined,
              title: 'Sim, já funciona',
              description: 'Vamos ver o que precisa estar em dia',
              state: v == true ? ChoiceState.selected : ChoiceState.normal,
              onTap: () {
                RegulationStore.operating.value = true;
                _go(_View.list);
              },
            ),
            ChoiceCard(
              icon: Icons.construction_outlined,
              title: 'Ainda vai abrir',
              description: 'Vamos ver o que providenciar antes',
              state: v == false ? ChoiceState.selected : ChoiceState.normal,
              onTap: () {
                RegulationStore.operating.value = false;
                _go(_View.list);
              },
            ),
          ],
        );

      case _View.list:
        return ValueListenableBuilder<Map<String, RegStatus>>(
          valueListenable: RegulationStore.statuses,
          builder: (context, statuses, _) {
            final items = RegulationStore.applicable;
            final ok = items.where((i) => statuses[i.id] == RegStatus.ok).length;
            return FlowStepView(
              activity: 'REGULAMENTAÇÃO',
              step: 3,
              totalSteps: 3,
              title: RegulationStore.operating.value == false ? 'O que providenciar antes de abrir' : 'Cadastros, licenças e normas',
              subtitle: 'Diagnóstico inicial para o seu negócio. Toque em cada item para ver as orientações e marcar como está.',
              answers: _answers,
              onBack: _back,
              backLabel: 'Sair',
              children: [
                PlainCard(
                  child: Row(
                    children: [
                      Icon(ok == items.length ? Icons.verified_rounded : Icons.fact_check_outlined, size: 34, color: RaizTurTheme.forestGreen),
                      const SizedBox(width: 12),
                      Expanded(child: Text('$ok de ${items.length} em dia', style: FlowText.cardTitle)),
                    ],
                  ),
                ),
                ...items.map((i) {
                  final s = statuses[i.id];
                  return ChoiceCard(
                    icon: i.icon,
                    title: i.title,
                    description: '${i.agency}\n${s == null ? 'A confirmar com o órgão' : s.label}',
                    state: s == RegStatus.ok ? ChoiceState.done : ChoiceState.normal,
                    badge: s == null ? 'Ver orientações' : s.label,
                    onTap: () {
                      setState(() => _item = i);
                      _go(_View.item);
                    },
                  );
                }),
                const HelpTip(
                  'Esta lista é uma orientação inicial e não substitui a consulta aos órgãos. As exigências podem variar por município.',
                  icon: Icons.info_outline_rounded,
                ),
              ],
            );
          },
        );

      case _View.item:
        final i = _item!;
        final s = RegulationStore.statuses.value[i.id];
        void choose(RegStatus v) {
          RegulationStore.setStatus(i.id, v);
          _go(_View.list, forward: false);
        }

        return FlowStepView(
          activity: 'REGULAMENTAÇÃO',
          title: i.title,
          answers: _answers,
          onBack: _back,
          children: [
            PlainCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(i.what, style: FlowText.body),
                  const SizedBox(height: 8),
                  InfoRow(icon: Icons.account_balance_outlined, label: 'Órgão responsável', value: i.agency),
                  Text(i.reasonFor(RegulationStore.activities.value), style: FlowText.cardText),
                ],
              ),
            ),
            PlainCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Passo a passo', style: FlowText.cardTitle),
                  const SizedBox(height: 6),
                  ...List.generate(
                    i.steps.length,
                    (n) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 13,
                            backgroundColor: RaizTurTheme.mintLight,
                            child: Text('${n + 1}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(i.steps[n], style: FlowText.body)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Text('Como está isso no seu negócio?', style: FlowText.cardTitle),
            const SizedBox(height: 10),
            for (final v in RegStatus.values)
              ChoiceCard(
                icon: v.icon,
                title: switch (v) { RegStatus.ok => 'Já tenho e está em dia', RegStatus.doing => 'Estou providenciando', RegStatus.missing => 'Ainda não tenho' },
                state: s == v ? ChoiceState.selected : ChoiceState.normal,
                onTap: () => choose(v),
              ),
            const HelpTip('Confirme sempre com o órgão: as regras podem mudar e variam por cidade.', icon: Icons.info_outline_rounded),
          ],
        );
    }
  }
}
