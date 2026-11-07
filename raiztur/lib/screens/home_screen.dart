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
        gradient: LinearGradient(colors: [Color(0xFFF7FAF8), Color(0xFFEEF5F0)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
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
            final cardH = ((MediaQuery.sizeOf(context).height - 470) / 3).clamp(124.0, 180.0);
            final diag = JourneyStore.diagnosis.value;
            var i = 0;
            Widget enter(Widget child) => _Entrance(index: i++, child: child);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                enter(const _GreetingBanner()),
                const SizedBox(height: 22),
                enter(const Text('O que você quer fazer hoje?', style: FlowText.title)),
                const SizedBox(height: 16),
                for (final s in c.inProgress) enter(_ContinueCard(session: s)),
                enter(HubCard(
                  icon: Icons.trending_up_rounded,
                  title: 'Crescer meu negócio',
                  description: 'Diagnóstico, produto turístico, regras e aulas',
                  color: HubColors.green,
                  colorEnd: HubColors.greenEnd,
                  badge: diag == null ? null : 'Diagnóstico feito',
                  minHeight: cardH,
                  onTap: AppFlows.openCrescer,
                )),
                enter(HubCard(
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'Crédito',
                  description: 'Simular, pedir e acompanhar',
                  color: HubColors.gold,
                  colorEnd: HubColors.goldEnd,
                  badge: apps == 0 ? null : (apps == 1 ? '1 pedido enviado' : '$apps pedidos enviados'),
                  minHeight: cardH,
                  onTap: AppFlows.openCredito,
                )),
                enter(HubCard(
                  icon: Icons.cottage_rounded,
                  title: 'Minha pousada',
                  description: 'Quartos, números e atividades',
                  color: HubColors.terracotta,
                  colorEnd: HubColors.terracottaEnd,
                  minHeight: cardH,
                  onTap: AppFlows.openPousada,
                )),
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
        child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}

/// Saudação com foto da propriedade e os principais números da pousada.
class _GreetingBanner extends StatelessWidget {
  const _GreetingBanner();

  @override
  Widget build(BuildContext context) {
    final p = PropertySelection.current;
    final fullName = (ApiService.currentUser?['name'] as String?) ?? p.producerName;
    final firstName = fullName.split(' ').first;
    final hour = DateTime.now().hour;
    final (greeting, greetIcon) = hour < 12
        ? ('Bom dia', Icons.wb_sunny_rounded)
        : hour < 18
            ? ('Boa tarde', Icons.wb_twilight_rounded)
            : ('Boa noite', Icons.nightlight_round);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0B3D1F).withValues(alpha: 0.35), blurRadius: 28, offset: const Offset(0, 14), spreadRadius: -8),
          BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // foto do campo (ou degradê verde, se estiver sem internet)
            Positioned.fill(
              child: Image.network(
                'https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=900&q=80',
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFF2E8B57), HubColors.greenEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                ),
              ),
            ),
            // escurece a foto para o texto ficar legível
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x55000000), Color(0x22000000), Color(0xE60B3D1F)],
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
                        child: Text('$greeting, $firstName!',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 8)],
                            )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: Colors.white70, size: 17),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text('${p.name} • ${p.municipality}',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),
                  Row(
                    children: [
                      Expanded(child: _Stat(icon: Icons.bar_chart_rounded, value: '${p.occupancyRate.toStringAsFixed(0)}%', label: 'Ocupação')),
                      const SizedBox(width: 8),
                      Expanded(child: _Stat(icon: Icons.payments_outlined, value: formatReais(p.currentDailyRate), label: 'Diária')),
                      const SizedBox(width: 8),
                      Expanded(child: _Stat(icon: Icons.bed_outlined, value: '${p.currentRooms}', label: 'Quartos')),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Número em vidro fosco sobre a foto.
class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _Stat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: HubColors.gold, size: 18),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white)),
          ),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.85))),
        ],
      ),
    );
  }
}


/// "Continuar de onde parei" para uma funcionalidade em andamento.
class _ContinueCard extends StatelessWidget {
  final FlowSession session;
  const _ContinueCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final top = session.stack.last;
    final where = [if (session.stack.length > 1) top.title, if (top.status.value != null) top.status.value!].join(' • ');
    return ChoiceCard(
      icon: Icons.play_circle_fill_rounded,
      title: 'Continuar: ${session.title}',
      description: where.isEmpty ? 'Voltar para onde você parou' : where,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(color: session.color, borderRadius: BorderRadius.circular(12)),
        child: Icon(Icons.play_arrow_rounded, color: session.color.computeLuminance() > 0.4 ? RaizTurTheme.darkForest : Colors.white, size: 30),
      ),
      onTap: () => FlowController.instance.openSession(id: session.id, title: session.title, icon: session.icon, color: session.color, root: () => session.stack.first),
    );
  }
}
