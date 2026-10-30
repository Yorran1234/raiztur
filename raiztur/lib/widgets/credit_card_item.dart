import 'package:flutter/material.dart';
import '../models/credit_offer.dart';
import '../theme/raiztur_theme.dart';

class CreditCardItem extends StatelessWidget {
  final CreditOffer offer;
  final VoidCallback onRequestCredit;
  final VoidCallback onDetails;

  const CreditCardItem({
    super.key,
    required this.offer,
    required this.onRequestCredit,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: RaizTurTheme.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge Superior Dourado (ex: "★ Mais procurado" ou "★ Pré-aprovado")
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.amberLight,
                    borderRadius: BorderRadius.circular(12.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: RaizTurTheme.amberGold,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        offer.isPreApproved ? 'Pré-aprovado' : 'Mais procurado',
                        style: const TextStyle(
                          color: RaizTurTheme.darkForest,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Linha: Mini Cartão Gráfico + Informações do Banco
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mini Cartão Físico com chip dourado e círculos Mastercard
                _buildMiniBankCard(),

                const SizedBox(width: 14),

                // Informações do Banco
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.bankName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: RaizTurTheme.darkForest,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        offer.lineName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: RaizTurTheme.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Badge "Taxa Reduzida" / Destaque
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: RaizTurTheme.mintLight,
                          borderRadius: BorderRadius.circular(12.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.eco_rounded,
                              size: 12,
                              color: RaizTurTheme.forestGreen,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              offer.rateHighlight,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: RaizTurTheme.forestGreen,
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

            // Linha Divisória
            Container(
              height: 1,
              color: RaizTurTheme.borderLight,
              margin: const EdgeInsets.symmetric(vertical: 14),
            ),

            // Detalhes Financeiros: VALOR MÁXIMO e TAXA ANUAL
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'VALOR MÁXIMO',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: RaizTurTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Até ${offer.maxAmount}',
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          color: RaizTurTheme.darkForest,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TAXA ANUAL',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: RaizTurTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        offer.interestRate,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          color: RaizTurTheme.forestGreen,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Chips de Vantagens (Carência, Prazo, Aprovação)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildFeaturePill(Icons.calendar_month_outlined, offer.gracePeriod),
                _buildFeaturePill(Icons.schedule_rounded, offer.maxTerm),
                _buildFeaturePill(Icons.verified_outlined, offer.approvalChance),
              ],
            ),

            const SizedBox(height: 16),

            // Botões de Ação Inferiores (Simular Crédito & Ver Detalhes)
            Row(
              children: [
                // Botão Primário Verde: "Simular Crédito"
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: onRequestCredit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: RaizTurTheme.forestGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Simular Crédito',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // Botão Secundário Branco: "Ver Detalhes"
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: onDetails,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: RaizTurTheme.darkForest,
                        side: const BorderSide(
                          color: RaizTurTheme.borderMedium,
                          width: 1.2,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text(
                        'Ver Detalhes',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: RaizTurTheme.darkForest,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Mini Cartão de Crédito estilizado como no Figma
  Widget _buildMiniBankCard() {
    return Container(
      width: 128,
      height: 82,
      decoration: BoxDecoration(
        color: RaizTurTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: RaizTurTheme.cardDark.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Grafismo sutil interno
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(
              Icons.eco_rounded,
              size: 60,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Topo do cartão: Chip inteligente dourado e símbolo Contactless
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Chip EMV Dourado
                    Container(
                      width: 18,
                      height: 13,
                      decoration: BoxDecoration(
                        color: RaizTurTheme.amberGold,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Center(
                        child: Container(
                          width: 12,
                          height: 7,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFF78350F),
                              width: 0.8,
                            ),
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.wifi_rounded,
                      size: 13,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ],
                ),

                // Base do cartão: Dígitos e Logo de Bandeira (Círculos Mastercard)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '•••• ${offer.cardLastDigits}',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    // Círculos Entrelaçados Mastercard
                    SizedBox(
                      width: 24,
                      height: 14,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                color: RaizTurTheme.redAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: RaizTurTheme.amberGold.withValues(alpha: 0.9),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Chip de Vantagens
  Widget _buildFeaturePill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: RaizTurTheme.mintLight,
        borderRadius: BorderRadius.circular(12.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: RaizTurTheme.forestGreen),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: RaizTurTheme.forestGreen,
            ),
          ),
        ],
      ),
    );
  }
}
