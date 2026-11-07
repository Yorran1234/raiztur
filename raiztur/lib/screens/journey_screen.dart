import 'package:flutter/material.dart';

import '../models/journey.dart';
import '../models/regulation.dart';
import '../services/api_service.dart';
import '../navigation/app_flows.dart';
import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';
import 'regulation_page.dart';
import 'tourism_product_builder_screen.dart';
import 'tutorials_screen.dart';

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
    FlowNav.onBack(context, () {
      if (_view == _View.map) return false;
      if (_view != _View.analyzing) _back();
      return true;
    });
    FlowNav.reportStatus(context, switch (_view) {
      _View.has || _View.wants => 'Diagnóstico em andamento',
      _ => null,
    });
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(bottom: false, child: FlowSwitcher(stepKey: _view, forward: _forward, child: _build())),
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
              FlowNav.push(context, id: 'produto', title: 'Produto turístico', builder: (_) => const TourismProductBuilderScreen());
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
              AppFlows.openCredito();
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
              FlowNav.push(context, id: 'aprender', title: 'Aprender', builder: (_) => const TutorialsScreen());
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

        return FlowStepView(
          activity: 'CRESCER MEU NEGÓCIO',
          title: 'Sua jornada no turismo',
          subtitle: next < 0 ? 'Você passou por todas as etapas!' : 'Siga as etapas. A próxima é: ${steps[next].title}.',
          onBack: () => FlowNav.exit(context),
          backLabel: 'Início',
          children: [
            _TrailMap(steps: steps, next: next),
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

/// Mapa da jornada em forma de trilha: paradas em ziguezague ligadas por
/// um caminho em curva. O trecho já percorrido fica verde e cheio; o que
/// falta, tracejado.
class _TrailMap extends StatelessWidget {
  final List<_JourneyStep> steps;
  final int next;
  const _TrailMap({required this.steps, required this.next});

  static const _palette = [
    (HubColors.green, HubColors.greenEnd),
    (HubColors.gold, HubColors.goldEnd),
    (HubColors.terracotta, HubColors.terracottaEnd),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final cardW = w * (w < 500 ? 0.86 : 0.72);
        final children = <Widget>[
          _TrailEnd(icon: Icons.flag_rounded, label: 'Início da trilha', color: HubColors.green, left: true),
          _TrailConnector(width: w, cardWidth: cardW, fromLeft: true, toLeft: true, walked: true, startAtMarker: true),
        ];
        for (var i = 0; i < steps.length; i++) {
          final s = steps[i];
          final left = i.isEven;
          final c = _palette[i % _palette.length];
          final isNext = i == next;
          children.add(Align(
            alignment: left ? Alignment.centerLeft : Alignment.centerRight,
            child: SizedBox(
              width: cardW,
              child: Column(
                crossAxisAlignment: left ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: [
                  if (isNext) const _HerePin(),
                  HubCard(
                    dense: true,
                    minHeight: 120,
                    icon: s.icon,
                    outline: isNext ? HubColors.gold : null,
                    leading: _StopMarker(number: i + 1, done: s.done, color: c.$2),
                    title: s.title,
                    description: s.description,
                    color: c.$1,
                    colorEnd: c.$2,
                    badge: s.done ? 'Feito ✓' : (isNext ? 'Próxima etapa' : 'Ainda não começou'),
                    onTap: s.onTap,
                  ),
                ],
              ),
            ),
          ));
          final last = i == steps.length - 1;
          children.add(_TrailConnector(
            width: w,
            cardWidth: cardW,
            fromLeft: left,
            toLeft: last ? left : !left,
            walked: s.done,
            endAtMarker: last,
          ));
        }
        children.add(_TrailEnd(
          icon: Icons.emoji_events_rounded,
          label: 'Negócio pronto para receber turistas',
          color: next < 0 ? HubColors.goldEnd : RaizTurTheme.textMuted,
          left: (steps.length - 1).isEven,
        ));
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
      },
    );
  }
}

/// Marcador da parada: número, ou ✓ quando a etapa está feita.
class _StopMarker extends StatelessWidget {
  final int number;
  final bool done;
  final Color color;
  const _StopMarker({required this.number, required this.done, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Center(
        child: done
            ? Icon(Icons.check_rounded, color: color, size: 34)
            : Text('$number', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color)),
      ),
    );
  }
}

/// Alfinete "Você está aqui" sobre a próxima etapa.
class _HerePin extends StatelessWidget {
  const _HerePin();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 6, right: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: RaizTurTheme.darkForest, borderRadius: BorderRadius.circular(20)),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.location_on_rounded, color: HubColors.gold, size: 20),
          SizedBox(width: 4),
          Text('Você está aqui', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
        ]),
      ),
    );
  }
}

/// Começo (bandeira) e fim (troféu) da trilha.
class _TrailEnd extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool left;
  const _TrailEnd({required this.icon, required this.label, required this.color, required this.left});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: left ? Alignment.centerLeft : Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 8),
            Flexible(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color))),
          ],
        ),
      ),
    );
  }
}

/// Trecho de trilha em curva entre duas paradas.
class _TrailConnector extends StatelessWidget {
  final double width;
  final double cardWidth;
  final bool fromLeft;
  final bool toLeft;
  final bool walked;
  final bool startAtMarker;
  final bool endAtMarker;
  const _TrailConnector({
    required this.width,
    required this.cardWidth,
    required this.fromLeft,
    required this.toLeft,
    required this.walked,
    this.startAtMarker = false,
    this.endAtMarker = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      width: width,
      child: CustomPaint(
        painter: _TrailPainter(
          // a trilha passa pelo marcador de cada card (lado esquerdo do card)
          fromX: startAtMarker ? 30 : (fromLeft ? 44 : width - cardWidth + 44),
          toX: endAtMarker ? (toLeft ? 30 : width - 30) : (toLeft ? 44 : width - cardWidth + 44),
          color: walked ? HubColors.green : RaizTurTheme.borderMedium,
          dashed: !walked,
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  final double fromX;
  final double toX;
  final Color color;
  final bool dashed;
  _TrailPainter({required this.fromX, required this.toX, required this.color, required this.dashed});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(fromX, 0)
      ..cubicTo(fromX, size.height * 0.6, toX, size.height * 0.4, toX, size.height);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    if (!dashed) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, (d + 10).clamp(0, metric.length)), paint);
        d += 18;
      }
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.fromX != fromX || old.toX != toX || old.color != color || old.dashed != dashed;
}
