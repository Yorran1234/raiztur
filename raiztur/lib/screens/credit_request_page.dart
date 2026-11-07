import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../models/credit_offer.dart';
import '../models/property_profile.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/bank_logo.dart';
import '../widgets/flow_ui.dart';
import 'credit_tracking_page.dart';

/// Simulação e pedido de crédito, passo a passo:
/// valor → parcelas → carência → resultado → revisão (dossiê) → enviado.
///
/// Os cálculos são os mesmos do simulador anterior.
class CreditRequestPage extends StatefulWidget {
  final CreditOffer offer;

  /// Valor sugerido (ex.: investimento calculado pelo Produto IA)
  final double? initialAmount;

  const CreditRequestPage({super.key, required this.offer, this.initialAmount});

  static Future<void> open(BuildContext context, CreditOffer offer, {double? initialAmount}) {
    return Navigator.of(context).push(MaterialPageRoute(builder: (_) => CreditRequestPage(offer: offer, initialAmount: initialAmount)));
  }

  @override
  State<CreditRequestPage> createState() => _CreditRequestPageState();
}

enum _Step { amount, customAmount, installments, grace, result, review, sending, done }

class _CreditRequestPageState extends State<CreditRequestPage> {
  static const _minAmount = 5000.0;

  /// Limite desta linha (ex.: "R$ 80.000,00"), nunca acima de R$ 300 mil
  late final double _maxAmount = () {
    final digits = offer.maxAmount.split(',').first.replaceAll(RegExp(r'[^0-9]'), '');
    return (double.tryParse(digits) ?? 300000).clamp(_minAmount, 300000.0).toDouble();
  }();

  _Step _step = _Step.amount;
  bool _forward = true;

  double? _amount;
  int? _installments;
  bool? _grace;
  bool _confirmed = false;
  String? _protocol;

  late double _customAmount = _round5k(widget.initialAmount ?? 50000).clamp(_minAmount, _maxAmount).toDouble();

  CreditOffer get offer => widget.offer;
  final PropertyProfile _property = initialMockProperties.first;

  static double _round5k(double v) => ((v / 5000).round().clamp(1, 60)) * 5000.0;

  // ---- Mesmas fórmulas do simulador anterior ----
  double get _annualRate {
    final clean = offer.interestRate.replaceAll('%', '').replaceAll(' a.a.', '').replaceAll(',', '.').trim();
    return double.tryParse(clean) ?? 4.0;
  }

  double _monthly(double amount, int n) {
    final monthlyRate = (_annualRate / 100) / 12;
    return (amount / n) + (amount * monthlyRate);
  }

  double get _monthlyPayment => _monthly(_amount!, _installments!);
  double get _totalInterest => (_monthlyPayment * _installments!) - _amount!;
  double get _totalCost => _amount! + _totalInterest;

  void _go(_Step s, {bool forward = true}) => setState(() {
        _forward = forward;
        _step = s;
      });

  void _back() {
    switch (_step) {
      case _Step.amount:
        Navigator.of(context).pop();
      case _Step.customAmount:
        _go(_Step.amount, forward: false);
      case _Step.installments:
        _go(_Step.amount, forward: false);
      case _Step.grace:
        _go(_Step.installments, forward: false);
      case _Step.result:
        _go(_Step.grace, forward: false);
      case _Step.review:
        _go(_Step.result, forward: false);
      case _Step.sending:
      case _Step.done:
        Navigator.of(context).pop();
    }
  }

  Future<void> _send() async {
    _go(_Step.sending);
    await Future.delayed(const Duration(milliseconds: 700));
    ProposalNotifier.addProposal(
      offerId: offer.id,
      bankName: offer.bankName,
      lineName: offer.lineName,
      requestedAmount: _amount!,
      installments: _installments!,
      monthlyPayment: _monthlyPayment,
    );
    if (!mounted) return;
    setState(() => _protocol = ProposalNotifier.proposals.value.first.protocol);
    _go(_Step.done);
  }

