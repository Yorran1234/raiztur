import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../models/property_profile.dart';
import '../navigation/app_flows.dart';
import '../navigation/flow_controller.dart';
import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';
import 'login_screen.dart';

/// Perfil: saudação, dados do produtor e da propriedade, números da pousada
/// e, no fim, pedidos de crédito e sair.
/// Abre dentro do fluxo (com as barras superior e inferior), por cima do que
/// está em andamento, sem apagar nada. Veja [AppFlows.openPerfil].
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

enum _View { menu, switchProperty }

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
              description: x.municipality.isEmpty ? 'Sem endereço cadastrado' : x.municipality,
              state: i == PropertySelection.index.value ? ChoiceState.selected : ChoiceState.normal,
              onTap: () {
                PropertySelection.index.value = i;
                _go(_View.menu, forward: false);
              },
            );
          }),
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
    final revenue = p.currentDailyRate * p.currentRooms * 30 * (p.occupancyRate / 100);
    final hasNumbers = p.currentRooms > 0 && p.currentDailyRate > 0;

    return FlowStepView(
      activity: 'MEU PERFIL',
      title: '$greeting, $firstName',
      subtitle: ['Produtor(a): $fullName', p.municipality].where((s) => s.isNotEmpty).join(' • '),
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
        // Números da pousada: só aparecem quando há dados cadastrados
        if (!hasNumbers)
          ChoiceCard(
            icon: Icons.bar_chart_rounded,
            title: 'Cadastre os dados da pousada',
            description: 'Quartos, diária e ocupação aparecem aqui',
            onTap: AppFlows.openPousada,
          )
        else ...[
          _Metric(
            icon: Icons.payments_outlined,
            label: 'Faturamento estimado',
            value: '${formatReais(revenue)} por mês',
            hint: 'Diária média × ocupação',
          ),
          _Metric(
            icon: Icons.bar_chart_rounded,
            label: 'Ocupação estimada',
            value: '${p.occupancyRate.toStringAsFixed(0)}%',
            hint: 'Dos dias do mês',
          ),
          _Metric(
            icon: Icons.bed_outlined,
            label: 'Acomodações ativas',
            value: '${p.currentRooms} quartos',
            hint: p.areaHectares > 0 ? '${p.areaHectares} hectares cadastrados' : 'Área ainda não informada',
          ),
          _Metric(
            icon: Icons.star_border_rounded,
            label: 'Diária média',
            value: formatReais(p.currentDailyRate),
            hint: p.projectedDailyRate > p.currentDailyRate ? 'Com melhorias: ${formatReais(p.projectedDailyRate)}' : 'Preço por noite hoje',
          ),
        ],
        const SizedBox(height: 10),
        ChoiceCard(
          icon: Icons.timeline_rounded,
          title: 'Meus pedidos de crédito',
          description: apps == 0 ? 'Nenhum pedido enviado' : (apps == 1 ? '1 pedido enviado' : '$apps pedidos enviados'),
          onTap: AppFlows.openTracking,
        ),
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

/// Foto da propriedade com nome e local.
class _PropertyHero extends StatelessWidget {
  final PropertyProfile property;
  const _PropertyHero({required this.property});

  @override
  Widget build(BuildContext context) {
    final place = [property.municipality, property.region].where((s) => s.isNotEmpty).join(" • ");
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ConstrainedBox(
        // cresce com o texto em telas estreitas ou letras grandes
        constraints: const BoxConstraints(minHeight: 220),
        child: Stack(
          children: [
            Positioned.fill(child: _heroPhoto(property)),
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
                  const SizedBox(height: 96),
                  Text(property.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                  if (place.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(place, style: const TextStyle(fontSize: 14.5, color: Colors.white)),
                  ],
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

/// Foto da propriedade (link ou arquivo do app); sem foto, degradê verde.
Widget _heroPhoto(PropertyProfile p) {
  const fallback = DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFF2E8B57), HubColors.greenEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
    ),
    child: Center(child: Icon(Icons.cottage_rounded, size: 72, color: Color(0x33FFFFFF))),
  );
  if (p.photos.isEmpty) return fallback;
  final src = p.photos.first;
  Widget err(BuildContext c, Object e, StackTrace? s) => fallback;
  return src.startsWith('http') ? Image.network(src, fit: BoxFit.cover, errorBuilder: err) : Image.asset(src, fit: BoxFit.cover, errorBuilder: err);
}
