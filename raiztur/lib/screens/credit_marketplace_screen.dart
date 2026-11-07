import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../models/credit_offer.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/auth_modal.dart';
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

enum _View { home, list, search, detail }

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
    return PopScope(
      canPop: _view == _View.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(child: FlowSwitcher(stepKey: '$_view${_filter?.key}${_offer?.id}', forward: _forward, child: _build())),
      ),
    );
  }

  void _back() {
    switch (_view) {
      case _View.home:
        break;
      case _View.list:
      case _View.search:
        _go(_View.home, forward: false);
      case _View.detail:
        _go(_filter != null ? _View.list : _View.search, forward: false);
    }
  }

  Widget _build() {
    switch (_view) {
      case _View.home:
        return _buildHome();
      case _View.list:
        return _buildList();
      case _View.search:
        return _buildSearch();
      case _View.detail:
        return _buildDetail();
    }
  }

  Widget _buildHome() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        AppHomeHeader(onAccount: () => AuthModal.show(context)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Crédito para o seu turismo', style: FlowText.title),
              const SizedBox(height: 6),
              const Text('O que você quer fazer?', style: FlowText.subtitle),
              const SizedBox(height: 18),
              ValueListenableBuilder<List<CreditApplication>>(
                valueListenable: ProposalNotifier.proposals,
                builder: (context, apps, _) => apps.isEmpty
                    ? const SizedBox.shrink()
                    : ChoiceCard(
                        icon: Icons.timeline_rounded,
                        title: 'Acompanhar meus pedidos',
                        description: 'Veja em que etapa está o seu crédito',
                        badge: apps.length == 1 ? '1 pedido' : '${apps.length} pedidos',
                        onTap: () => CreditTrackingPage.open(context),
                      ),
              ),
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
              ValueListenableBuilder<List<CreditApplication>>(
                valueListenable: ProposalNotifier.proposals,
                builder: (context, apps, _) => apps.isNotEmpty
                    ? const SizedBox.shrink()
                    : ChoiceCard(
                        icon: Icons.timeline_rounded,
                        title: 'Acompanhar meus pedidos',
                        description: 'Você ainda não enviou nenhum pedido',
                        onTap: () => CreditTrackingPage.open(context),
                      ),
              ),
            ],
          ),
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
      answers: [FlowAnswer('Você escolheu', f.title, onEdit: () => _go(_View.home, forward: false))],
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
          : offers.map(_offerCard).toList(),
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

  Widget _offerCard(CreditOffer o) {
    return ChoiceCard(
      icon: Icons.account_balance_rounded,
      leading: BankLogo(bankName: o.bankName, size: 52),
      title: o.lineName,
      description: '${o.bankName}\nAté ${o.maxAmount} • ${o.interestRate}',
      badge: o.isPreApproved ? 'Pré-aprovado' : null,
      onTap: () {
        setState(() => _offer = o);
        _go(_View.detail);
      },
    );
  }

  Widget _buildDetail() {
    final o = _offer!;
    return FlowStepView(
      activity: 'CRÉDITO',
      step: _filter != null ? 2 : null,
      totalSteps: _filter != null ? 2 : null,
      title: 'Esta linha serve para você?',
      answers: [
        if (_filter != null) FlowAnswer('Você escolheu', _filter!.title, onEdit: () => _go(_View.home, forward: false)),
        FlowAnswer('Linha', o.lineName, onEdit: _back),
      ],
      onBack: _back,
      primaryLabel: 'Simular as parcelas',
      onPrimary: () => CreditRequestPage.open(context, o),
      children: [
        PlainCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OfferHeader(offer: o),
              const SizedBox(height: 12),
              Text(o.description, style: FlowText.body),
              const Divider(height: 24),
              InfoRow(icon: Icons.payments_outlined, label: 'Empresta até', value: o.maxAmount),
              InfoRow(icon: Icons.percent_rounded, label: 'Juros', value: o.interestRate),
              InfoRow(icon: Icons.hourglass_bottom_rounded, label: 'Tempo para começar a pagar', value: o.gracePeriod),
              InfoRow(icon: Icons.calendar_month_outlined, label: 'Prazo para pagar', value: o.maxTerm),
              InfoRow(icon: Icons.verified_outlined, label: 'Aprovação', value: o.approvalChance),
            ],
          ),
        ),
        if (o.highlights.isNotEmpty)
          PlainCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Vantagens', style: FlowText.cardTitle),
                const SizedBox(height: 6),
                ...o.highlights.map((h) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_outline_rounded, color: RaizTurTheme.forestGreen, size: 22),
                          const SizedBox(width: 10),
                          Expanded(child: Text(h, style: FlowText.body)),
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
