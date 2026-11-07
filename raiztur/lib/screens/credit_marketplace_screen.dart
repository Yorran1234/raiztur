import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../models/credit_offer.dart';
import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/bank_logo.dart';
import '../widgets/flow_ui.dart';
import 'credit_request_page.dart';
import 'credit_tracking_page.dart';

/// Aba Crédito: o que você quer fazer? → escolher linha → ver a linha → simular/pedir.
class CreditMarketplaceScreen extends StatefulWidget {
  const CreditMarketplaceScreen({super.key});

  @override
  State<CreditMarketplaceScreen> createState() => _CreditMarketplaceScreenState();
}

enum _View { home, lines, list, search, detail }

class _Filter {
  final String key;
  final String title;
  final String description;
  final IconData icon;
  const _Filter(this.key, this.title, this.description, this.icon);
}

class _CreditMarketplaceScreenState extends State<CreditMarketplaceScreen> {
  _View _view = _View.home;
  bool _forward = true;
  _Filter? _filter;
  CreditOffer? _offer;
  String _query = '';
  final _searchCtrl = TextEditingController();

  static const _filters = [
    _Filter('all', 'Ver todas as linhas', 'Compare os bancos e escolha a melhor', Icons.credit_card_rounded),
    _Filter('pre_approved', 'Pré-aprovadas para você', 'Mais chance de o banco aprovar', Icons.bolt_rounded),
    _Filter('Ecoturismo', 'Crédito para ecoturismo', 'Para turismo na natureza, com taxa reduzida', Icons.eco_rounded),
    _Filter('FUNGETUR', 'FUNGETUR', 'Dinheiro do governo para o turismo', Icons.account_balance_rounded),
  ];

  // Mesmas regras de filtro da tela anterior
  List<CreditOffer> _offersFor(_Filter f) => mockCreditOffers.where((o) {
        switch (f.key) {
          case 'pre_approved':
            return o.isPreApproved;
          case 'Ecoturismo':
            return o.category == 'Ecoturismo';
          case 'FUNGETUR':
            return o.category == 'FUNGETUR' || o.bankName.contains('BRDE') || o.lineName.toLowerCase().contains('fungetur');
          default:
            return true;
        }
      }).toList();

  List<CreditOffer> get _searchResults {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return mockCreditOffers
        .where((o) => o.bankName.toLowerCase().contains(q) || o.lineName.toLowerCase().contains(q) || o.description.toLowerCase().contains(q))
        .toList();
  }

