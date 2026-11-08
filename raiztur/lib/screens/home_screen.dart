import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../models/journey.dart';
import '../models/property_profile.dart';
import '../navigation/app_flows.dart';
import '../navigation/flow_controller.dart';
import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';

/// Tela inicial: saudação com os números da pousada, três cards de
/// funcionalidade e, se houver algo em andamento, "Continuar de onde parei".
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = FlowController.instance;
    return DecoratedBox(
      // fundo levemente esverdeado, como luz filtrada pela mata
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF7FAF8), Color(0xFFEEF5F0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: AnimatedBuilder(
          animation: Listenable.merge([
            c,
            ProposalNotifier.proposals,
            JourneyStore.diagnosis,
            PropertySelection.index,
            for (final s in c.sessions.values) ...s.stack.map((e) => e.status),
          ]),
          builder: (context, _) {
            final apps = ProposalNotifier.proposals.value.length;
            // altura dos cards: proporcional à tela (mais altos em telas maiores)
            final cardH = ((MediaQuery.sizeOf(context).height - 470) / 3).clamp(
              124.0,
              180.0,
            );
            final diag = JourneyStore.diagnosis.value;
            var i = 0;
            Widget enter(Widget child) => _Entrance(index: i++, child: child);
            return ListView(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + MediaQuery.paddingOf(context).bottom),
              children: [
                enter(const _GreetingBanner()),
                const SizedBox(height: 22),
                enter(
                  const Text(
                    'O que você quer fazer hoje?',
                    style: FlowText.title,
                  ),
                ),
                const SizedBox(height: 16),
                enter(
                  HubCard(
                    icon: Icons.trending_up_rounded,
                    title: 'Crescer meu negócio',
                    description:
                        'Diagnóstico, produto turístico, regras e aulas',
                    color: HubColors.green,
                    colorEnd: HubColors.greenEnd,
                    badge: diag == null ? null : 'Diagnóstico feito',
                    minHeight: cardH,
                    animated: true,
                    animationPhase: 0,
                    onTap: AppFlows.openCrescer,
                  ),
                ),
                enter(
                  HubCard(
                    icon: Icons.account_balance_wallet_rounded,
                    title: 'Crédito',
                    description: 'Simular, pedir e acompanhar',
                    color: HubColors.gold,
                    colorEnd: HubColors.goldEnd,
                    badge: apps == 0
                        ? null
                        : (apps == 1
                              ? '1 pedido enviado'
                              : '$apps pedidos enviados'),
                    minHeight: cardH,
                    animated: true,
                    animationPhase: 0.33,
                    onTap: AppFlows.openCredito,
                  ),
                ),
                enter(
                  HubCard(
                    icon: Icons.cottage_rounded,
                    title: 'Minha pousada',
                    description: 'Quartos, números e atividades',
                    color: HubColors.green,
                    colorEnd: HubColors.greenEnd,
                    minHeight: cardH,
                    animated: true,
                    animationPhase: 0.66,
                    onTap: AppFlows.openPousada,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Entrada suave dos cards: sobem e aparecem um depois do outro.
class _Entrance extends StatelessWidget {
  final int index;
  final Widget child;
  const _Entrance({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + index * 90),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Saudação com foto da propriedade, nome e município.
class _GreetingBanner extends StatelessWidget {
  const _GreetingBanner();

  @override
  Widget build(BuildContext context) {
    final p = PropertySelection.current;
    final fullName =
        (ApiService.currentUser?['name'] as String?) ?? p.producerName;
    final firstName = fullName.split(' ').first;
    final next = _nextStep();
    final hour = DateTime.now().hour;
    final (greeting, greetIcon) = hour < 12
        ? ('Bom dia', Icons.wb_sunny_rounded)
        : hour < 18
        ? ('Boa tarde', Icons.wb_twilight_rounded)
        : ('Boa noite', Icons.nightlight_round);

    return Semantics(
      button: true,
      label: next.title,
      child: GestureDetector(
        onTap: next.onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0B3D1F).withValues(alpha: 0.35),
                blurRadius: 28,
                offset: const Offset(0, 14),
                spreadRadius: -8,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                // foto da propriedade (ou degradê verde, se não carregar)
                Positioned.fill(
                  child: _photo(
                    p.photos.isEmpty ? null : p.photos.first,
                    fallback: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF2E8B57), HubColors.greenEnd],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                ),
                // escurece a foto para o texto ficar legível
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0x55000000),
                          Color(0x22000000),
                          Color(0xE60B3D1F),
                        ],
                        stops: [0, 0.35, 1],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(greetIcon, color: HubColors.gold, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '$greeting, $firstName!',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Colors.white70,
                            size: 17,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              [p.name, p.municipality].where((s) => s.isNotEmpty).join(' • '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // espaço para a foto aparecer
                      const SizedBox(height: 36),
                      // próximo passo do produtor
                      Container(
                        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: HubColors.gold,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: Icon(next.icon, color: HubColors.greenEnd, size: 22),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    next.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    next.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: HubColors.gold,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


/// Próximo passo sugerido no banner, conforme o que o produtor já fez.
({IconData icon, String title, String subtitle, VoidCallback onTap}) _nextStep() {
  if (JourneyStore.diagnosis.value == null) {
    return (
      icon: Icons.search_rounded,
      title: 'Comece pelo diagnóstico',
      subtitle: 'Descubra o potencial turístico da propriedade',
      onTap: AppFlows.openCrescer,
    );
  }
  if (ProposalNotifier.proposals.value.isEmpty) {
    return (
      icon: Icons.account_balance_outlined,
      title: 'Simule um crédito',
      subtitle: 'Veja as linhas para investir no turismo',
      onTap: AppFlows.openCredito,
    );
  }
  return (
    icon: Icons.timeline_rounded,
    title: 'Acompanhe seu pedido',
    subtitle: 'Veja em que etapa está o crédito',
    onTap: AppFlows.openTracking,
  );
}

/// Foto da propriedade (link ou arquivo do app); sem foto, o [fallback].
Widget _photo(String? src, {required Widget fallback}) {
  if (src == null || src.isEmpty) return fallback;
  Widget err(BuildContext c, Object e, StackTrace? s) => fallback;
  return src.startsWith('http')
      ? Image.network(src, fit: BoxFit.cover, errorBuilder: err)
      : Image.asset(src, fit: BoxFit.cover, errorBuilder: err);
}
/// "Continuar de onde parei" para uma funcionalidade em andamento.
class _ContinueCard extends StatelessWidget {
  final FlowSession session;
  const _ContinueCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final top = session.stack.last;
    final where = [
      if (session.stack.length > 1) top.title,
      if (top.status.value != null) top.status.value!,
    ].join(' • ');
    return ChoiceCard(
      icon: Icons.play_circle_fill_rounded,
      title: 'Continuar: ${session.title}',
      description: where.isEmpty ? 'Voltar para onde você parou' : where,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: session.color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.play_arrow_rounded,
          color: session.color.computeLuminance() > 0.4
              ? RaizTurTheme.darkForest
              : Colors.white,
          size: 30,
        ),
      ),
      onTap: () => FlowController.instance.openSession(
        id: session.id,
        title: session.title,
        icon: session.icon,
        color: session.color,
        root: () => session.stack.first,
      ),
    );
  }
}