  List<FlowAnswer> get _answers => [
        FlowAnswer('Linha', '${offer.lineName} • ${offer.bankName}'),
        if (_amount != null && _step.index > _Step.customAmount.index) FlowAnswer('Valor', formatReais(_amount!), onEdit: () => _go(_Step.amount, forward: false)),
        if (_installments != null && _step.index > _Step.installments.index) FlowAnswer('Parcelas', '$_installments vezes', onEdit: () => _go(_Step.installments, forward: false)),
        if (_grace != null && _step.index > _Step.grace.index) FlowAnswer('Carência', _grace! ? 'Sim' : 'Não', onEdit: () => _go(_Step.grace, forward: false)),
      ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == _Step.amount || _step == _Step.done,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step != _Step.sending) _back();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(child: FlowSwitcher(stepKey: _step, forward: _forward, child: _buildStep())),
      ),
    );
  }

  Widget _buildStep() {
    const activity = 'PEDIR CRÉDITO';
    switch (_step) {
      case _Step.amount:
        final suggested = widget.initialAmount != null ? _round5k(widget.initialAmount!) : null;
        final options = <double>{if (suggested != null) suggested, 10000, 20000, 50000, 100000, 150000}.toList();
        return FlowStepView(
          activity: activity,
          step: 1,
          totalSteps: 5,
          title: 'Quanto dinheiro você precisa?',
          subtitle: 'Toque no valor mais perto do que você precisa. Dá para ajustar depois.',
          answers: [FlowAnswer('Linha', '${offer.lineName} • ${offer.bankName}')],
          onBack: _back,
          children: [
            ...options.map((v) => ChoiceCard(
                  icon: v == suggested ? Icons.auto_awesome_rounded : Icons.payments_outlined,
                  title: formatReais(v),
                  description: v > _maxAmount
                      ? 'Acima do limite desta linha'
                      : (v == suggested ? 'Valor do seu projeto no Produto IA' : null),
                  state: v > _maxAmount ? ChoiceState.disabled : (_amount == v ? ChoiceState.selected : ChoiceState.normal),
                  onTap: () {
                    setState(() => _amount = v);
                    _go(_Step.installments);
                  },
                )),
            ChoiceCard(
              icon: Icons.tune_rounded,
              title: 'Outro valor',
              description: 'Escolher entre R\$ 5 mil e ${formatReais(_maxAmount)}',
              onTap: () => _go(_Step.customAmount),
            ),
            HelpTip('Esta linha empresta até ${offer.maxAmount}.', icon: Icons.info_outline_rounded),
          ],
        );

      case _Step.customAmount:
        return FlowStepView(
          activity: activity,
          step: 1,
          totalSteps: 5,
          title: 'Escolha o valor',
          subtitle: 'Arraste a bolinha ou use os botões de menos e mais.',
          onBack: _back,
          primaryLabel: 'Usar ${formatReais(_customAmount)}',
          onPrimary: () {
            setState(() => _amount = _customAmount);
            _go(_Step.installments);
          },
          children: [
            PlainCard(
              child: Column(
                children: [
                  Text(formatReais(_customAmount), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: RaizTurTheme.forestGreen)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _roundButton(Icons.remove_rounded, 'Diminuir R\$ 5 mil', () => setState(() => _customAmount = (_customAmount - 5000).clamp(_minAmount, _maxAmount))),
                      Expanded(
                        child: Slider(
                          value: _customAmount,
                          min: _minAmount,
                          max: _maxAmount,
                          divisions: ((_maxAmount - _minAmount) / 5000).round().clamp(1, 59),
                          label: formatReais(_customAmount),
                          onChanged: (v) => setState(() => _customAmount = v),
                        ),
                      ),
                      _roundButton(Icons.add_rounded, 'Aumentar R\$ 5 mil', () => setState(() => _customAmount = (_customAmount + 5000).clamp(_minAmount, _maxAmount))),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [const Text('R\$ 5 mil', style: FlowText.cardText), Text(formatReais(_maxAmount), style: FlowText.cardText)],
                  ),
                ],
              ),
            ),
          ],
        );

      case _Step.installments:
        return FlowStepView(
          activity: activity,
          step: 2,
          totalSteps: 5,
          title: 'Em quantas vezes quer pagar?',
          subtitle: 'Mais vezes = parcela menor, mas paga mais juros no total.',
          answers: _answers,
          onBack: _back,
          children: [
            ...[12, 24, 36, 48, 60, 84, 120].map((n) => ChoiceCard(
                  icon: Icons.calendar_month_outlined,
                  title: '$n vezes',
                  description: 'Cerca de ${formatReais(_monthly(_amount!, n))} por mês',
                  state: _installments == n ? ChoiceState.selected : ChoiceState.normal,
                  onTap: () {
                    setState(() => _installments = n);
                    _go(_Step.grace);
                  },
                )),
            HelpTip('Prazo desta linha: ${offer.maxTerm}.', icon: Icons.info_outline_rounded),
          ],
        );

      case _Step.grace:
        return FlowStepView(
          activity: activity,
          step: 3,
          totalSteps: 5,
          title: 'Quer um tempo antes de começar a pagar?',
          subtitle: 'É a carência: você recebe o dinheiro e só começa a pagar depois.',
          answers: _answers,
          onBack: _back,
          children: [
            ChoiceCard(
              icon: Icons.hourglass_bottom_rounded,
              title: 'Sim, quero carência',
              description: 'Comece a pagar em até 24 meses (${offer.gracePeriod})',
              state: _grace == true ? ChoiceState.selected : ChoiceState.normal,
              onTap: () {
                setState(() => _grace = true);
                _go(_Step.result);
              },
            ),
            ChoiceCard(
              icon: Icons.play_arrow_rounded,
              title: 'Não, começo a pagar já',
              state: _grace == false ? ChoiceState.selected : ChoiceState.normal,
              onTap: () {
                setState(() => _grace = false);
                _go(_Step.result);
              },
            ),
          ],
        );

      case _Step.result:
        return FlowStepView(
          activity: activity,
          step: 4,
          totalSteps: 5,
          title: 'Sua parcela fica assim',
          subtitle: 'É uma estimativa. Simular não tem compromisso e não mexe no seu score.',
          answers: _answers,
          onBack: _back,
          primaryLabel: 'Quero pedir este crédito',
          onPrimary: () => _go(_Step.review),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: RaizTurTheme.mintLight, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PARCELA ESTIMADA', style: FlowText.label),
                  const SizedBox(height: 4),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: formatReais(_monthlyPayment, cents: true), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: RaizTurTheme.darkForest)),
                    const TextSpan(text: ' por mês', style: TextStyle(fontSize: 16, color: RaizTurTheme.textMuted)),
                  ])),
                ],
              ),
            ),
            PlainCard(
              child: Column(
                children: [
                  InfoRow(icon: Icons.percent_rounded, label: 'Taxa de juros', value: offer.interestRate),
                  InfoRow(icon: Icons.trending_up_rounded, label: 'Total de juros', value: formatReais(_totalInterest, cents: true)),
                  InfoRow(icon: Icons.account_balance_wallet_outlined, label: 'Você paga no total', value: formatReais(_totalCost, cents: true)),
                ],
              ),
            ),
            SecondaryButton(label: 'Mudar os valores', icon: Icons.edit_outlined, onPressed: () => _go(_Step.amount, forward: false)),
          ],
        );

      case _Step.review:
        return FlowStepView(
          activity: activity,
          step: 5,
          totalSteps: 5,
          title: 'Confira antes de enviar',
          subtitle: 'Este é o dossiê que vai para o banco. Veja se está tudo certo.',
          answers: _answers,
          onBack: _back,
          primaryLabel: 'Enviar pedido ao banco',
          primaryIcon: Icons.send_rounded,
          onPrimary: _confirmed ? _send : null,
          children: [
            _section(Icons.person_outline_rounded, 'Seus dados e da propriedade', [
              ('Produtor(a)', _property.producerName),
              ('CPF', _property.producerCpf),
              ('Propriedade', '${_property.name} (${_property.areaHectares} ha)'),
              ('Município', _property.municipality),
              ('Circuito turístico', _property.region),
              ('Vocação', _property.tourismVocationalFocus),
            ]),
            _section(Icons.account_balance_outlined, 'O crédito', [
              ('Banco', offer.bankName),
              ('Linha', offer.lineName),
              ('Taxa de juros', offer.interestRate),
              ('Carência', offer.gracePeriod),
              ('Valor pedido', formatReais(_amount!, cents: true)),
              ('Prazo e parcela', '$_installments meses • ${formatReais(_monthlyPayment, cents: true)} por mês'),
            ]),
            _section(Icons.handyman_outlined, 'Projeto de melhoria', const [
              ('Retrofit de banheiros e duchas de alta pressão', 'R\$ 18.500,00'),
              ('Iluminação cênica quente e enxoval alto padrão', 'R\$ 12.000,00'),
              ('Deck panorâmico rústico e área instagramável', 'R\$ 14.500,00'),
              ('Sinalização turística e adequação do restaurante caipira', 'R\$ 8.000,00'),
            ]),
            _section(Icons.show_chart_rounded, 'Retorno esperado', [
              ('Diária atual', formatReais(_property.currentDailyRate)),
              ('Diária projetada', formatReais(_property.projectedDailyRate)),
              ('Retorno estimado', '8 meses'),
              ('Novos hóspedes', '+65% por mês'),
            ]),
            const HelpTip(
              'Este dossiê foi gerado pela plataforma RaizTur com consentimento do produtor (LGPD) e contém estimativas baseadas em dados médios de mercado.',
              icon: Icons.privacy_tip_outlined,
            ),
            const SizedBox(height: 12),
            Material(
              color: _confirmed ? RaizTurTheme.mintLight : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: _confirmed ? RaizTurTheme.forestGreen : RaizTurTheme.borderMedium, width: 1.4),
              ),
              child: CheckboxListTile(
                value: _confirmed,
                onChanged: (v) => setState(() => _confirmed = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                title: const Text('Conferi os dados e quero enviar o pedido', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        );

      case _Step.sending:
        return const StatusView.loading(title: 'Enviando seu pedido...', message: 'Só um instante, não feche o aplicativo.');

      case _Step.done:
        return StatusView(
          icon: Icons.check_circle_rounded,
          title: 'Pedido enviado!',
          message: 'Seu pedido de ${formatReais(_amount!)} foi enviado para ${offer.bankName}.\nProtocolo: $_protocol',
          actions: [
            PrimaryButton(
              label: 'Acompanhar meu pedido',
              icon: Icons.timeline_rounded,
              onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const CreditTrackingPage())),
            ),
            const SizedBox(height: 10),
            SecondaryButton(label: 'Voltar ao início', icon: Icons.home_outlined, onPressed: () => Navigator.of(context).pop()),
          ],
        );
    }
  }

  Widget _roundButton(IconData icon, String tooltip, VoidCallback onTap) => IconButton.filledTonal(
        onPressed: onTap,
        tooltip: tooltip,
        iconSize: 26,
        style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
        icon: Icon(icon),
      );

  Widget _section(IconData icon, String title, List<(String, String)> rows) {
    return PlainCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: RaizTurTheme.forestGreen, size: 22),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: FlowText.cardTitle)),
          ]),
          const SizedBox(height: 8),
          ...rows.map((r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.$1, style: const TextStyle(fontSize: 13.5, color: RaizTurTheme.textMuted)),
                    Text(r.$2, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: RaizTurTheme.textDark)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

/// Cabeçalho de uma linha de crédito: logo, nome e banco.
class OfferHeader extends StatelessWidget {
  final CreditOffer offer;
  const OfferHeader({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BankLogo(bankName: offer.bankName, size: 56),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(offer.lineName, style: FlowText.cardTitle),
              Text(offer.bankName, style: FlowText.cardText),
            ],
          ),
        ),
      ],
    );
  }
}