  void _go(_View v, {bool forward = true}) => setState(() {
        _forward = forward;
        _view = v;
      });

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // voltar do sistema / gesto: primeiro os passos desta tela
    FlowNav.onBack(context, () {
      if (_view == _View.home) return false;
      _back();
      return true;
    });
    FlowNav.reportStatus(context, switch (_view) {
      _View.home || _View.lines => null,
      _View.detail => _offer?.lineName,
      _ => 'Escolhendo uma linha',
    });
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(bottom: false, child: FlowSwitcher(stepKey: '$_view${_filter?.key}${_offer?.id}', forward: _forward, child: _build())),
    );
  }

  void _back() {
    switch (_view) {
      case _View.home:
        break;
      case _View.list:
        _go(_View.home, forward: false);
      case _View.lines:
        _go(_View.list, forward: false);
      case _View.search:
        _go(_View.lines, forward: false);
      case _View.detail:
        _go(_filter != null ? _View.list : _View.search, forward: false);
    }
  }

  Widget _build() {
    switch (_view) {
      case _View.home:
        return _buildHome();
      case _View.lines:
        return _buildLines();
      case _View.list:
        return _buildList();
      case _View.search:
        return _buildSearch();
      case _View.detail:
        return _buildDetail();
    }
  }

  Widget _buildHome() {
    return FlowStepView(
      activity: 'CRÉDITO',
      title: 'Crédito para o seu turismo',
      subtitle: 'O que você quer fazer?',
      onBack: () => FlowNav.exit(context),
      backLabel: 'Início',
      children: [
        HubCard(
          icon: Icons.credit_card_rounded,
          title: 'Linhas de crédito',
          description: 'Compare os bancos e simule as parcelas',
          color: HubColors.gold,
          colorEnd: HubColors.goldEnd,
          badge: '${mockCreditOffers.length} linhas',
          onTap: () {
            // vai direto para os cartões das linhas
            setState(() => _filter = _filters.first);
            _go(_View.list);
          },
        ),
        ValueListenableBuilder<List<CreditApplication>>(
          valueListenable: ProposalNotifier.proposals,
          builder: (context, apps, _) => HubCard(
            icon: Icons.timeline_rounded,
            title: 'Acompanhar meus pedidos',
            description: apps.isEmpty ? 'Você ainda não enviou nenhum pedido' : 'Veja em que etapa está o seu crédito',
            color: HubColors.green,
            colorEnd: HubColors.greenEnd,
            badge: apps.isEmpty ? null : (apps.length == 1 ? '1 pedido' : '${apps.length} pedidos'),
            onTap: () => CreditTrackingPage.open(context),
          ),
        ),
      ],
    );
  }

  /// Filtros (opcional, a partir da lista de linhas)
  Widget _buildLines() {
    return FlowStepView(
      activity: 'CRÉDITO',
      title: 'Que tipo de linha você procura?',
      onBack: _back,
      children: [
        ..._filters.map((f) {
          final n = _offersFor(f).length;
          return ChoiceCard(
            icon: f.icon,
            title: f.title,
            description: f.description,
            badge: n == 1 ? '1 linha' : '$n linhas',
            onTap: () {
              setState(() => _filter = f);
              _go(_View.list);
            },
          );
        }),
        ChoiceCard(
          icon: Icons.search_rounded,
          title: 'Procurar um banco',
          description: 'Digite o nome do banco ou da linha',
          onTap: () {
            setState(() => _filter = null);
            _go(_View.search);
          },
        ),
      ],
    );
  }

  Widget _buildList() {
    final f = _filter!;
    final offers = _offersFor(f);
    return FlowStepView(
      activity: 'CRÉDITO',
      step: 1,
      totalSteps: 2,
      title: 'Escolha uma linha de crédito',
      subtitle: 'Toque na linha para ver os detalhes.',
      answers: [if (f.key != 'all') FlowAnswer('Filtro', f.title, onEdit: () => _go(_View.lines, forward: false))],
      onBack: _back,
      children: offers.isEmpty
          ? [
              StatusView(
                inline: true,
                icon: Icons.search_off_rounded,
                color: RaizTurTheme.textMuted,
                title: 'Nenhuma linha aqui ainda',
                message: 'Não encontramos linhas para "${f.title}". Veja as outras opções.',
                actions: [PrimaryButton(label: 'Ver todas as linhas', onPressed: () => setState(() => _filter = _filters.first))],
              ),
            ]
          : [
              ...offers.map(_offerCard),
              const SizedBox(height: 4),
              ChoiceCard(
                icon: Icons.filter_list_rounded,
                title: f.key == 'all' ? 'Filtrar ou procurar' : 'Ver outro filtro',
                description: 'Pré-aprovadas, ecoturismo, FUNGETUR ou pelo nome do banco',
                onTap: () => _go(_View.lines),
              ),
            ],
    );
  }

  Widget _buildSearch() {
    final results = _searchResults;
    return FlowStepView(
      activity: 'CRÉDITO',
      title: 'Procurar banco ou linha',
      onBack: _back,
      children: [
        TextField(
          controller: _searchCtrl,
          autofocus: true,
          onChanged: (v) => setState(() => _query = v),
          style: const TextStyle(fontSize: 17),
          decoration: InputDecoration(
            hintText: 'Ex.: Sicredi, Caixa, reforma',
            prefixIcon: const Icon(Icons.search_rounded, size: 26),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                  ),
            filled: true,
            fillColor: const Color(0xFFF6F9F7),
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
          ),
        ),
        const SizedBox(height: 16),
        if (_query.trim().isEmpty)
          const HelpTip('Digite pelo menos uma letra para ver os resultados.', icon: Icons.keyboard_outlined)
        else if (results.isEmpty)
          const HelpTip('Nenhum banco ou linha com esse nome. Confira a escrita ou volte e veja todas as linhas.', icon: Icons.search_off_rounded)
        else
          ...results.map(_offerCard),
      ],
    );
  }

  /// Cartão da linha no mesmo padrão dos cards da tela inicial
  /// Cores da linha (as mesmas na lista e na tela da linha)
  static (Color, Color) _colorsOf(CreditOffer o) {
    const palette = [
      (HubColors.green, HubColors.greenEnd),
      (HubColors.gold, HubColors.goldEnd),
      (HubColors.terracotta, HubColors.terracottaEnd),
    ];
    return palette[mockCreditOffers.indexOf(o).clamp(0, 999) % palette.length];
  }

  static Widget _logoPlate(CreditOffer o) => Container(
        width: 72,
        height: 72,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: BankLogo(bankName: o.bankName, size: 60),
      );

  Widget _offerCard(CreditOffer o) {
    final c = _colorsOf(o);
    return HubCard(
      icon: Icons.account_balance_rounded,
      leading: _logoPlate(o),
      minHeight: 150,
      title: o.lineName,
      description: '${o.bankName}\nAté ${o.maxAmount} • ${o.interestRate}',
      color: c.$1,
      colorEnd: c.$2,
      badge: o.isPreApproved ? 'Pré-aprovado' : null,
      onTap: () {
        setState(() => _offer = o);
        _go(_View.detail);
      },
    );
  }

  Widget _buildDetail() {
    final o = _offer!;
    final (color, colorEnd) = _colorsOf(o);
    final fg = HubPanel.foregroundOf(color);
    return FlowStepView(
      activity: 'CRÉDITO',
      step: _filter != null ? 2 : null,
      totalSteps: _filter != null ? 2 : null,
      title: 'Esta linha serve para você?',
      answers: [
        if (_filter != null && _filter!.key != 'all') FlowAnswer('Filtro', _filter!.title, onEdit: () => _go(_View.lines, forward: false)),
        FlowAnswer('Linha', o.lineName, onEdit: _back),
      ],
      onBack: _back,
      primaryLabel: 'Simular as parcelas',
      onPrimary: () => CreditRequestPage.open(context, o),
      children: [
        // Mesmo padrão dos cards da tela inicial (degradê da cor da linha)
        HubPanel(
          color: color,
          colorEnd: colorEnd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _logoPlate(o),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.lineName, style: TextStyle(fontSize: 23, height: 1.15, fontWeight: FontWeight.w900, color: fg)),
                        const SizedBox(height: 4),
                        Text(o.bankName, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: fg)),
                        if (o.isPreApproved) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: fg, borderRadius: BorderRadius.circular(12)),
                            child: Text('Pré-aprovado', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: colorEnd)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(o.description, style: TextStyle(fontSize: 15.5, height: 1.4, fontWeight: FontWeight.w600, color: fg)),
            ],
          ),
        ),
        HubPanel(
          color: color,
          colorEnd: colorEnd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Como funciona', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: fg)),
              const SizedBox(height: 4),
              InfoRow(icon: Icons.payments_outlined, label: 'Empresta até', value: o.maxAmount, foreground: fg),
              InfoRow(icon: Icons.percent_rounded, label: 'Juros', value: o.interestRate, foreground: fg),
              InfoRow(icon: Icons.hourglass_bottom_rounded, label: 'Tempo para começar a pagar', value: o.gracePeriod, foreground: fg),
              InfoRow(icon: Icons.calendar_month_outlined, label: 'Prazo para pagar', value: o.maxTerm, foreground: fg),
              InfoRow(icon: Icons.verified_outlined, label: 'Aprovação', value: o.approvalChance, foreground: fg),
            ],
          ),
        ),
        if (o.highlights.isNotEmpty)
          HubPanel(
            color: color,
            colorEnd: colorEnd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Vantagens', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: fg)),
                const SizedBox(height: 6),
                ...o.highlights.map((h) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle_rounded, color: fg, size: 22),
                          const SizedBox(width: 10),
                          Expanded(child: Text(h, style: TextStyle(fontSize: 15.5, height: 1.4, fontWeight: FontWeight.w600, color: fg))),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        const HelpTip('Simular não tem compromisso. Você só envia o pedido se quiser, no final.'),
      ],
    );
  }
}
