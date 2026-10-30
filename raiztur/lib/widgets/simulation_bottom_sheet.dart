import 'package:flutter/material.dart';
import '../models/credit_offer.dart';
import '../models/property_profile.dart';
import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import 'credit_dossier_dialog.dart';

class SimulationBottomSheet extends StatefulWidget {
  final CreditOffer offer;

  const SimulationBottomSheet({super.key, required this.offer});

  static void show(BuildContext context, CreditOffer offer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SimulationBottomSheet(offer: offer),
    );
  }

  @override
  State<SimulationBottomSheet> createState() => _SimulationBottomSheetState();
}

class _SimulationBottomSheetState extends State<SimulationBottomSheet> {
  // Faixa a partir de 1mil até 100mil
  double _requestedAmount = 25000;
  int _installments = 48;
  String _propertyType = 'Pousada / Hotel';
  String _purpose = 'Reforma de Quartos & Chalés';
  bool _lgpdAccepted = true;

  final List<String> _propertyTypes = [
    'Pousada / Hotel',
    'Propriedade Rural / Ecoturismo',
    'Restaurante Típico',
    'Passeios / Atrativo Turístico',
  ];

  final List<String> _purposes = [
    'Reforma de Quartos & Chalés',
    'Energia Solar & Sustentabilidade',
    'Piscina e Área de Lazer',
    'Marketing para Atrair Turistas',
    'Capital de Giro para Temporada',
  ];

  double get _estimatedMonthlyPayment {
    const monthlyRate = 0.0055;
    return (_requestedAmount / _installments) + (_requestedAmount * monthlyRate);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 12,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header com cores do Banco
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: widget.offer.brandColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    widget.offer.bankIcon,
                    color: widget.offer.brandColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Simular ${widget.offer.bankName}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: RaizTurTheme.textDark,
                        ),
                      ),
                      Text(
                        widget.offer.lineName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: RaizTurTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF94A3B8), size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),

            const Divider(height: 20, color: Color(0xFFF1F5F9)),

            // Valor Desejado - A partir de mil reais até 100mil
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Valor do Financiamento',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: RaizTurTheme.textDark,
                      ),
                    ),
                    Text(
                      'A partir de R\$ 1.000 até R\$ 100.000',
                      style: TextStyle(
                        fontSize: 11,
                        color: RaizTurTheme.forestGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Text(
                  'R\$ ${_requestedAmount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')},00',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: RaizTurTheme.darkForest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: RaizTurTheme.forestGreen,
                thumbColor: RaizTurTheme.forestGreen,
                inactiveTrackColor: RaizTurTheme.mintLight,
                trackHeight: 5,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
              ),
              child: Slider(
                value: _requestedAmount,
                min: 1000,
                max: 100000,
                divisions: 99,
                onChanged: (val) => setState(() => _requestedAmount = val),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('R\$ 1.000', style: TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8))),
                Text('R\$ 100.000', style: TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8))),
              ],
            ),

            const SizedBox(height: 14),

            // Dropdowns em grid limpa
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Propriedade',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: RaizTurTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          border: Border.all(color: RaizTurTheme.borderLight),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _propertyType,
                            isExpanded: true,
                            style: const TextStyle(fontSize: 12, color: RaizTurTheme.textDark),
                            items: _propertyTypes.map((t) => DropdownMenuItem(value: t, child: Text(t, overflow: TextOverflow.ellipsis))).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _propertyType = val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Destino',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: RaizTurTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          border: Border.all(color: RaizTurTheme.borderLight),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _purpose,
                            isExpanded: true,
                            style: const TextStyle(fontSize: 12, color: RaizTurTheme.textDark),
                            items: _purposes.map((p) => DropdownMenuItem(value: p, child: Text(p, overflow: TextOverflow.ellipsis))).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _purpose = val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Prazo
            const Text(
              'Prazo de Pagamento',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: RaizTurTheme.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [24, 36, 48, 60].map((months) {
                final isSelected = _installments == months;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GestureDetector(
                      onTap: () => setState(() => _installments = months),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: isSelected ? RaizTurTheme.mintLight : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? RaizTurTheme.forestGreen : RaizTurTheme.borderLight,
                            width: isSelected ? 1.4 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$months m',
                            style: TextStyle(
                              color: isSelected ? RaizTurTheme.forestGreen : RaizTurTheme.textMuted,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 14),

            // Resumo da Parcela
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: RaizTurTheme.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: RaizTurTheme.borderLight),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Parcela estimada', style: TextStyle(fontSize: 11, color: RaizTurTheme.textMuted)),
                      Text(
                        '$_installments x R\$ ${_estimatedMonthlyPayment.toStringAsFixed(2).replaceAll('.', ',')}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: RaizTurTheme.textDark),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: RaizTurTheme.mintLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      widget.offer.gracePeriod,
                      style: TextStyle(fontSize: 11, color: RaizTurTheme.forestGreen, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Consentimento Explícito LGPD (RF05)
            InkWell(
              onTap: () => setState(() => _lgpdAccepted = !_lgpdAccepted),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _lgpdAccepted,
                        onChanged: (v) => setState(() => _lgpdAccepted = v ?? false),
                        activeColor: RaizTurTheme.forestGreen,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Autorizo o envio do Dossiê Técnico RaizTur e meus dados cadastrais ao banco parceiro nos termos da LGPD.',
                        style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Botão Dossiê Técnico (RF34)
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () {
                  CreditDossierDialog.show(
                    context: context,
                    offer: widget.offer,
                    property: initialMockProperties.first,
                    requestedAmount: _requestedAmount,
                    installments: _installments,
                    estimatedMonthly: _estimatedMonthlyPayment,
                    onConfirmSubmission: () {
                      Navigator.pop(context);
                      _showSuccessDialog(context);
                    },
                  );
                },
                icon: const Icon(Icons.description_rounded, size: 18),
                label: const Text('Visualizar Dossiê Técnico Bancário (PDF)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: RaizTurTheme.forestGreen,
                  side: const BorderSide(color: RaizTurTheme.forestGreen, width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Botão Enviar com Dossiê (RF35)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _lgpdAccepted
                    ? () async {
                        // Envia para o banco de dados via API
                        await ApiService.submitSimulation(
                          creditOfferId: widget.offer.id,
                          requestedAmount: _requestedAmount,
                          termMonths: _installments,
                          estimatedInstallment: _estimatedMonthlyPayment,
                          destinationNotes: _purpose,
                        );

                        if (!context.mounted) return;
                        Navigator.pop(context);
                        _showSuccessDialog(context);
                      }
                    : null,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text(
                  'Pedir Crédito com Dossiê',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: RaizTurTheme.forestGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: RaizTurTheme.mintLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: RaizTurTheme.forestGreen, size: 24),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Dossiê & Proposta Enviados!',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sua proposta de R\$ ${_requestedAmount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')},00 foi vinculada ao Dossiê RaizTur e encaminhada com sucesso para o ${widget.offer.bankName}.',
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: RaizTurTheme.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: RaizTurTheme.borderLight),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Protocolo de Envio:', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  Text(
                    'RT-2026-SIC-8942',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: RaizTurTheme.forestGreen),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Acompanhe o status e envie documentos adicionais na aba "Pousada > Meus Pedidos".',
              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Concluir', style: TextStyle(color: RaizTurTheme.forestGreen, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
