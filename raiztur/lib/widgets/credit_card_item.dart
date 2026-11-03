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
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: RaizTurTheme.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          // Sombra suave ambiente (estilo Neumorphism suave da referência)
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: RaizTurTheme.forestGreen.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge Superior Dourado com visual squircle e toque translúcido
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.amberLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: RaizTurTheme.amberGold.withValues(alpha: 0.35),
                      width: 1,
                    ),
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
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),

                // Micro tag de categoria
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.mintLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    offer.category,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: RaizTurTheme.forestGreen,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Linha: Mini Cartão Físico com Efeito 3D + Informações do Banco
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Mini Cartão Físico realista com sombra de profundidade
                _buildMiniBankCard(),

                const SizedBox(width: 14),

                // Informações do Banco e Linha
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
                          letterSpacing: -0.3,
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
                      const SizedBox(height: 7),
                      // Pill "Taxa Reduzida" / Destaque com micro-ícone
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: RaizTurTheme.mintLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: RaizTurTheme.borderMedium.withValues(alpha: 0.5),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.eco_rounded,
                              size: 11.5,
                              color: RaizTurTheme.forestGreen,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              offer.rateHighlight,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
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

            const SizedBox(height: 14),

            // Pod Financeiro: VALOR MÁXIMO e TAXA ANUAL (Inspirado no visual de cards da referência)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAF8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: RaizTurTheme.borderLight,
                  width: 1,
                ),
              ),
              child: Row(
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
                        const SizedBox(height: 2),
                        Text(
                          'Até ${offer.maxAmount}',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: RaizTurTheme.darkForest,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: RaizTurTheme.borderLight,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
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
                        const SizedBox(height: 2),
                        Text(
                          offer.interestRate,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: RaizTurTheme.forestGreen,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Chips de Vantagens (Carência, Prazo, Aprovação) em squircle suave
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

            // Botões de Ação Dinâmicos (Inspirados no botão de ação da imagem de referência)
            Row(
              children: [
                // Botão Primário Estilo Slider/Pill com Thumb Circular
                Expanded(
                  flex: 6,
                  child: SizedBox(
                    height: 50,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onRequestCredit,
                        borderRadius: BorderRadius.circular(16),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0C5428), Color(0xFF14783B)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0C5428).withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(left: 8),
                                  child: Text(
                                    'Simular Crédito',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                                // Thumb estilizado inspirado no botão da referência
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.35),
                                      width: 1,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // Botão Secundário Sofisticado com Ícone em Mini Pod
                Expanded(
                  flex: 5,
                  child: SizedBox(
                    height: 50,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onDetails,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: RaizTurTheme.mintLight.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: RaizTurTheme.borderMedium,
                              width: 1.2,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(9),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.info_outline_rounded,
                                    size: 14,
                                    color: RaizTurTheme.forestGreen,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              const Text(
                                'Detalhes',
                                style: TextStyle(
                                  fontSize: 12.5,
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

  // Mini Cartão Físico com efeito de profundidade realista
  Widget _buildMiniBankCard() {
    return Container(
      width: 126,
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            RaizTurTheme.cardDark,
            RaizTurTheme.cardDark.withValues(alpha: 0.88),
            const Color(0xFF042819),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: RaizTurTheme.cardDark.withValues(alpha: 0.45),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Linha de brilho metálico sutil no topo do cartão
          Positioned(
            top: 0,
            left: 12,
            right: 12,
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Grafismo botânico em marca d'água
          Positioned(
            right: -8,
            bottom: -8,
            child: Icon(
              Icons.eco_rounded,
              size: 58,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Topo: Chip dourado EMV e símbolo de aproximação
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Chip EMV Dourado com acabamento escovado
                    Container(
                      width: 17,
                      height: 12,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFCF55), Color(0xFFFFB511), Color(0xFFD99000)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ],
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
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ],
                ),

                // Base: Dígitos e Logo Mastercard estilizado
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '•••• ${offer.cardLastDigits}',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    // Círculos Entrelaçados Mastercard com leve brilho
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
                                color: RaizTurTheme.amberGold.withValues(alpha: 0.92),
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

  // Chip de Vantagens em squircle suave
  Widget _buildFeaturePill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 4),
      decoration: BoxDecoration(
        color: RaizTurTheme.mintLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: RaizTurTheme.borderLight,
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: RaizTurTheme.forestGreen),
          const SizedBox(width: 4),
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
