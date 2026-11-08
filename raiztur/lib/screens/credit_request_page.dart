import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../models/credit_documents.dart';
import '../models/credit_offer.dart';
import '../models/property_profile.dart';
import '../navigation/flow_controller.dart';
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

  static void open(BuildContext context, CreditOffer offer, {double? initialAmount}) {
    FlowNav.push(context, id: 'pedido', title: 'Pedir crédito', builder: (_) => CreditRequestPage(offer: offer, initialAmount: initialAmount));
  }

  @override
  State<CreditRequestPage> createState() => _CreditRequestPageState();
}

enum _Step { amount, installments, grace, result, docs, docsCheck, review, sending, done }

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

  // Conferência de documentos
  late final List<CreditRequirement> _reqs = requirementsFor(offer);
  final Map<String, bool> _has = {};
  int _docIndex = 0;

  /// Revendo só os documentos que faltavam (após "Já consegui")
  bool _rechecking = false;

  List<CreditRequirement> get _missingRequired => _reqs.where((r) => r.required && _has[r.id] != true).toList();
  List<CreditRequirement> get _missingOptional => _reqs.where((r) => !r.required && _has[r.id] != true).toList();
  String? _protocol;

  late double _customAmount = _round5k(widget.initialAmount ?? 50000).clamp(_minAmount, _maxAmount).toDouble();

  CreditOffer get offer => widget.offer;
  final PropertyProfile _property = initialMockProperties.first;

  static double _round5k(double v) => ((v / 5000).round().clamp(1, 60)) * 5000.0;

  // ---- Mesmas fórmulas do simulador anterior ----
  double get _annualRate {
    // lê a taxa do card: "5% a.a. + INPC", "0,58% a.m.", "4,5% ao ano"...
    final text = offer.interestRate.toLowerCase();
    final match = RegExp(r'(\d+(?:[.,]\d+)?)\s*%').firstMatch(text);
    final value = match == null ? null : double.tryParse(match.group(1)!.replaceAll(',', '.'));
    if (value == null) return 4.0;
    final monthly = text.contains('a.m') || text.contains('ao mês') || text.contains('ao mes');
    return monthly ? value * 12 : value;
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
        FlowNav.close(context);
      case _Step.installments:
        _go(_Step.amount, forward: false);
      case _Step.grace:
        _go(_Step.installments, forward: false);
      case _Step.result:
        _go(_Step.grace, forward: false);
      case _Step.docs:
        if (_docIndex > 0) {
          setState(() => _docIndex--);
          _go(_Step.docs, forward: false);
        } else {
          _go(_Step.result, forward: false);
        }
      case _Step.docsCheck:
        setState(() => _docIndex = _reqs.length - 1);
        _go(_Step.docs, forward: false);
      case _Step.review:
        _go(_Step.docsCheck, forward: false);
      case _Step.sending:
        break;
      case _Step.done:
        FlowNav.close(context);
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
        if (_amount != null && _step.index > _Step.amount.index) FlowAnswer('Valor', formatReais(_amount!), onEdit: () => _go(_Step.amount, forward: false)),
        if (_installments != null && _step.index > _Step.installments.index) FlowAnswer('Parcelas', '$_installments vezes', onEdit: () => _go(_Step.installments, forward: false)),
        if (_grace != null && _step.index > _Step.grace.index) FlowAnswer('Carência', _grace! ? 'Sim' : 'Não', onEdit: () => _go(_Step.grace, forward: false)),
      ];

  @override
  Widget build(BuildContext context) {
    FlowNav.onBack(context, () {
      if (_step == _Step.amount || _step == _Step.done) return false;
      if (_step != _Step.sending) _back();
      return true;
    });
    FlowNav.reportStatus(context, switch (_step) {
      _Step.amount => 'Passo 1 de 7',
      _Step.installments => 'Passo 2 de 7',
      _Step.grace => 'Passo 3 de 7',
      _Step.result => 'Passo 4 de 7',
      _Step.docs => 'Documentos (${_docIndex + 1} de ${_reqs.length})',
      _Step.docsCheck => 'Passo 6 de 7',
      _Step.review => 'Passo 7 de 7',
      _Step.sending || _Step.done => null,
    });
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(bottom: false, child: FlowSwitcher(stepKey: '$_step$_docIndex', forward: _forward, child: _buildStep())),
    );
  }

  Widget _buildStep() {
    const activity = 'PEDIR CRÉDITO';
    switch (_step) {
      case _Step.amount:
        final steps = ((_maxAmount - _minAmount) / 5000).round().clamp(1, 59);
        return FlowStepView(
          activity: activity,
          step: 1,
          totalSteps: 7,
          title: 'Quanto dinheiro você precisa?',
          subtitle: 'Arraste a bolinha ou use os botões de menos e mais. Dá para ajustar depois.',
          answers: [FlowAnswer('Linha', '${offer.lineName} • ${offer.bankName}')],
          onBack: _back,
          primaryLabel: 'Usar ${formatReais(_customAmount)}',
          onPrimary: () {
            setState(() => _amount = _customAmount);
            _go(_Step.installments);
          },
          children: [
            _sliderCard(
              value: formatReais(_customAmount),
              caption: widget.initialAmount != null && _customAmount == _round5k(widget.initialAmount!).clamp(_minAmount, _maxAmount)
                  ? 'Valor do seu projeto no Produto IA'
                  : null,
              slider: Slider(
                value: _customAmount,
                min: _minAmount,
                max: _maxAmount,
                divisions: steps,
                label: formatReais(_customAmount),
                onChanged: (v) => setState(() => _customAmount = v),
              ),
              minLabel: 'R\$ 5 mil',
              maxLabel: formatReais(_maxAmount),
              onMinus: () => setState(() => _customAmount = (_customAmount - 5000).clamp(_minAmount, _maxAmount)),
              onPlus: () => setState(() => _customAmount = (_customAmount + 5000).clamp(_minAmount, _maxAmount)),
              minusTip: 'Diminuir R\$ 5 mil',
              plusTip: 'Aumentar R\$ 5 mil',
            ),
            HelpTip('Esta linha empresta até ${offer.maxAmount}.', icon: Icons.info_outline_rounded),
          ],
        );

      case _Step.installments:
        final i = _installmentOptions.indexOf(_installments ?? _defaultInstallments).clamp(0, _installmentOptions.length - 1);
        final n = _installmentOptions[i];
        void setIndex(int k) => setState(() => _installments = _installmentOptions[k.clamp(0, _installmentOptions.length - 1)]);
        return FlowStepView(
          activity: activity,
          step: 2,
          totalSteps: 7,
          title: 'Em quantas vezes quer pagar?',
          subtitle: 'Mais vezes = parcela menor, mas paga mais juros no total.',
          answers: _answers,
          onBack: _back,
          primaryLabel: 'Pagar em $n vezes',
          onPrimary: () {
            setState(() => _installments = n);
            _go(_Step.grace);
          },
          children: [
            _sliderCard(
              value: '$n vezes',
              caption: 'Cerca de ${formatReais(_monthly(_amount!, n))} por mês',
              slider: Slider(
                value: i.toDouble(),
                min: 0,
                max: (_installmentOptions.length - 1).toDouble(),
                divisions: _installmentOptions.length - 1,
                label: '$n vezes',
                onChanged: (v) => setIndex(v.round()),
              ),
              minLabel: '${_installmentOptions.first} vezes',
              maxLabel: '${_installmentOptions.last} vezes',
              onMinus: () => setIndex(i - 1),
              onPlus: () => setIndex(i + 1),
              minusTip: 'Menos parcelas',
              plusTip: 'Mais parcelas',
            ),
            // juros calculados com a taxa da linha (a mesma mostrada no card)
            Builder(builder: (context) {
              final total = _monthly(_amount!, n) * n;
              return PlainCard(
                child: Column(
                  children: [
                    InfoRow(icon: Icons.percent_rounded, label: 'Taxa de juros da linha', value: offer.interestRate),
                    InfoRow(icon: Icons.trending_up_rounded, label: 'Juros que você vai pagar', value: formatReais(total - _amount!, cents: true)),
                    InfoRow(icon: Icons.account_balance_wallet_outlined, label: 'Você paga no total', value: formatReais(total, cents: true)),
                  ],
                ),
              );
            }),
            HelpTip('Prazo desta linha: ${offer.maxTerm}.', icon: Icons.info_outline_rounded),
          ],
        );

      case _Step.grace:
        return FlowStepView(
          activity: activity,
          step: 3,
          totalSteps: 7,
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
          totalSteps: 7,
          title: 'Sua parcela fica assim',
          subtitle: 'É uma estimativa. Simular não tem compromisso e não mexe no seu score.',
          answers: _answers,
          onBack: _back,
          primaryLabel: 'Quero pedir: conferir documentos',
          primaryIcon: Icons.fact_check_outlined,
          onPrimary: () {
            setState(() => _docIndex = 0);
            _go(_Step.docs);
          },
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

      case _Step.docs:
        return _buildDoc(_reqs[_docIndex]);

      case _Step.docsCheck:
        return _buildDocsCheck();

      case _Step.review:
        return FlowStepView(
          activity: activity,
          step: 7,
          totalSteps: 7,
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
            _section(Icons.fact_check_outlined, 'Documentos conferidos', [
              for (final r in _reqs) (r.title, _has[r.id] == true ? 'Tenho' : (r.required ? 'Falta' : 'Não tenho (opcional)')),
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
              onPressed: () => FlowNav.replace(context, id: 'acompanhamento', title: 'Meus pedidos', builder: (_) => const CreditTrackingPage()),
            ),
            const SizedBox(height: 10),
            SecondaryButton(label: 'Voltar', icon: Icons.arrow_back_rounded, onPressed: () => FlowNav.close(context)),
          ],
        );
    }
  }

  /// Um documento por tela: o que é + "Sim, tenho" / "Ainda não tenho".
  Widget _buildDoc(CreditRequirement r) {
    final n = _docIndex + 1;
    void answer(bool has) {
      setState(() => _has[r.id] = has);
      if (_rechecking) {
        // vai para o próximo obrigatório que ainda falta, ou para a conferência
        final next = _reqs.indexWhere((x) => x.required && _has[x.id] != true && _reqs.indexOf(x) > _docIndex);
        if (next >= 0) {
          setState(() => _docIndex = next);
          _go(_Step.docs);
        } else {
          setState(() => _rechecking = false);
          _go(_Step.docsCheck);
        }
        return;
      }
      if (_docIndex < _reqs.length - 1) {
        setState(() => _docIndex++);
        _go(_Step.docs);
      } else {
        _go(_Step.docsCheck);
      }
    }

    return FlowStepView(
      activity: 'DOCUMENTO $n DE ${_reqs.length}',
      step: 5,
      totalSteps: 7,
      title: r.question,
      answers: _answers,
      onBack: _back,
      children: [
        PlainCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: RaizTurTheme.mintLight, borderRadius: BorderRadius.circular(12)),
                child: Icon(r.icon, color: RaizTurTheme.forestGreen, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.title, style: FlowText.cardTitle),
                    const SizedBox(height: 4),
                    Text(r.what, style: FlowText.body),
                    const SizedBox(height: 8),
                    Text(r.required ? 'Obrigatório' : 'Opcional',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: r.required ? const Color(0xFF8C1D18) : RaizTurTheme.textMuted)),
                    if (r.reason != null) Text(r.reason!, style: FlowText.cardText),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        ChoiceCard(
          icon: Icons.check_circle_outline_rounded,
          title: 'Sim, tenho',
          state: _has[r.id] == true ? ChoiceState.selected : ChoiceState.normal,
          onTap: () => answer(true),
        ),
        ChoiceCard(
          icon: Icons.help_outline_rounded,
          title: 'Ainda não tenho',
          description: 'No final mostramos como conseguir',
          state: _has[r.id] == false ? ChoiceState.selected : ChoiceState.normal,
          onTap: () => answer(false),
        ),
      ],
    );
  }

  /// Resultado da conferência: libera o pedido ou mostra o passo a passo do que falta.
  Widget _buildDocsCheck() {
    final missing = _missingRequired;
    final optional = _missingOptional;
    final ok = missing.isEmpty;
    final have = _reqs.where((r) => _has[r.id] == true).length;

    return FlowStepView(
      activity: 'DOCUMENTOS',
      step: 6,
      totalSteps: 7,
      title: ok ? 'Documentação completa!' : (missing.length == 1 ? 'Falta 1 documento obrigatório' : 'Faltam ${missing.length} documentos obrigatórios'),
      subtitle: ok
          ? 'Você tem tudo o que o banco costuma pedir. Agora confira o pedido e envie.'
          : 'Sem eles o banco não aprova o crédito. Veja abaixo como conseguir cada um. Quando tiver, volte aqui e confira de novo.',
      answers: _answers,
      onBack: _back,
      primaryLabel: ok ? 'Conferir e enviar o pedido' : null,
      onPrimary: ok ? () => _go(_Step.review) : null,
      children: [
        PlainCard(
          child: Row(
            children: [
              Icon(ok ? Icons.check_circle_rounded : Icons.error_outline_rounded, size: 34, color: ok ? RaizTurTheme.forestGreen : const Color(0xFFB3261E)),
              const SizedBox(width: 12),
              Expanded(child: Text('$have de ${_reqs.length} documentos prontos', style: FlowText.cardTitle)),
            ],
          ),
        ),
        for (final r in missing) _howToCard(r, required: true),
        if (optional.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Text('Opcionais (não impedem o pedido)', style: FlowText.cardTitle),
          const SizedBox(height: 8),
          for (final r in optional) _howToCard(r, required: false),
        ],
        if (!ok) ...[
          const SizedBox(height: 6),
          PrimaryButton(
            label: 'Já consegui, conferir de novo',
            icon: Icons.refresh_rounded,
            onPressed: () {
              setState(() {
                _docIndex = _reqs.indexOf(missing.first);
                _rechecking = true;
              });
              _go(_Step.docs, forward: false);
            },
          ),
          const SizedBox(height: 10),
          SecondaryButton(label: 'Voltar depois', icon: Icons.schedule_rounded, onPressed: () => FlowNav.close(context)),
        ],
        const SizedBox(height: 12),
        const HelpTip('Esta lista é uma orientação. Na análise, o banco pode pedir outros documentos.', icon: Icons.info_outline_rounded),
      ],
    );
  }

  Widget _howToCard(CreditRequirement r, {required bool required}) {
    return PlainCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(r.icon, color: required ? const Color(0xFFB3261E) : RaizTurTheme.textMuted, size: 24),
            const SizedBox(width: 10),
            Expanded(child: Text(r.title, style: FlowText.cardTitle)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: required ? const Color(0xFFFDECEA) : const Color(0xFFF1F4F2), borderRadius: BorderRadius.circular(8)),
              child: Text(required ? 'Falta' : 'Opcional',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: required ? const Color(0xFF8C1D18) : RaizTurTheme.textMuted)),
            ),
          ]),
          const SizedBox(height: 8),
          const Text('Como conseguir:', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: RaizTurTheme.textDark)),
          const SizedBox(height: 4),
          ...List.generate(
            r.howTo.length,
            (i) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: RaizTurTheme.mintLight,
                    child: Text('${i + 1}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(r.howTo[i], style: FlowText.body)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const _installmentOptions = [12, 24, 36, 48, 60, 84, 120];
  static const _defaultInstallments = 36;

  /// Card com valor grande, barrinha e botões de menos/mais
  /// (usado para escolher o valor e o número de parcelas).
  Widget _sliderCard({
    required String value,
    String? caption,
    required Widget slider,
    required String minLabel,
    required String maxLabel,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
    required String minusTip,
    required String plusTip,
  }) {
    return PlainCard(
      child: Column(
        children: [
          Text(value, textAlign: TextAlign.center, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: RaizTurTheme.forestGreen)),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(caption, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: RaizTurTheme.textMuted)),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              _roundButton(Icons.remove_rounded, minusTip, onMinus),
              Expanded(child: slider),
              _roundButton(Icons.add_rounded, plusTip, onPlus),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(minLabel, style: FlowText.cardText), Text(maxLabel, style: FlowText.cardText)],
          ),
        ],
      ),
    );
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
