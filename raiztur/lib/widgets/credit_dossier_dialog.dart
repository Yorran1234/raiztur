import 'package:flutter/material.dart';
import '../models/credit_offer.dart';
import '../models/property_profile.dart';
import '../theme/raiztur_theme.dart';

class CreditDossierDialog extends StatelessWidget {
  final CreditOffer offer;
  final PropertyProfile property;
  final double requestedAmount;
  final int installments;
  final double estimatedMonthly;
  final VoidCallback onConfirmSubmission;

  const CreditDossierDialog({
    super.key,
    required this.offer,
    required this.property,
    required this.requestedAmount,
    required this.installments,
    required this.estimatedMonthly,
    required this.onConfirmSubmission,
  });

  static void show({
    required BuildContext context,
    required CreditOffer offer,
    required PropertyProfile property,
    required double requestedAmount,
    required int installments,
    required double estimatedMonthly,
    required VoidCallback onConfirmSubmission,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreditDossierDialog(
        offer: offer,
        property: property,
        requestedAmount: requestedAmount,
        installments: installments,
        estimatedMonthly: estimatedMonthly,
        onConfirmSubmission: onConfirmSubmission,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              border: Border(bottom: BorderSide(color: RaizTurTheme.borderLight)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.mintLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.description_rounded, color: RaizTurTheme.forestGreen, size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dossiê Técnico de Crédito',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: RaizTurTheme.darkForest,
                        ),
                      ),
                      Text(
                        'Padrão Exigido pelo Banco Parceiro • Pronto para Análise',
                        style: TextStyle(fontSize: 11, color: RaizTurTheme.textMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
          ),

          // Documento do Dossiê Rolável (estilo folha A4 bancária)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                // Folha Oficial do Dossiê
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cabeçalho do Dossiê
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              RaizTurTheme.buildLogo(size: 20),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0F2FE),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'CERTIFICADO IA',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF0284C7)),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'REF: RT-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                            style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: Colors.grey),
                          ),
                        ],
                      ),
                      const Divider(height: 24),

                      // 1. Proponente e Propriedade
                      _buildSectionTitle('1. DADOS DO PROPONENTE & PROPRIEDADE RURAL'),
                      const SizedBox(height: 8),
                      _buildDataRow('Produtor(a):', property.producerName),
                      _buildDataRow('CPF:', property.producerCpf),
                      _buildDataRow('Propriedade:', '${property.name} (${property.areaHectares} ha)'),
                      _buildDataRow('Município / UF:', property.municipality),
                      _buildDataRow('Circuito Turístico:', property.region),
                      _buildDataRow('Vocação Reconhecida:', property.tourismVocationalFocus),

                      const Divider(height: 24),

                      // 2. Destinação do Crédito e Linha Solicitada
                      _buildSectionTitle('2. PLANO DE FINANCIAMENTO & LINHA DE CRÉDITO'),
                      const SizedBox(height: 8),
                      _buildDataRow('Instituição:', offer.bankName),
                      _buildDataRow('Linha:', offer.lineName),
                      _buildDataRow('Taxa de Juros:', offer.interestRate),
                      _buildDataRow('Carência Aplicável:', offer.gracePeriod),
                      _buildDataRow(
                        'Valor Solicitado:',
                        'R\$ ${requestedAmount.toStringAsFixed(2).replaceAll('.', ',')}',
                        isBold: true,
                        valueColor: RaizTurTheme.forestGreen,
                      ),
                      _buildDataRow(
                        'Prazo / Parcela:',
                        '$installments meses • R\$ ${estimatedMonthly.toStringAsFixed(2).replaceAll('.', ',')} / mês',
                      ),

                      const Divider(height: 24),

                      // 3. Projeto de Reforma & Intervenções Arquitetônicas
                      _buildSectionTitle('3. ESCOPO DO PROJETO DE REFORMA INTELIGENTE (IA)'),
                      const SizedBox(height: 8),
                      _buildProjectItem('Retrofit de Banheiros e Duchas de Alta Pressão', 'R\$ 18.500,00'),
                      _buildProjectItem('Iluminação Cênica Quente & Enxoval Alto Padrão', 'R\$ 12.000,00'),
                      _buildProjectItem('Deck Panorâmico Rústico & Área Instagramável', 'R\$ 14.500,00'),
                      _buildProjectItem('Sinalização Turística e Adequação do Restaurante Caipira', 'R\$ 8.000,00'),

                      const Divider(height: 24),

                      // 4. Projeção de ROI & Capacidade de Pagamento
                      _buildSectionTitle('4. PROJEÇÃO DE IMPACTO FINANCEIRO & ROI'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: RaizTurTheme.mintLight.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: RaizTurTheme.mintLight),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildKpiMini('Diária Atual', 'R\$ ${property.currentDailyRate.toStringAsFixed(0)}'),
                            const Icon(Icons.arrow_forward_rounded, color: RaizTurTheme.forestGreen, size: 16),
                            _buildKpiMini('Diária Projetada', 'R\$ ${property.projectedDailyRate.toStringAsFixed(0)}'),
                            _buildKpiMini('Retorno Est.', '8 meses'),
                            _buildKpiMini('Novos Hóspedes', '+65% /mês'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Aviso Legal
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline, color: Color(0xFFD97706), size: 16),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Aviso: Este dossiê foi gerado automaticamente pela plataforma RaizTur com consentimento do produtor proponente (LGPD) e contém estimativas baseadas em dados médios de mercado.',
                                style: TextStyle(fontSize: 10, color: Color(0xFF92400E)),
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
          ),

          // Botões de Ação na Base
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: RaizTurTheme.borderLight)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('📄 Dossiê exportado em PDF com sucesso!'),
                          backgroundColor: RaizTurTheme.forestGreen,
                        ),
                      );
                    },
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('Baixar PDF'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: RaizTurTheme.forestGreen,
                      side: const BorderSide(color: RaizTurTheme.forestGreen),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirmSubmission();
                    },
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Confirmar & Enviar ao Banco'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: RaizTurTheme.forestGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: Color(0xFF334155),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildDataRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
                color: valueColor ?? const Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectItem(String title, String cost) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_outline, color: RaizTurTheme.forestGreen, size: 14),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF334155))),
            ],
          ),
          Text(
            cost,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiMini(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: RaizTurTheme.forestGreen)),
        Text(label, style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
      ],
    );
  }
}

