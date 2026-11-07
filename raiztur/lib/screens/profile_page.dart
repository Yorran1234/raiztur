import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../models/property_profile.dart';
import '../navigation/app_flows.dart';
import '../navigation/flow_controller.dart';
import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/auth_modal.dart';
import '../widgets/flow_ui.dart';
import 'login_screen.dart';

/// Perfil: saudação, dados do produtor e da propriedade, números da pousada
/// e, no fim, conta, pedidos, privacidade e sobre.
/// Abre dentro do fluxo (com as barras superior e inferior), por cima do que
/// está em andamento, sem apagar nada. Veja [AppFlows.openPerfil].
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

enum _View { menu, switchProperty, privacy, about }

class _ProfilePageState extends State<ProfilePage> {
  _View _view = _View.menu;
  bool _forward = true;

  void _go(_View v, {bool forward = true}) => setState(() {
        _forward = forward;
        _view = v;
      });

  @override
  Widget build(BuildContext context) {
    // voltar do sistema / gesto: primeiro as telas internas do perfil
    FlowNav.onBack(context, () {
      if (_view == _View.menu) return false;
      _go(_View.menu, forward: false);
      return true;
    });
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(bottom: false, child: FlowSwitcher(stepKey: _view, forward: _forward, child: _build())),
    );
  }

  Widget _build() {
    switch (_view) {
      case _View.menu:
        return _buildProfile();
      case _View.switchProperty:
        return FlowStepView(
          activity: 'MEU PERFIL',
          title: 'Qual propriedade você quer ver?',
          onBack: () => _go(_View.menu, forward: false),
          children: List.generate(initialMockProperties.length, (i) {
            final x = initialMockProperties[i];
            return ChoiceCard(
              icon: Icons.cottage_outlined,
              title: x.name,
              description: '${x.municipality} • ${x.areaHectares} ha',
              state: i == PropertySelection.index.value ? ChoiceState.selected : ChoiceState.normal,
              onTap: () {
                PropertySelection.index.value = i;
                _go(_View.menu, forward: false);
              },
            );
          }),
        );
      case _View.privacy:
        return FlowStepView(
          activity: 'MEU PERFIL',
          title: 'Privacidade e dados',
          onBack: () => _go(_View.menu, forward: false),
          children: const [
            PlainCard(
              child: Text(
                'Os dados da propriedade, as fotos e os vídeos que você envia são usados para montar o seu produto turístico e o dossiê de crédito, com o seu consentimento (LGPD). '
                'As fotos e vídeos ficam guardados no servidor do RaizTur e são analisados pela IA do Google Gemini. '
                'O pedido de crédito só é enviado quando você confirma na tela de revisão.',
                style: FlowText.body,
              ),
            ),
          ],
        );
      case _View.about:
        return FlowStepView(
          activity: 'MEU PERFIL',
          title: 'Sobre o RaizTur',
          onBack: () => _go(_View.menu, forward: false),
          children: [
            PlainCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RaizTurTheme.buildLogo(size: 56),
                  const SizedBox(height: 12),
                  const Text('Crédito e turismo rural para o pequeno produtor do Cerrado.', style: FlowText.body),
                  const SizedBox(height: 8),
                  const Text('As orientações sobre crédito, documentos e regulamentação são uma ajuda inicial e devem ser confirmadas com o banco e os órgãos responsáveis.',
                      style: FlowText.cardText),
                ],
              ),
            ),
          ],
        );
    }
  }

  Widget _buildProfile() {
    final p = PropertySelection.current;
    final user = ApiService.currentUser;
    final fullName = (user?['name'] as String?) ?? p.producerName;
    final firstName = fullName.split(' ').first;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Bom dia' : (hour < 18 ? 'Boa tarde' : 'Boa noite');
    final apps = ProposalNotifier.proposals.value.length;
    final revenue = p.projectedDailyRate * 30 * (p.occupancyRate / 100);

    return FlowStepView(
      activity: 'MEU PERFIL',
      title: '$greeting, $firstName',
      subtitle: 'Produtor(a): $fullName • ${p.municipality}',
      onBack: () => FlowNav.close(context),
      backLabel: 'Fechar',
      children: [
        // Propriedade escolhida (toque para trocar, quando houver mais de uma)
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: initialMockProperties.length > 1 ? () => _go(_View.switchProperty) : null,
            icon: const Icon(Icons.home_outlined, size: 20),
            label: Text(initialMockProperties.length > 1 ? '${p.name}  ▾' : p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(
              foregroundColor: RaizTurTheme.darkForest,
              disabledForegroundColor: RaizTurTheme.darkForest,
              side: const BorderSide(color: RaizTurTheme.borderMedium),
              minimumSize: const Size(48, 46),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _PropertyHero(property: p),
        const SizedBox(height: 16),
        _Metric(
          icon: Icons.payments_outlined,
          label: 'Faturamento estimado',
          value: '${formatReais(revenue)} por mês',
          hint: '+${formatReais(p.projectedDailyRate - p.currentDailyRate)} por diária com melhorias',
        ),
        _Metric(
          icon: Icons.bar_chart_rounded,
          label: 'Ocupação estimada',
          value: '${p.occupancyRate.toStringAsFixed(0)}%',
          hint: '+65% de turistas na região',
        ),
        _Metric(
          icon: Icons.bed_outlined,
          label: 'Acomodações ativas',
          value: '${p.currentRooms} quartos',
          hint: '${p.areaHectares} hectares cadastrados',
        ),
        _Metric(
          icon: Icons.star_border_rounded,
          label: 'Diária média projetada',
          value: formatReais(p.projectedDailyRate),
          hint: 'Hoje: ${formatReais(p.currentDailyRate)}',
        ),
        const SizedBox(height: 10),
        const Text('Conta e ajuda', style: FlowText.cardTitle),
        const SizedBox(height: 10),
        ChoiceCard(
          icon: Icons.account_circle_outlined,
          title: user == null ? 'Entrar na minha conta' : 'Minha conta',
          description: user == null ? 'Entrar ou criar conta' : 'Conectado como ${user['email'] ?? fullName}',
          onTap: () => AuthModal.show(context, onAuthSuccess: () => setState(() {})),
        ),
        ChoiceCard(
          icon: Icons.timeline_rounded,
          title: 'Meus pedidos de crédito',
          description: apps == 0 ? 'Nenhum pedido enviado' : (apps == 1 ? '1 pedido enviado' : '$apps pedidos enviados'),
          onTap: AppFlows.openTracking,
        ),
        ChoiceCard(icon: Icons.privacy_tip_outlined, title: 'Privacidade e dados', description: 'Como usamos suas informações', onTap: () => _go(_View.privacy)),
        ChoiceCard(icon: Icons.info_outline_rounded, title: 'Sobre o RaizTur', onTap: () => _go(_View.about)),
        ChoiceCard(
          icon: Icons.logout_rounded,
          title: 'Sair da conta',
          description: 'Voltar para a tela de entrada',
          onTap: () {
            FlowController.instance.clearAll();
            AppSession.logout();
          },
        ),
      ],
    );
  }
}

/// Foto da propriedade com selo, nome, região e cadastros.
class _PropertyHero extends StatelessWidget {
  final PropertyProfile property;
  const _PropertyHero({required this.property});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ConstrainedBox(
        // cresce com o texto em telas estreitas ou letras grandes
        constraints: const BoxConstraints(minHeight: 220),
        child: Stack(
          children: [
            Positioned.fill(child: Image.network(
              'https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=900&q=80',
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(color: HubColors.greenEnd),
            )),
            // escurece a foto para o texto ficar legível
            const Positioned.fill(child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0x66000000), Color(0x33000000), Color(0xCC0B3D1F)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            )),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: HubColors.gold, width: 1.5),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.verified_rounded, size: 17, color: HubColors.gold),
                      SizedBox(width: 6),
                      Flexible(child: Text('Propriedade verificada', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: HubColors.gold))),
                    ]),
                  ),
                  const SizedBox(height: 70),
                  Text(property.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text('${property.municipality} • ${property.region}', style: const TextStyle(fontSize: 14.5, color: Colors.white)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: const ['CAF', 'CAR', 'Cadastur']
                        .map((t) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(10)),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                                const SizedBox(width: 4),
                                const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                              ]),
                            ))
                        .toList(),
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

/// Número da pousada: ícone, rótulo, valor grande e dica em verde.
class _Metric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String hint;
  const _Metric({required this.icon, required this.label, required this.value, required this.hint});

  @override
  Widget build(BuildContext context) {
    return PlainCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: RaizTurTheme.mintLight, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, size: 30, color: RaizTurTheme.forestGreen),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 14.5, color: RaizTurTheme.textMuted)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: RaizTurTheme.darkForest)),
                const SizedBox(height: 2),
                Text(hint, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: RaizTurTheme.forestGreen)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
