import 'package:flutter/material.dart';

import '../app_nav.dart';
import '../models/journey.dart';
import '../models/regulation.dart';
import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/auth_modal.dart';
import '../widgets/flow_ui.dart';
import 'regulation_page.dart';

/// Aba Início: a jornada do produtor em forma de fluxograma.
/// 1 Diagnóstico → 2 Produto turístico → 3 Investimento e crédito →
/// 4 Aprender → 5 Regulamentação.
class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

enum _View { map, has, wants, analyzing, result }

class _JourneyScreenState extends State<JourneyScreen> {
  _View _view = _View.map;
  bool _forward = true;
  final Set<String> _has = {...JourneyStore.has.value};
  final Set<String> _wants = {...JourneyStore.wants.value};

  void _go(_View v, {bool forward = true}) => setState(() {
        _forward = forward;
        _view = v;
      });

  void _back() {
    switch (_view) {
      case _View.map:
        break;
      case _View.has:
        _go(_View.map, forward: false);
      case _View.wants:
        _go(_View.has, forward: false);
      case _View.analyzing:
        break;
      case _View.result:
        _go(_View.map, forward: false);
    }
  }

  Future<void> _diagnose() async {
    JourneyStore.has.value = {..._has};
    JourneyStore.wants.value = {..._wants};
    // a regulamentação passa a usar estas respostas
    RegulationStore.activities.value = JourneyStore.regulationActivities();
    _go(_View.analyzing);

    final hasT = JourneyStore.titles(_has, hasOptions);
    final wantT = JourneyStore.titles(_wants, wantOptions);
    final ai = await ApiService.diagnose(has: hasT, wants: wantT);
    Diagnosis d;
    if (ai != null && (ai['challenge'] ?? '').toString().isNotEmpty) {
      d = Diagnosis(
        challenge: ai['challenge'].toString(),
        opportunities: ((ai['opportunities'] as List?) ?? []).map((e) => e.toString()).toList(),
        firstSteps: ((ai['firstSteps'] as List?) ?? []).map((e) => e.toString()).toList(),
        byAi: true,
      );
    } else {
      d = ruleDiagnosis(_has, _wants);
    }
    JourneyStore.diagnosis.value = d;
    if (mounted) _go(_View.result);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _view == _View.map,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(child: FlowSwitcher(stepKey: _view, forward: _forward, child: _build())),
      ),
    );
  }

  Widget _build() {
    switch (_view) {
      case _View.map:
        return _buildMap();
      case _View.has:
        return FlowStepView(
          activity: 'DIAGNÓSTICO',
          step: 1,
          totalSteps: 2,
          title: 'O que você já tem na propriedade?',
          subtitle: 'Marque tudo o que já funciona ou já existe hoje.',
          onBack: _back,
          primaryLabel: 'Continuar',
          onPrimary: _has.isEmpty ? null : () => _go(_View.wants),
          children: hasOptions
              .map((o) => ChoiceCard(
                    icon: o.icon,
                    title: o.title,
                    multi: true,
                    state: _has.contains(o.id) ? ChoiceState.selected : ChoiceState.normal,
                    onTap: () => setState(() => _has.contains(o.id) ? _has.remove(o.id) : _has.add(o.id)),
                  ))
              .toList(),
        );
      case _View.wants:
        return FlowStepView(
          activity: 'DIAGNÓSTICO',
          step: 2,
          totalSteps: 2,
          title: 'O que você quer criar?',
          subtitle: 'Marque o que sonha ter para receber mais visitantes.',
          answers: [FlowAnswer('Já tem', JourneyStore.titles(_has, hasOptions).join(', '), onEdit: () => _go(_View.has, forward: false))],
          onBack: _back,
          primaryLabel: 'Fazer o diagnóstico',
          primaryIcon: Icons.auto_awesome_rounded,
          onPrimary: _wants.isEmpty ? null : _diagnose,
          children: wantOptions
              .map((o) => ChoiceCard(
                    icon: o.icon,
                    title: o.title,
                    multi: true,
                    state: _wants.contains(o.id) ? ChoiceState.selected : ChoiceState.normal,
                    onTap: () => setState(() => _wants.contains(o.id) ? _wants.remove(o.id) : _wants.add(o.id)),
                  ))
              .toList(),
        );
      case _View.analyzing:
        return const StatusView.loading(
          title: 'Fazendo o seu diagnóstico',
          message: 'A IA está cruzando o que você tem com o que quer criar.\n\nIsso leva alguns segundos.',
        );
      case _View.result:
        return _buildResult();
    }
  }

  // ---------------------------------------------------------------
  // Resultado do diagnóstico (já tem / quer criar / desafio)
  // ---------------------------------------------------------------

  Widget _buildResult() {
    final d = JourneyStore.diagnosis.value!;
    Widget chips(List<String> items, {required bool dark}) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items
              .map((t) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: dark ? RaizTurTheme.darkForest : const Color(0xFFE9A857),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(t, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: dark ? Colors.white : RaizTurTheme.darkForest)),
                  ))
              .toList(),
        );
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: Color(0xFF9A4A12));

    return FlowStepView(
      activity: 'DIAGNÓSTICO',
      title: 'Seu diagnóstico',
      subtitle: d.byAi ? 'Feito pela IA da RaizTur.' : 'Diagnóstico inicial (a IA não respondeu agora; você pode tentar de novo).',
      onBack: _back,
      backLabel: 'Jornada',
      primaryLabel: 'Seguir para a próxima etapa',
      onPrimary: () => _go(_View.map),
      children: [
        const Text('JÁ TEM', style: label),
        const SizedBox(height: 8),
        chips(JourneyStore.titles(JourneyStore.has.value, hasOptions), dark: true),
        const SizedBox(height: 18),
        const Text('QUER CRIAR', style: label),
        const SizedBox(height: 8),
        chips(JourneyStore.titles(JourneyStore.wants.value, wantOptions), dark: false),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(color: const Color(0xFFF3DCC4), borderRadius: BorderRadius.circular(14)),
          child: Text(d.challenge, style: const TextStyle(fontSize: 17, height: 1.35, fontWeight: FontWeight.w800, color: Color(0xFF8A3D0E))),
        ),
        if (d.opportunities.isNotEmpty)
          PlainCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Oportunidades', style: FlowText.cardTitle),
                const SizedBox(height: 6),
                ...d.opportunities.map((o) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.lightbulb_outline_rounded, color: RaizTurTheme.forestGreen, size: 22),
                        const SizedBox(width: 10),
                        Expanded(child: Text(o, style: FlowText.body)),
                      ]),
                    )),
              ],
            ),
          ),
        if (d.firstSteps.isNotEmpty)
          PlainCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Primeiros passos', style: FlowText.cardTitle),
                const SizedBox(height: 6),
                ...List.generate(
                  d.firstSteps.length,
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: RaizTurTheme.mintLight,
                        child: Text('${i + 1}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(d.firstSteps[i], style: FlowText.body)),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        if (!d.byAi) ...[
          SecondaryButton(label: 'Tentar com a IA de novo', icon: Icons.refresh_rounded, onPressed: _diagnose),
          const SizedBox(height: 10),
        ],
        SecondaryButton(label: 'Refazer o diagnóstico', icon: Icons.edit_outlined, onPressed: () => _go(_View.has, forward: false)),
      ],
    );
  }

  // ---------------------------------------------------------------
  // Fluxograma da jornada
  // ---------------------------------------------------------------

  Widget _buildMap() {
    return AnimatedBuilder(
      animation: Listenable.merge([JourneyStore.diagnosis, JourneyStore.visited, RegulationStore.statuses, RegulationStore.activities]),
      builder: (context, _) {
        final d = JourneyStore.diagnosis.value;
        final visited = JourneyStore.visited.value;
        final regItems = RegulationStore.applicable;
        final regOk = RegulationStore.okCount;
        final regStarted = RegulationStore.statuses.value.isNotEmpty;

        final steps = <_JourneyStep>[
          _JourneyStep(
            title: 'Diagnóstico inteligente',
            description: d == null ? 'Conte o que você tem e o que quer criar. A IA mostra o desafio para crescer.' : d.challenge,
            icon: Icons.insights_rounded,
            done: d != null,
            action: d == null ? 'Começar' : 'Ver diagnóstico',
            onTap: () => _go(d == null ? _View.has : _View.result),
          ),
          _JourneyStep(
            title: 'Produto turístico',
            description: 'Mostre a propriedade em fotos e a IA monta passeios e experiências.',
            icon: Icons.auto_awesome_rounded,
            done: visited.contains('produto'),
            action: 'Abrir Produto IA',
            onTap: () {
              JourneyStore.visit('produto');
              AppNav.go(AppNav.produto);
            },
          ),
          _JourneyStep(
            title: 'Investimento e crédito',
            description: 'Simule as parcelas e confira os documentos para pedir o crédito.',
            icon: Icons.account_balance_wallet_outlined,
            done: visited.contains('credito'),
            action: 'Abrir Crédito',
            onTap: () {
              JourneyStore.visit('credito');
              AppNav.go(AppNav.credito);
            },
          ),
          _JourneyStep(
            title: 'Aprender',
            description: 'Aulas curtas sobre reforma, divulgação, comida e dinheiro.',
            icon: Icons.play_circle_outline_rounded,
            done: visited.contains('aprender'),
            action: 'Abrir EduTur',
            onTap: () {
              JourneyStore.visit('aprender');
              AppNav.go(AppNav.edutur);
            },
          ),
          _JourneyStep(
            title: 'Regulamentação',
            description: regStarted && regItems.isNotEmpty ? '$regOk de ${regItems.length} cadastros e licenças em dia' : 'Cadastros, licenças e normas que valem para o seu negócio.',
            icon: Icons.gavel_rounded,
            done: regItems.isNotEmpty && regOk == regItems.length,
            action: regStarted ? 'Continuar' : 'Ver o que precisa',
            onTap: () => RegulationPage.open(context),
          ),
        ];
        final next = steps.indexWhere((s) => !s.done);

        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            AppHomeHeader(onAccount: () => AuthModal.show(context)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sua jornada no turismo', style: FlowText.title),
                  const SizedBox(height: 6),
                  Text(
                    next < 0 ? 'Você passou por todas as etapas!' : 'Siga as etapas. A próxima é: ${steps[next].title}.',
                    style: FlowText.subtitle,
                  ),
                  const SizedBox(height: 20),
                  for (var i = 0; i < steps.length; i++) _JourneyNode(step: steps[i], number: i + 1, isNext: i == next, isLast: i == steps.length - 1),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _JourneyStep {
  final String title;
  final String description;
  final IconData icon;
  final bool done;
  final String action;
  final VoidCallback onTap;
  const _JourneyStep({required this.title, required this.description, required this.icon, required this.done, required this.action, required this.onTap});
}

/// Um nó do fluxograma: número/check, linha que liga ao próximo e o card.
class _JourneyNode extends StatelessWidget {
  final _JourneyStep step;
  final int number;
  final bool isNext;
  final bool isLast;
  const _JourneyNode({required this.step, required this.number, required this.isNext, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final color = step.done ? RaizTurTheme.forestGreen : (isNext ? const Color(0xFFC98A00) : RaizTurTheme.textMuted);
    final status = step.done ? 'Feito' : (isNext ? 'Próxima etapa' : 'Ainda não começou');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: step.done ? RaizTurTheme.forestGreen : (isNext ? RaizTurTheme.amberLight : Colors.white),
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2.5),
                  ),
                  child: Center(
                    child: step.done
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 24)
                        : Text('$number', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color)),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 3, margin: const EdgeInsets.symmetric(vertical: 4), color: step.done ? RaizTurTheme.forestGreen : RaizTurTheme.borderMedium),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Material(
                color: isNext ? const Color(0xFFFFFBF0) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: isNext ? const Color(0xFFC98A00) : RaizTurTheme.borderMedium, width: isNext ? 2 : 1.2),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: step.onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(step.icon, color: RaizTurTheme.forestGreen, size: 24),
                          const SizedBox(width: 8),
                          Expanded(child: Text(step.title, style: FlowText.cardTitle)),
                        ]),
                        const SizedBox(height: 4),
                        Text(step.description, style: FlowText.cardText),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(step.done ? Icons.check_circle_rounded : (isNext ? Icons.arrow_circle_right_rounded : Icons.radio_button_unchecked_rounded), size: 20, color: color),
                            const SizedBox(width: 6),
                            Flexible(child: Text(status, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(step.action,
                                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen, decoration: TextDecoration.underline)),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.arrow_forward_rounded, size: 20, color: RaizTurTheme.forestGreen),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
