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
    final isBB = offer.bankName.toLowerCase().contains('brasil') || offer.bankName.toLowerCase().contains('bb');
    final isSicredi = offer.bankName.toLowerCase().contains('sicredi');
    final isCaixa = offer.bankName.toLowerCase().contains('caixa');
    final isSantander = offer.bankName.toLowerCase().contains('santander');

    // Gradientes nobres e autênticos
    final Color gradStart = isBB
        ? const Color(0xFFF9C80E)
        : (isSicredi
            ? const Color(0xFF006738)
            : (isCaixa
                ? const Color(0xFF005CA9)
                : (isSantander ? const Color(0xFFC70000) : offer.cardGradientStart)));

    final Color gradEnd = isBB
        ? const Color(0xFFE5B505)
        : (isSicredi
            ? const Color(0xFF004D25)
            : (isCaixa
                ? const Color(0xFF003865)
                : (isSantander ? const Color(0xFF7A0000) : offer.cardGradientEnd)));

    final Color cardTextColor = isBB ? const Color(0xFF0A2234) : Colors.white;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE5EDE8),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Linha Superior: Cartão Físico Menor no Canto Esquerdo + Informações Principais à Direita
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Mini Cartão Físico Proporcional no Canto Esquerdo (Largura 110px, Altura 70px)
              Container(
                width: 110,
                height: 70,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [gradStart, gradEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: gradStart.withValues(alpha: 0.32),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    children: [
                      // Arcos de marca d'água sutis
                      Positioned(
                        top: -16,
                        right: -16,
                        child: CustomPaint(
                          size: const Size(70, 70),
                          painter: CardWatermarkPainter(
                            color: isBB
                                ? Colors.white.withValues(alpha: 0.28)
                                : Colors.white.withValues(alpha: 0.15),
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Topo: Nome/Sigla do Banco + Contactless
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: _BankLogo(
                                    assetPath: isBB
                                        ? 'assets/banks/banco_do_brasil.png'
                                        : (isSicredi
                                            ? 'assets/banks/sicredi.png'
                                            : (isCaixa
                                                ? 'assets/banks/caixa.png'
                                                : (isSantander ? 'assets/banks/santander.png' : null))),
                                    fallbackText: offer.bankName.toUpperCase(),
                                    textColor: cardTextColor,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.wifi_rounded,
                                  size: 11,
                                  color: cardTextColor.withValues(alpha: 0.65),
                                ),
                              ],
                            ),

                            // Meio: Micro Chip EMV
                            Container(
                              width: 16,
                              height: 11,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFFDF7A), Color(0xFFD4A017), Color(0xFFB8860B)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(2.5),
                                border: Border.all(
                                  color: const Color(0xFF8B6508),
                                  width: 0.4,
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: 10,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: const Color(0xFF785100).withValues(alpha: 0.7), width: 0.3),
                                    borderRadius: BorderRadius.circular(1),
                                  ),
                                ),
                              ),
                            ),

                            // Base: Últimos dígitos ou sigla
                            Text(
                              offer.cardTitle.isNotEmpty ? offer.cardTitle : offer.lineName,
                              style: TextStyle(
                                fontSize: 7.5,
                                fontWeight: FontWeight.w800,
                                color: cardTextColor.withValues(alpha: 0.95),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // 2. Informações Principais à Direita do Cartão
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge Superior: Pré-aprovado / Categoria
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: offer.isPreApproved ? const Color(0xFFEAF5EE) : const Color(0xFFFFF9E6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            offer.isPreApproved ? Icons.check_circle_outline_rounded : Icons.star_rounded,
                            size: 11,
                            color: offer.isPreApproved ? RaizTurTheme.forestGreen : const Color(0xFFD97706),
                          ),
                          const SizedBox(width: 3.5),
                          Text(
                            offer.isPreApproved ? 'Pré-aprovado' : offer.category,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: offer.isPreApproved ? RaizTurTheme.forestGreen : const Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Nome da Linha
                    Text(
                      offer.lineName,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF133625),
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 2),

                    // Taxa em Verde Destacado
                    Row(
                      children: [
                        Text(
                          offer.interestRate,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF105B2C),
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          offer.bankName,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF718078),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Grid Clean: Carência • Prazo • Limite
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAF9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMiniInfo('Carência', offer.gracePeriod),
                Container(width: 1, height: 16, color: const Color(0xFFDFE8E0)),
                _buildMiniInfo('Prazo', offer.maxTerm),
                Container(width: 1, height: 16, color: const Color(0xFFDFE8E0)),
                _buildMiniInfo('Limite', offer.maxAmount),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Botão "Simular esta linha"
          SizedBox(
            width: double.infinity,
            height: 38,
            child: OutlinedButton(
              onPressed: onRequestCredit,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF105B2C), width: 1.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                backgroundColor: Colors.transparent,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Simular esta linha',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF105B2C),
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward_rounded, size: 14, color: Color(0xFF105B2C)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            color: Color(0xFF718078),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: Color(0xFF133625),
          ),
        ),
      ],
    );
  }
}

/// Logo oficial do banco no mini cartão; usa o nome em texto quando
/// não há logo para o banco (ex.: Banco do Nordeste).
class _BankLogo extends StatelessWidget {
  final String? assetPath;
  final String fallbackText;
  final Color textColor;

  const _BankLogo({
    required this.assetPath,
    required this.fallbackText,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final text = Text(
      fallbackText,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w900,
        color: textColor,
        letterSpacing: -0.3,
      ),
    );

    if (assetPath == null) return text;

    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Image.asset(
        assetPath!,
        height: 16,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: fallbackText,
        errorBuilder: (context, error, stackTrace) => text,
      ),
    );
  }
}

class CardWatermarkPainter extends CustomPainter {
  final Color color;
  CardWatermarkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    canvas.drawCircle(Offset(size.width, 0), size.width * 0.45, paint);
    canvas.drawCircle(Offset(size.width, 0), size.width * 0.70, paint);
    canvas.drawCircle(Offset(size.width, 0), size.width * 0.95, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
