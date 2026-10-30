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
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: RaizTurTheme.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge Superior Dourado (ex: "★ Mais procurado" ou "★ Pré-aprovado")
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.amberLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: RaizTurTheme.amberGold,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        offer.isPreApproved ? 'Pré-aprovado' : 'Mais procurado',
                        style: const TextStyle(
                          color: RaizTurTheme.darkForest,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Linha: Mini Cartão Gráfico + Informações do Banco
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mini Cartão Físico com chip dourado e círculos Mastercard
                _buildMiniBankCard(),

                const SizedBox(width: 12),

                // Informações do Banco
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.bankName,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: RaizTurTheme.darkForest,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        offer.lineName,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: RaizTurTheme.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Badge "Taxa Reduzida" / Destaque
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3),
                        decoration: BoxDecoration(
                          color: RaizTurTheme.mintLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.eco_rounded,
                              size: 11,
                              color: RaizTurTheme.forestGreen,
                            ),
                            const SizedBox(width: 3.5),
                            Text(
                              offer.rateHighlight,
                              style: const TextStyle(
                                fontSize: 10,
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
              margin: const EdgeInsets.symmetric(vertical: 12),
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
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: RaizTurTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 1.5),
                      Text(
                        'Até ${offer.maxAmount}',
                        style: const TextStyle(
                          fontSize: 14.5,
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
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: RaizTurTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 1.5),
                      Text(
                        offer.interestRate,
                        style: const TextStyle(
                          fontSize: 14.5,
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

            const SizedBox(height: 10),

            // Chips de Vantagens (Carência, Prazo, Aprovação)
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                _buildFeaturePill(Icons.calendar_month_outlined, offer.gracePeriod),
                _buildFeaturePill(Icons.schedule_rounded, offer.maxTerm),
                _buildFeaturePill(Icons.verified_outlined, offer.approvalChance),
              ],
            ),

            const SizedBox(height: 14),

            // Botões de Ação Inferiores Dinâmicos (Simular Crédito & Ver Detalhes)
            Row(
              children: [
                // Botão Primário Dinâmico com Gradiente & Ícone
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onRequestCredit,
                        borderRadius: BorderRadius.circular(12),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0E562A), Color(0xFF14753A)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: RaizTurTheme.forestGreen.withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Simular Crédito',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.all(3.5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // Botão Secundário Diferenciado com Borda e Ícone Informativo
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onDetails,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: RaizTurTheme.mintLight.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: RaizTurTheme.borderMedium,
                              width: 1.2,
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 14.5,
                                color: RaizTurTheme.forestGreen,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Ver Detalhes',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: RaizTurTheme.darkForest,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ],
                          ),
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
      width: 124,
      height: 78,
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
              size: 56,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(9),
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
                      width: 17,
                      height: 12,
                      decoration: BoxDecoration(
                        color: RaizTurTheme.amberGold,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Center(
                        child: Container(
                          width: 11,
                          height: 6,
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
                      size: 12,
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
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    // Círculos Entrelaçados Mastercard
                    SizedBox(
                      width: 22,
                      height: 13,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            child: Container(
                              width: 13,
                              height: 13,
                              decoration: const BoxDecoration(
                                color: RaizTurTheme.redAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            child: Container(
                              width: 13,
                              height: 13,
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: RaizTurTheme.mintLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: RaizTurTheme.forestGreen),
          const SizedBox(width: 3.5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: RaizTurTheme.forestGreen,
            ),
          ),
        ],
      ),
    );
  }
}
