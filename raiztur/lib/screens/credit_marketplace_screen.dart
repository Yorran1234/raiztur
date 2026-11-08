import 'package:flutter/material.dart';

import '../models/credit_offer.dart';
import '../navigation/flow_controller.dart';
import '../widgets/bank_logo.dart';
import '../widgets/flow_ui.dart';
import 'credit_request_page.dart';

/// Aba Crédito: lista das linhas (bancos) → ver a linha → simular/pedir.
class CreditMarketplaceScreen extends StatefulWidget {
  const CreditMarketplaceScreen({super.key});

  @override
  State<CreditMarketplaceScreen> createState() => _CreditMarketplaceScreenState();
}

enum _View { list, detail }

class _CreditMarketplaceScreenState extends State<CreditMarketplaceScreen> {
  // abre direto na lista com todas as linhas
  _View _view = _View.list;
  bool _forward = true;
  CreditOffer? _offer;

  void _go(_View v, {bool forward = true}) => setState(() {
        _forward = forward;
        _view = v;
      });

  @override
  Widget build(BuildContext context) {
    // voltar do sistema / gesto: primeiro os passos desta tela
    FlowNav.onBack(context, () {
      if (_view == _View.list) return false;
      _back();
      return true;
    });
    FlowNav.reportStatus(context, switch (_view) {
      _View.detail => _offer?.lineName,
      _View.list => 'Escolhendo uma linha',
    });
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(bottom: false, child: FlowSwitcher(stepKey: '$_view${_offer?.id}', forward: _forward, child: _build())),
    );
  }

  void _back() {
    switch (_view) {
      case _View.list:
        FlowNav.exit(context);
      case _View.detail:
        _go(_View.list, forward: false);
    }
  }

  Widget _build() {
    switch (_view) {
      case _View.list:
        return _buildList();
      case _View.detail:
        return _buildDetail();
    }
  }

  Widget _buildList() {
    return FlowStepView(
      activity: 'CRÉDITO',
      step: 1,
      totalSteps: 2,
      title: 'Escolha uma linha de crédito',
      subtitle: 'Toque na linha para ver os detalhes.',
      onBack: _back,
      children: mockCreditOffers.map(_offerCard).toList(),
    );
  }

  /// Cores do card da linha = cores do banco (as mesmas na lista e na tela
  /// da linha): tom principal da marca → tom mais escuro.
  static (Color, Color) _colorsOf(CreditOffer o) {
    final bank = o.bankName.toLowerCase();
    // Banco do Brasil é reconhecido pelo amarelo da marca
    if (bank.contains('banco do brasil')) return (const Color(0xFFFCD535), const Color(0xFFE5B400));
    return (o.cardGradientEnd, o.cardGradientStart);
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
      step: 2,
      totalSteps: 2,
      title: 'Esta linha serve para você?',
      answers: [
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
