import 'package:flutter/material.dart';
import '../models/credit_application.dart';
import '../models/credit_offer.dart';
import '../models/property_profile.dart';
import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import 'credit_dossier_dialog.dart';

class SimulationBottomSheet extends StatefulWidget {
  final CreditOffer offer;

  /// Valor inicial do slider (ex.: investimento calculado pelo Formatador IA)
  final double? initialAmount;

  const SimulationBottomSheet({super.key, required this.offer, this.initialAmount});

  static void show(BuildContext context, CreditOffer offer, {double? initialAmount}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SimulationBottomSheet(offer: offer, initialAmount: initialAmount),
    );
  }

  @override
  State<SimulationBottomSheet> createState() => _SimulationBottomSheetState();
}

class _SimulationBottomSheetState extends State<SimulationBottomSheet> {
  late double _requestedAmount = ((widget.initialAmount ?? 120000) / 5000).round().clamp(1, 60) * 5000.0;
  int _installments = 60;
  bool _gracePeriodEnabled = true;
  bool _isSubmitting = false;

  // Cálculo da parcela estimada e totais
  double get _annualRate {
    final clean = widget.offer.interestRate.replaceAll('%', '').replaceAll(' a.a.', '').replaceAll(',', '.').trim();
    return double.tryParse(clean) ?? 4.0;
  }

  double get _estimatedMonthlyPayment {
    final monthlyRate = (_annualRate / 100) / 12;
    // Fórmula Price simplificada com taxa mensal real
    final factor = (monthlyRate * _installments);
    return (_requestedAmount / _installments) + (_requestedAmount * monthlyRate);
  }

  double get _totalInterest {
    return (_estimatedMonthlyPayment * _installments) - _requestedAmount;
  }

  double get _totalCost {
    return _requestedAmount + _totalInterest;
  }

  String _formatCurrency(double value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final integerPart = parts[0];
    final decimalPart = parts[1];

    final regExp = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final formattedInt = integerPart.replaceAllMapped(regExp, (Match m) => '${m[1]}.');
    return 'R\$ $formattedInt,$decimalPart';
  }

  String _formatCompact(double value) {
    final thousands = (value / 1000).toInt();
    return 'R\$ $thousands.000';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 6),
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Header do Modal
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 6, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SIMULADOR DE CRÉDITO',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: RaizTurTheme.forestGreen,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.offer.lineName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: RaizTurTheme.darkForest,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Ajuste os valores e veja uma estimativa em tempo real.',
                        style: TextStyle(
                          fontSize: 12,
                          color: RaizTurTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                // Botão Fechar em círculo cinza claro
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded, size: 20, color: RaizTurTheme.darkForest),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: RaizTurTheme.borderLight),

          // Corpo do Simulador com Sliders e Card Verde Escuro
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              children: [
                // 1. Slider: Valor desejado
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Valor desejado',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A6D63),
                      ),
                    ),
                    Text(
                      _formatCompact(_requestedAmount),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: RaizTurTheme.forestGreen,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: RaizTurTheme.forestGreen,
                    inactiveTrackColor: const Color(0xFFE2E8E4),
                    trackHeight: 6,
                    thumbColor: RaizTurTheme.forestGreen,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                    overlayColor: RaizTurTheme.forestGreen.withValues(alpha: 0.15),
                  ),
                  child: Slider(
                    value: _requestedAmount,
                    min: 5000,
                    max: 300000,
                    divisions: 59,
                    onChanged: (val) => setState(() => _requestedAmount = val),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('R\$ 5 mil', style: TextStyle(fontSize: 10.5, color: RaizTurTheme.textMuted)),
                      Text('R\$ 300 mil', style: TextStyle(fontSize: 10.5, color: RaizTurTheme.textMuted)),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 2. Slider: Quantidade de parcelas
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Quantidade de parcelas',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A6D63),
                      ),
                    ),
                    Text(
                      '${_installments}x',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: RaizTurTheme.forestGreen,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: RaizTurTheme.forestGreen,
                    inactiveTrackColor: const Color(0xFFE2E8E4),
                    trackHeight: 6,
                    thumbColor: RaizTurTheme.forestGreen,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                    overlayColor: RaizTurTheme.forestGreen.withValues(alpha: 0.15),
                  ),
                  child: Slider(
                    value: _installments.toDouble(),
                    min: 12,
                    max: 120,
                    divisions: 18,
                    onChanged: (val) => setState(() => _installments = val.toInt()),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('12x', style: TextStyle(fontSize: 10.5, color: RaizTurTheme.textMuted)),
                      Text('120x', style: TextStyle(fontSize: 10.5, color: RaizTurTheme.textMuted)),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 3. Toggle de Período de carência
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAF9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5EDE8), width: 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Período de carência',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: RaizTurTheme.darkForest,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Comece a pagar em até 24 meses',
                              style: TextStyle(
                                fontSize: 11,
                                color: RaizTurTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _gracePeriodEnabled,
                        activeColor: Colors.white,
                        activeTrackColor: RaizTurTheme.forestGreen,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: const Color(0xFFCBD5E1),
                        onChanged: (val) => setState(() => _gracePeriodEnabled = val),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 4. Card Verde Escuro com Resultado Financeiro e Botão Amarelo
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF133625), // Verde floresta escuro idêntico à imagem
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF133625).withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PARCELA ESTIMADA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF9AB2A4),
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            _formatCurrency(_estimatedMonthlyPayment),
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFB511), // Amarelo/Dourado em destaque
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            '/mês',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF9AB2A4),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),
                      const Divider(height: 1, color: Color(0xFF234B36)),
                      const SizedBox(height: 14),

                      // Linhas de detalhe: Taxa estimada, Total de juros, Custo total
                      _buildSummaryRow('Taxa estimada', widget.offer.interestRate),
                      const SizedBox(height: 8),
                      _buildSummaryRow('Total de juros', _formatCurrency(_totalInterest)),
                      const SizedBox(height: 8),
                      _buildSummaryRow('Custo total', _formatCurrency(_totalCost)),

                      const SizedBox(height: 16),

                      // Nota de simulação sem compromisso
                      Row(
                        children: const [
                          Icon(Icons.verified_user_outlined, size: 14, color: Color(0xFF9AB2A4)),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Simulação sem compromisso e sem impacto no seu score.',
                              style: TextStyle(fontSize: 10.5, color: Color(0xFF9AB2A4)),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Botão Amarelo Dourado "Solicitar esta linha ->"
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitProposal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFB511),
                            foregroundColor: const Color(0xFF133625),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF133625)),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Solicitar esta linha',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF133625),
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                      color: Color(0xFF133625),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF9AB2A4),
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Future<void> _submitProposal() async {
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    // Salva referências do Navigator e ScaffoldMessenger antes de fechar a bottom sheet
    final navigator = Navigator.of(context, rootNavigator: false);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final parentContext = navigator.context;
    final currentOffer = widget.offer;
    final property = initialMockProperties.first;
    final requestedAmount = _requestedAmount;
    final installments = _installments;
    final estimatedMonthly = _estimatedMonthlyPayment;

    // Fecha a bottom sheet de simulação
    navigator.pop();

    // Abre diálogo de sucesso/dossiê usando o contexto do pai que permanece montado
    CreditDossierDialog.show(
      context: parentContext,
      offer: currentOffer,
      property: property,
      requestedAmount: requestedAmount,
      installments: installments,
      estimatedMonthly: estimatedMonthly,
      onConfirmSubmission: () {
        ProposalNotifier.addProposal(
          offerId: currentOffer.id,
          bankName: currentOffer.bankName,
          lineName: currentOffer.lineName,
          requestedAmount: requestedAmount,
          installments: installments,
          monthlyPayment: estimatedMonthly,
        );
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            backgroundColor: RaizTurTheme.forestGreen,
            behavior: SnackBarBehavior.floating,
            content: Text('Proposta enviada com sucesso para o banco parceiro!'),
          ),
        );
      },
    );
  }
}
